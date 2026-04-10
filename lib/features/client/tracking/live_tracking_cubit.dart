import 'dart:async';
import 'package:dio/dio.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/utils/debouncer.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/data/services/payment_service.dart';
import 'package:fixit_app/core/utils/subscription_mixin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LiveTrackingState {
  const LiveTrackingState({
    this.booking,
    this.clientLatLng,
    this.techLatLng,
    this.status,
    this.connected = false,
    this.message,
    this.routePoints = const [],
    this.distance,
    this.estimatedDuration,
    this.isLoading = false,
  });

  final BookingModel? booking;
  final LatLng? clientLatLng;
  final LatLng? techLatLng;
  final BookingStatus? status;
  final bool connected;
  final String? message;
  final List<LatLng> routePoints;
  final double? distance;
  final double? estimatedDuration;
  final bool isLoading;

  LiveTrackingState copyWith({
    BookingModel? booking,
    LatLng? clientLatLng,
    LatLng? techLatLng,
    BookingStatus? status,
    bool? connected,
    String? message,
    List<LatLng>? routePoints,
    double? distance,
    double? estimatedDuration,
    bool? isLoading,
  }) =>
      LiveTrackingState(
        booking: booking ?? this.booking,
        clientLatLng: clientLatLng ?? this.clientLatLng,
        techLatLng: techLatLng ?? this.techLatLng,
        status: status ?? this.status,
        connected: connected ?? this.connected,
        message: message ?? this.message,
        routePoints: routePoints ?? this.routePoints,
        distance: distance ?? this.distance,
        estimatedDuration: estimatedDuration ?? this.estimatedDuration,
        isLoading: isLoading ?? this.isLoading,
      );
}

class LiveTrackingCubit extends Cubit<LiveTrackingState> with SubscriptionMixin<LiveTrackingState> {
  final SocketService _socket;
  final BookingRepository _bookings;
  final UserRepository _users;
  final PaymentService? _paymentService;
  final String bookingId;
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  LiveTrackingCubit(this._socket, this._bookings, this._users, {required this.bookingId, PaymentService? paymentService})
      : _paymentService = paymentService,
        super(const LiveTrackingState()) {
    trackSubscription(_socket.locationUpdates.listen((data) {
      _locationThrottler.call(() => _onLocation(data));
    }));
    trackSubscription(_socket.statusUpdates.listen(_onStatus));
  }

  static const double _moveThresholdMeters = 25.0;
  LatLng? _lastRoutedPos;
  bool _fetchingRoute = false;
  final _locationThrottler = Throttler(duration: const Duration(milliseconds: 300));
  final _routeThrottler = Throttler(duration: const Duration(seconds: 8));

  Future<void> start({
    BookingModel? initialBooking,
    required double clientLat,
    required double clientLng,
  }) async {
    double effectiveLat = clientLat;
    double effectiveLng = clientLng;

    if ((effectiveLat == 0.0 && effectiveLng == 0.0) && initialBooking?.lat != null && initialBooking?.lng != null) {
      effectiveLat = initialBooking!.lat!;
      effectiveLng = initialBooking.lng ?? 0.0;
    }

    emit(state.copyWith(
      clientLatLng: LatLng(
        effectiveLat.isFinite ? effectiveLat : 0.0,
        effectiveLng.isFinite ? effectiveLng : 0.0,
      ),
      isLoading: true,
    ));

    BookingModel? b = initialBooking;

    if (b == null) {
      try {
        final bookings = await _bookings.myBookings();
        b = bookings.firstWhere((e) => e.id == bookingId);
      } catch (e) {
        debugPrint('❌ [LiveTrackingCubit] Error fetching booking: $e');
        emit(state.copyWith(message: 'Could not load booking details', isLoading: false));
        return;
      }
    }

    emit(state.copyWith(
      booking: b,
      status: b.status,
      clientLatLng: (effectiveLat == 0.0 && effectiveLng == 0.0 && b.lat != null && b.lng != null)
          ? LatLng(b.lat!, b.lng!)
          : state.clientLatLng,
    ));

    try {
      LatLng? techPos;

      if (b.technicianId != null) {
        final techUser = await _users.getUser(b.technicianId!);
        if (techUser != null && techUser.lat != null && techUser.lng != null && (techUser.lat != 0 || techUser.lng != 0)) {
          techPos = LatLng(techUser.lat!, techUser.lng!);
        }
      }

      emit(state.copyWith(
        techLatLng: techPos,
        isLoading: false,
      ));

      await _socket.connect();
      _socket.joinBookingRoom(bookingId);
      emit(state.copyWith(connected: _socket.isConnected));

      if (techPos != null) {
        _updateDistanceAndRoute(techPos);
      }
    } catch (e) {
      emit(state.copyWith(message: e.toString(), isLoading: false));
    }
  }

