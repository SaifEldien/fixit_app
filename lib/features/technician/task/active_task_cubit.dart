import 'package:fixit_app/core/utils/subscription_mixin.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/utils/debouncer.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import 'package:latlong2/latlong.dart';
import 'package:dio/dio.dart';

class ActiveTaskState {
  const ActiveTaskState({
    this.booking,
    this.ticking = false,
    this.message,
    this.currentLat,
    this.currentLng,
    this.routePoints = const [],
    this.isLoading = false,
    this.distanceToDestination,
    this.estimatedDuration,
  });

  final BookingModel? booking;
  final bool ticking;
  final String? message;
  final double? currentLat;
  final double? currentLng;
  final List<LatLng> routePoints;
  final bool isLoading;
  final double? distanceToDestination;
  final double? estimatedDuration;

  ActiveTaskState copyWith({
    BookingModel? booking,
    bool? ticking,
    String? message,
    double? currentLat,
    double? currentLng,
    List<LatLng>? routePoints,
    bool? isLoading,
    double? distanceToDestination,
    double? estimatedDuration,
  }) {
    return ActiveTaskState(
      booking: booking ?? this.booking,
      ticking: ticking ?? this.ticking,
      message: message ?? this.message,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      routePoints: routePoints ?? this.routePoints,
      isLoading: isLoading ?? this.isLoading,
      distanceToDestination: distanceToDestination ?? this.distanceToDestination,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
    );
  }
}

class ActiveTaskCubit extends Cubit<ActiveTaskState> with SubscriptionMixin<ActiveTaskState> {
  ActiveTaskCubit(
    this._bookings,
    this._socket,
    this._users, {
    required this.bookingId,
    required this.userId,
    BookingModel? initialBooking,
  }) : super(ActiveTaskState(booking: initialBooking)) {
    if (initialBooking != null) {
      _initTracking(initialBooking);
    }

    _subscribeToStatusUpdates();
  }

  void _subscribeToStatusUpdates() {
    trackSubscription(_socket.statusUpdates.listen((data) {
      final msgBookingId = (data['bookingId'] ?? data['id'] ?? data['booking_id'])?.toString();
      if (msgBookingId == bookingId) {
        final newStatusStr = data['status']?.toString();

        if (data.containsKey('serviceType') || data.containsKey('clientId')) {
          try {
            final b = BookingModel.fromJson(data);
            emit(state.copyWith(booking: b));
            _initTracking(b);
            return;
          } catch (e) {
            debugPrint('❌ [ActiveTaskCubit] Error parsing full booking from status update: $e');
          }
        }

        if (newStatusStr != null) {
          final newStatus = bookingStatusFromApi(newStatusStr);

          if (newStatus == BookingStatus.cancelled ||
              newStatus == BookingStatus.pending) {
            emit(state.copyWith(
              booking: state.booking?.copyWith(status: newStatus),
            ));
            return;
          }

          if (state.booking != null) {
            final updatedBooking = state.booking!.copyWith(status: newStatus);
            emit(state.copyWith(booking: updatedBooking));
            _initTracking(updatedBooking);
          } else {
            load();
          }
        }
      }
    }));
  }

  final BookingRepository _bookings;
  final SocketService _socket;
  final UserRepository _users;
  final String bookingId;
  final String userId;

  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  static const double _moveThresholdMeters = 25.0;
  static const double _arrivalThresholdMeters = 70.0;
  LatLng? _lastRoutedPos;
  bool _fetchingRoute = false;
  final _routeThrottler = Throttler(duration: const Duration(seconds: 8));

  Future<void> load() async {
    if (state.booking != null && state.booking!.status != BookingStatus.pending) {
       _initTracking(state.booking!);
       return;
    }

    try {
      final bookings = await _bookings.myBookings();
      final b = bookings.firstWhere((e) => e.id == bookingId);
      emit(state.copyWith(booking: b, isLoading: false));
      _initTracking(b);
    } catch (e) {
      emit(state.copyWith(message: '$e', isLoading: false));
    }
  }

  void _initTracking(BookingModel b) {
    final needsTracking = b.status == BookingStatus.onWay || 
                         b.status == BookingStatus.arrived ||
                         b.status == BookingStatus.started || 
                         b.status == BookingStatus.confirmed;

    if (needsTracking && !state.ticking) {
      connectSocketAndStartTracking();
    }

    if (state.currentLat != null && b.lat != null && b.lng != null) {
      _throttledFetchRoute(state.currentLat!, state.currentLng!, b.lat!, b.lng!);
    }
  }

  void _throttledFetchRoute(double startLat, double startLng, double endLat, double endLng) {
    if (startLat == 0 || startLng == 0 || endLat == 0 || endLng == 0) return;
    _routeThrottler.call(() => _fetchRoute(startLat, startLng, endLat, endLng));
  }

