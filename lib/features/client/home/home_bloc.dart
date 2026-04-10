import 'package:fixit_app/core/utils/subscription_mixin.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/utils/debouncer.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> with SubscriptionMixin<HomeState> {
  HomeBloc(this._technicians, this._bookings, this._socket) : super(const HomeInitial()) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeRadiusChanged>(_onRadiusChanged);
    on<HomeCategorySelected>(_onCategorySelected);
    on<HomeBookingStatusUpdated>(_onBookingStatusUpdated);
    on<HomeLocationUpdated>(_onLocationUpdated);
    on<HomeRefreshRequested>(_onRefreshRequested);

    trackSubscription(_socket.statusUpdates.listen((data) {
      add(HomeBookingStatusUpdated(data));
    }));

    trackSubscription(_socket.bookingStatusUpdated.listen((data) {
       add(HomeBookingStatusUpdated(data));
    }));

    trackSubscription(_socket.bookingCreated.listen((_) {
      add(const HomeRefreshRequested(silent: true));
    }));

    trackSubscription(_socket.bookingRemoved.listen((_) {
      add(const HomeRefreshRequested(silent: true));
    }));

    trackSubscription(_socket.locationUpdates.listen((data) {
      _locationThrottler.call(() => add(HomeLocationUpdated(data)));
    }));
  }

  final TechnicianRepository _technicians;
  final BookingRepository _bookings;
  final SocketService _socket;
  double _currentRadius = 25.0;
  String? _currentCategory;

  final _locationThrottler = Throttler(duration: const Duration(milliseconds: 300));
  Timer? _refreshTimer;
  final _completedBookings = <String>{};

  @override
  Future<void> close() {
    _locationThrottler.dispose();
    _refreshTimer?.cancel();
    _leaveAllRooms();
    return super.close();
  }

  void _leaveAllRooms() {
    if (state is HomeLoaded) {
      for (final b in (state as HomeLoaded).activeBookings) {
        _socket.leaveBookingRoom(b.id);
      }
    }
  }

  Future<void> _onLoad(HomeLoadRequested event, Emitter<HomeState> emit) async {
    _currentRadius = event.radiusKm ?? _currentRadius;
    _currentCategory = event.category ?? _currentCategory;

    _startRefreshTimer(event.lat, event.lng);
    if (!event.silent) {
      if (state is HomeLoaded) {
        emit((state as HomeLoaded).copyWith(isRefreshing: true));
      } else {
        emit(const HomeLoading());
      }
    }

    try {
      final results = await Future.wait([
        _technicians.nearbyTechnicians(
          lat: event.lat,
          lng: event.lng,
          distance: _currentRadius,
          category: _currentCategory,
        ),
        _fetchActiveBookings(event.lat, event.lng),
      ]);

      final List<TechnicianCard> featured = results[0] as List<TechnicianCard>;
      final List<BookingModel> active = results[1] as List<BookingModel>;

      final enrichedFeatured = await compute(
        _enrichTechniciansWithDistance,
        _EnrichParams(featured, event.lat, event.lng),
      );

      final currentRooms = state is HomeLoaded 
          ? (state as HomeLoaded).activeBookings.map((b) => b.id).toSet() 
          : <String>{};
      final newRooms = active.map((b) => b.id).toSet();

      for (final id in currentRooms.difference(newRooms)) {
        _socket.leaveBookingRoom(id);
      }
      for (final id in newRooms.difference(currentRooms)) {
        _socket.joinBookingRoom(id);
      }

      emit(HomeLoaded(
        featured: enrichedFeatured,
        lat: event.lat,
        lng: event.lng,
        activeBookings: active,
        radiusKm: _currentRadius,
        selectedCategory: _currentCategory,
        isRefreshing: false,
      ));
    } catch (e) {
      if (state is! HomeLoaded) {
        emit(HomeFailure('$e'));
      } else {
        emit((state as HomeLoaded).copyWith(isRefreshing: false));
      }
    }
  }

  Future<List<BookingModel>> _fetchActiveBookings(double lat, double lng) async {
    try {
      final results = await Future.wait([
        _bookings.getAvailableJobs(
          lat: lat,
          lng: lng,
          radius: _currentRadius.toInt(),
        ),
        _bookings.myBookings(),
      ]);

      final jobData = results[0] as Map<String, List<BookingModel>>;
      final myBookings = results[1] as List<BookingModel>;

      final all = <BookingModel>[
        ...myBookings,
        ...(jobData['available'] ?? []),
        ...(jobData['active'] ?? []),
        ...(jobData['bookings'] ?? []),
      ];

      final seenIds = <String>{};
      return all.where((b) => seenIds.add(b.id)).toList();
    } catch (e) {
      debugPrint('Error fetching active bookings: $e');
      return [];
    }
  }

  Future<void> _onRadiusChanged(HomeRadiusChanged event, Emitter<HomeState> emit) async {
    _currentRadius = event.radiusKm;
    if (state is HomeLoaded) {
      emit((state as HomeLoaded).copyWith(radiusKm: _currentRadius));
    }

    add(HomeLoadRequested(
      lat: event.lat,
      lng: event.lng,
      radiusKm: _currentRadius,
      category: _currentCategory,
    ));
  }

  Future<void> _onCategorySelected(HomeCategorySelected event, Emitter<HomeState> emit) async {
    if (_currentCategory == event.category) {
      _currentCategory = null;
    } else {
      _currentCategory = event.category;
    }

    if (state is HomeLoaded) {
      emit((state as HomeLoaded).copyWith(selectedCategory: () => _currentCategory));
    }

    add(HomeLoadRequested(
      lat: event.lat,
      lng: event.lng,
      radiusKm: _currentRadius,
      category: _currentCategory,
    ));
  }

  void _onBookingStatusUpdated(HomeBookingStatusUpdated event, Emitter<HomeState> emit) {
    if (state is! HomeLoaded) return;
    final loaded = state as HomeLoaded;

    final data = event.data;
    final String? bookingId = data['bookingId']?.toString() ?? data['id']?.toString();
    final String? newStatusStr = data['status']?.toString();

    debugPrint('🔔 [HomeBloc] Status update received: $bookingId -> $newStatusStr');

    if (bookingId == null) return;

    if (newStatusStr == 'completed') {
      _completedBookings.add(bookingId);
    }

    bool found = false;
    final updatedBookings = loaded.activeBookings.map<BookingModel>((b) {
      if (b.id == bookingId) {
        found = true;
        
        // If the socket payload has full technician info or other details, use it.
        // Usually, it only has 'status' and 'id'.
        if (data.containsKey('serviceType') || data.containsKey('technicianId')) {
          try {
            return BookingModel.fromJson(data);
          } catch (e) {
            debugPrint('❌ [HomeBloc] Error parsing full booking from status update: $e');
          }
        }
        
        if (newStatusStr != null) {
          final newStatus = bookingStatusFromApi(newStatusStr);
          // Only update if status actually changed to avoid unnecessary rebuilds
          if (b.status != newStatus) {
            // Check for technician assignment in the update
            final tech = data['technician'];
            String? tName = b.technicianName;
            String? tImg = b.technicianImage;
            String? tId = b.technicianId;
            String? tPhone = b.technicianPhone;

            if (tech is Map) {
              tName = tech['fullName']?.toString() ?? tName;
              tImg = tech['profileImage']?.toString() ?? tImg;
              tId = tech['_id']?.toString() ?? tech['id']?.toString() ?? tId;
              tPhone = tech['phone']?.toString() ?? tPhone;
            }

            return b.copyWith(
              status: newStatus,
              technicianId: tId,
              technicianName: tName,
              technicianImage: tImg,
              technicianPhone: tPhone,
            );
          }
        }
      }
      return b;
    }).toList();

    if (found) {
      emit(loaded.copyWith(activeBookings: updatedBookings));
    }

    // Force a full refresh to get enriched technician data and handle list changes
    add(const HomeRefreshRequested(silent: true));
  }

  void _onRefreshRequested(HomeRefreshRequested event, Emitter<HomeState> emit) {
    if (state is! HomeLoaded) return;
    final loaded = state as HomeLoaded;

    add(HomeLoadRequested(
      lat: loaded.lat,
      lng: loaded.lng,
      radiusKm: loaded.radiusKm,
      category: loaded.selectedCategory,
      silent: event.silent,
    ));
  }

  void _onLocationUpdated(HomeLocationUpdated event, Emitter<HomeState> emit) {
    if (state is! HomeLoaded) return;
    final loaded = state as HomeLoaded;

    final data = event.data;
    final String? bookingId = data['bookingId']?.toString();
    final double? lat = data['lat'] != null ? double.tryParse(data['lat'].toString()) : null;
    final double? lng = data['lng'] != null ? double.tryParse(data['lng'].toString()) : null;

    if (bookingId == null || lat == null || lng == null) return;

    final updatedTechLocations = Map<String, LatLng>.from(loaded.techLocations);
    updatedTechLocations[bookingId] = LatLng(lat, lng);

    emit(loaded.copyWith(techLocations: updatedTechLocations));
  }

  void _startRefreshTimer(double lat, double lng) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      add(HomeLoadRequested(lat: lat, lng: lng, silent: true));
    });
  }
}

class _EnrichParams {
  final List<TechnicianCard> technicians;
  final double lat;
  final double lng;
  _EnrichParams(this.technicians, this.lat, this.lng);
}

List<TechnicianCard> _enrichTechniciansWithDistance(_EnrichParams params) {
  return params.technicians.map((t) {
    if (t.distanceKm != null) return t;
    if (t.lat == null || t.lng == null) return t;

    final distMeters = Geolocator.distanceBetween(params.lat, params.lng, t.lat!, t.lng!);
    return t.copyWith(distanceKm: distMeters / 1000);
  }).toList();
}