  void _onStatus(Map<String, dynamic> data) {
    if (isClosed) return;
    final id = '${data['bookingId'] ?? data['booking_id'] ?? data['id'] ?? ''}';
    if (id.isNotEmpty && id != bookingId) return;

    final statusStr = data['status'] as String?;
    BookingStatus? newStatus;
    if (statusStr != null) {
      newStatus = bookingStatusFromApi(statusStr);
    }

    if (data.containsKey('serviceType') || data.containsKey('technicianId')) {
      try {
        final updatedB = BookingModel.fromJson(data);
        emit(state.copyWith(booking: updatedB, status: updatedB.status));
        return;
      } catch (e) {
        debugPrint('❌ [LiveTrackingCubit] Error parsing full booking from status update: $e');
      }
    }

    if (newStatus != null) {
      emit(state.copyWith(
        status: newStatus,
        booking: state.booking?.copyWith(status: newStatus),
      ));
    }
  }

  void _onLocation(Map<String, dynamic> data) {
    if (isClosed) return;
    final id = '${data['bookingId'] ?? data['booking_id'] ?? data['id'] ?? ''}';
    if (id.isNotEmpty && id != bookingId) return;

    double? lat;
    double? lng;

    void parse(dynamic val) {
      if (val == null) return;
      if (val is Map) {
        if (val['coordinates'] is List) {
          final c = val['coordinates'] as List;
          if (c.length >= 2) {
            lng ??= _toDouble(c[0]);
            lat ??= _toDouble(c[1]);
          }
        }
        lat ??= _toDouble(val['lat'] ?? val['latitude'] ?? val['latit']);
        lng ??= _toDouble(val['lng'] ?? val['longitude'] ?? val['longi'] ?? val['long']);
      }
    }

    parse(data['location']);
    parse(data['currentLocation']);
    parse(data['techLocation']);

    if (data['userId'] != null && data['lat'] != null && data['lng'] != null) {

      final b = state.booking;
      if (b != null && b.technicianId == data['userId'].toString()) {
        lat = _toDouble(data['lat']);
        lng = _toDouble(data['lng']);
      }
    }

    lat ??= _toDouble(data['lat'] ?? data['latitude'] ?? data['latit']);
    lng ??= _toDouble(data['lng'] ?? data['longitude'] ?? data['longi'] ?? data['long']);

    final statusStr = data['status'] as String?;
    final updatedStatus = statusStr != null ? bookingStatusFromApi(statusStr) : null;

    if (lat == null || lng == null || (lat == 0.0 && lng == 0.0)) {
      if (updatedStatus != null) {
        emit(state.copyWith(status: updatedStatus));
      }
      return;
    }

    final newTechPos = LatLng(lat!, lng!);

    double? airDistance;
    if (state.clientLatLng != null && state.clientLatLng!.latitude != 0) {
      airDistance = Geolocator.distanceBetween(
        newTechPos.latitude,
        newTechPos.longitude,
        state.clientLatLng!.latitude,
        state.clientLatLng!.longitude,
      );
    }

    double? bestDistance = airDistance;
    if (state.routePoints.isNotEmpty &&
        state.distance != null &&
        (airDistance == null || airDistance > 200)) {
      bestDistance = state.distance;
    }

    emit(state.copyWith(
      techLatLng: newTechPos,
      status: updatedStatus ?? state.status,
      distance: bestDistance,
      connected: true,
    ));
    _updateDistanceAndRoute(newTechPos);
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    double? res;
    if (v is num) res = v.toDouble();
    if (v is String) res = double.tryParse(v);
    if (res == null || !res.isFinite) return null;
    return res;
  }