  Future<void> _fetchRoute(double startLat, double startLng, double endLat, double endLng) async {
    if (_fetchingRoute || isClosed) return;
    _fetchingRoute = true;

    try {
      final url = 'https://router.project-osrm.org/route/v1/driving/$startLng,$startLat;$endLng,$endLat?overview=full&geometries=geojson';
      final response = await _dio.get(url, options: Options(
        headers: {
          'User-Agent': 'FixItApp/1.0 (contact@fixitapp.example.com)',
        },
      ));
      if (response.statusCode == 200 && !isClosed) {
        final data = response.data;
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final List coordinates = route['geometry']['coordinates'];

          final osrmPoints = await compute(_parseRouteCoordinates, coordinates);

          final points = [LatLng(startLat, startLng), ...osrmPoints];

          final duration = (route['duration'] as num?)?.toDouble();
          final routeDistance = (route['distance'] as num?)?.toDouble();

          if (!isClosed) {
            emit(state.copyWith(
              routePoints: points, 
              estimatedDuration: duration,
              distanceToDestination: routeDistance ?? state.distanceToDestination,
            ));
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching route: $e');
    } finally {
      _fetchingRoute = false;
    }
  }

  Future<void> connectSocketAndStartTracking() async {
    await _socket.connect(userId: userId);
    _socket.joinBookingRoom(bookingId);

    // Let's ensure we don't duplicate subscriptions.
    await cancelSubscriptions();

    _subscribeToStatusUpdates();

    trackSubscription(Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, 
      ),
    ).listen(
      _handleNewPosition,
      onError: (e) => debugPrint('Location stream error: $e'),
    ));

    emit(state.copyWith(ticking: true));

    try {
      final initialPos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _handleNewPosition(initialPos);
    } catch (e) {
      debugPrint('Error getting initial position: $e');
    }
  }

  void _handleNewPosition(Position pos) {
    if (isClosed) return;

    double? airDistance;
    bool shouldFetchRoute = false;

    if (state.booking?.lat != null && state.booking?.lng != null) {
      final currentPos = LatLng(pos.latitude, pos.longitude);
      airDistance = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        state.booking!.lat!,
        state.booking!.lng!,
      );

      if (state.booking?.status == BookingStatus.onWay &&
          airDistance < _arrivalThresholdMeters) {
        _autoArrive();
      }

      if (_lastRoutedPos == null) {
        _lastRoutedPos = currentPos;
        shouldFetchRoute = true;
      } else {
        final moved = Geolocator.distanceBetween(
          _lastRoutedPos!.latitude,
          _lastRoutedPos!.longitude,
          currentPos.latitude,
          currentPos.longitude,
        );
        if (moved > _moveThresholdMeters) {
          _lastRoutedPos = currentPos;
          shouldFetchRoute = true;
        }
      }
    }

    double? bestDistance = airDistance;
    if (state.routePoints.isNotEmpty &&
        state.distanceToDestination != null &&
        (airDistance == null || airDistance > 200)) {
      bestDistance = state.distanceToDestination;
    }

    emit(state.copyWith(
      currentLat: pos.latitude,
      currentLng: pos.longitude,
      distanceToDestination: bestDistance,
    ));

    if (shouldFetchRoute) {
      _throttledFetchRoute(
        pos.latitude,
        pos.longitude,
        state.booking!.lat!,
        state.booking!.lng!,
      );
    }

    _socket.emitLiveLocation(
      userId: userId,
      bookingId: bookingId,
      lat: pos.latitude,
      lng: pos.longitude,
      status: state.booking?.status,
    );
    _socket.emitUserLocation(
      userId: userId,
      lat: pos.latitude,
      lng: pos.longitude,
    );
  }

  Future<void> _autoArrive() async {
    try {
      debugPrint('📍 [ActiveTaskCubit] Geofence triggered: Arrived at destination');
      final b = await _bookings.updateStatus(bookingId: bookingId, status: BookingStatus.arrived);
      if (!isClosed) {
        emit(state.copyWith(booking: b));
      }
    } catch (e) {
      debugPrint('❌ [ActiveTaskCubit] Error in auto-arrive: $e');
    }
  }

  Future<bool> startWork() async {
    emit(state.copyWith(isLoading: true));
    try {
      final b = await _bookings.updateStatus(bookingId: bookingId, status: BookingStatus.started);
      await _users.updateProfile(status: userStatusToApi(UserStatus.working));
      emit(state.copyWith(booking: b, isLoading: false));
      _initTracking(b);
      return true;
    } catch (e) {
      emit(state.copyWith(message: '$e', isLoading: false));
      return false;
    }
  }

  Future<bool> finishWork({List<String>? proofImages}) async {
    emit(state.copyWith(isLoading: true));
    try {
      await cancelSubscriptions();
      final b = await _bookings.updateStatus(
        bookingId: bookingId,
        status: BookingStatus.completed,
        proofImagePaths: proofImages,
      );
      await _users.updateProfile(status: userStatusToApi(UserStatus.available));
      _socket.leaveBookingRoom(bookingId);
      emit(state.copyWith(booking: b, isLoading: false, ticking: false));
      return true;
    } catch (e) {
      emit(state.copyWith(message: '$e', isLoading: false));
      return false;
    }
  }

  Future<bool> onTheWay() async {
    emit(state.copyWith(isLoading: true));
    try {
      final b = await _bookings.updateStatus(bookingId: bookingId, status: BookingStatus.onWay);
      await _users.updateProfile(status: userStatusToApi(UserStatus.working));
      await connectSocketAndStartTracking();
      emit(state.copyWith(booking: b, isLoading: false));
      return true;
    } catch (e) {
      emit(state.copyWith(message: '$e', isLoading: false));
      return false;
    }
  }

  Future<bool> cancelTask() async {
    emit(state.copyWith(isLoading: true));
    try {
      await cancelSubscriptions();
      await _bookings.updateStatus(
        bookingId: bookingId,
        status: BookingStatus.cancelled,
        cancelledBy: 'technician',
      );
      await _users.updateProfile(status: userStatusToApi(UserStatus.available));
      _socket.leaveBookingRoom(bookingId);
      emit(state.copyWith(isLoading: false, ticking: false));
      return true;
    } catch (e) {
      emit(state.copyWith(message: '$e', isLoading: false));
      return false;
    }
  }

  @override
  Future<void> close() {
    _routeThrottler.dispose();
    return super.close();
  }
}

List<LatLng> _parseRouteCoordinates(List<dynamic> coordinates) {
  return coordinates.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
}