  void _updateDistanceAndRoute(LatLng techPos) {
    if (state.clientLatLng == null || isClosed) return;

    if (_lastRoutedPos == null) {
      _lastRoutedPos = techPos;
      _routeThrottler.call(() => _fetchRoute(techPos, state.clientLatLng!));
    } else {
      final moved = Geolocator.distanceBetween(
        _lastRoutedPos!.latitude,
        _lastRoutedPos!.longitude,
        techPos.latitude,
        techPos.longitude,
      );
      if (moved > _moveThresholdMeters) {
        _lastRoutedPos = techPos;
        _routeThrottler.call(() => _fetchRoute(techPos, state.clientLatLng!));
      }
    }
  }

  Future<void> cancelBooking() async {
    try {
      await _bookings.updateStatus(
        bookingId: bookingId,
        status: BookingStatus.cancelled,
        cancelledBy: 'client',
      );
    } catch (e) {
      emit(state.copyWith(message: e.toString()));
    }
  }

  Future<void> initiatePayment() async {
    final b = state.booking;
    if (b == null || _paymentService == null) return;

    emit(state.copyWith(isLoading: true));
    try {
      final success = await _paymentService.processPayment(
        bookingId: bookingId,
        amount: b.price ?? 0,
        metadata: {'serviceType': b.serviceType},
      );

      if (success) {
        final b = await _bookings.updatePaymentStatus(
          bookingId: bookingId,
          status: PaymentStatus.paid,
          transactionId: 'mock_stripe_transaction_${DateTime.now().millisecondsSinceEpoch}',
        );
        emit(state.copyWith(booking: b, isLoading: false));
      } else {
        emit(state.copyWith(message: 'Payment failed or cancelled', isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(message: e.toString(), isLoading: false));
    }
  }

  Future<void> _fetchRoute(LatLng start, LatLng end) async {
    if (_fetchingRoute || isClosed) return;
    if (!start.latitude.isFinite || !start.longitude.isFinite || !end.latitude.isFinite || !end.longitude.isFinite) {
      return;
    }

    _fetchingRoute = true;
    try {
      final url = 'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson';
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

          final osrmPoints = await compute(_parseCoords, coordinates);

          final points = [start, ...osrmPoints];

          final duration = _toDouble(route['duration']);
          final distance = _toDouble(route['distance']);

          if (!isClosed) {
            emit(state.copyWith(
              routePoints: points, 
              estimatedDuration: duration,
              distance: distance ?? state.distance,
            ));
          }
        }
      }
    } catch (e) {
      debugPrint('❌ [LiveTrackingCubit] Error fetching route: $e');
    } finally {
      _fetchingRoute = false;
    }
  }

  @override
  Future<void> close() async {
    _locationThrottler.dispose();
    _routeThrottler.dispose();
    _socket.leaveBookingRoom(bookingId);
    await super.close();
  }
}

List<LatLng> _parseCoords(List<dynamic> coordinates) {
  final points = <LatLng>[];
  for (var c in coordinates) {
    if (c is List && c.length >= 2) {
      final lng = c[0];
      final lat = c[1];
      if (lng is num && lat is num) {
        points.add(LatLng(lat.toDouble(), lng.toDouble()));
      }
    }
  }
  return points;
}

