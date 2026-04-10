import 'package:fixit_app/core/utils/subscription_mixin.dart';
import 'dart:async';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/core/utils/debouncer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TechJobsState {
  const TechJobsState({
    this.loading = false,
    this.tasks = const [],
    this.available = const [],
    this.radius = 25,
    this.lat,
    this.lng,
    this.message,
    this.redirectBookingId,
  });

  final bool loading;
  final List<BookingModel> tasks;
  final List<BookingModel> available;
  final int radius;
  final double? lat;
  final double? lng;
  final String? message;
  final String? redirectBookingId;

  List<BookingModel> get pending =>
      tasks.where((t) => t.status == BookingStatus.pending).toList();

  List<BookingModel> get active => tasks
      .where(
        (t) =>
            t.status == BookingStatus.accepted ||
            t.status == BookingStatus.confirmed ||
            t.status == BookingStatus.onWay ||
            t.status == BookingStatus.started,
      )
      .toList();

  TechJobsState copyWith({
    bool? loading,
    List<BookingModel>? tasks,
    List<BookingModel>? available,
    int? radius,
    double? lat,
    double? lng,
    String? message,
    String? redirectBookingId,
  }) {
    return TechJobsState(
      loading: loading ?? this.loading,
      tasks: tasks ?? this.tasks,
      available: available ?? this.available,
      radius: radius ?? this.radius,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      message: message ?? this.message,
      redirectBookingId: redirectBookingId ?? this.redirectBookingId,
    );
  }
}

class TechJobsCubit extends Cubit<TechJobsState> with SubscriptionMixin<TechJobsState> {
  TechJobsCubit(this._bookings, this._socket) : super(const TechJobsState()) {
    _socket.joinTechnicianRoom();
    trackSubscription(_socket.statusUpdates.listen((data) {
      _statusThrottler.call(() => _handleStatusUpdate(data));
    }));

    trackSubscription(_socket.bookingCreated.listen((_) {
      refresh(silent: true);
    }));

    trackSubscription(_socket.bookingRemoved.listen((_) {
      refresh(silent: true);
    }));
  }

  final BookingRepository _bookings;
  final SocketService _socket;
  final _statusThrottler = Throttler(duration: const Duration(milliseconds: 500));

  @override
  Future<void> close() {
    _socket.leaveTechnicianRoom();
    _statusThrottler.dispose();
    return super.close();
  }

  void _handleStatusUpdate(Map<String, dynamic> data) {
    final String? bookingId = data['bookingId']?.toString();
    final String? newStatusStr = data['status']?.toString();
    if (bookingId == null || newStatusStr == null) return;

    final newStatus = bookingStatusFromApi(newStatusStr);

    String? redirectId;
    if (newStatus == BookingStatus.confirmed || 
        newStatus == BookingStatus.onWay || 
        newStatus == BookingStatus.started) {
      redirectId = bookingId;
    }

    final updatedTasks = state.tasks.map<BookingModel>((b) {
      if (b.id == bookingId) {
        return b.copyWith(status: newStatus);
      }
      return b;
    }).toList();

    emit(state.copyWith(
      tasks: updatedTasks,
      redirectBookingId: redirectId,
    ));
  }

  void clearRedirect() {
    emit(state.copyWith(redirectBookingId: null));
  }

  Future<void> refresh({double? lat, double? lng, int? radius, bool silent = false}) async {
    final r = radius ?? state.radius;
    final latitude = lat ?? state.lat;
    final longitude = lng ?? state.lng;

    if (!silent) {
      emit(state.copyWith(
        loading: true,
        radius: r,
        lat: latitude,
        lng: longitude,
      ));
    }
    try {
      final jobData = await _bookings.getAvailableJobs(
        lat: latitude,
        lng: longitude,
        radius: r,
      );

      emit(state.copyWith(
        loading: false,
        tasks: jobData['active'] ?? [],
        available: jobData['available'] ?? [],
        radius: r,
        lat: latitude,
        lng: longitude,
      ));
    } catch (e) {
      emit(state.copyWith(loading: false, message: '$e'));
    }
  }

  Future<void> updateRadius(int radius, {double? lat, double? lng}) async {
    await refresh(lat: lat, lng: lng, radius: radius);
  }

  Future<void> accept(String bookingId, {double? price, double? estimatedHours}) async {
    try {
      await _bookings.updateStatus(
        bookingId: bookingId,
        status: BookingStatus.accepted,
        price: price,
        estimatedHours: estimatedHours,
      );
      await refresh(lat: state.lat, lng: state.lng);
    } catch (e) {
      emit(state.copyWith(message: '$e'));
    }
  }

  Future<void> cancel(String bookingId) async {
    try {
      await _bookings.updateStatus(
        bookingId: bookingId,
        status: BookingStatus.cancelled,
        cancelledBy: 'technician',
      );
      await refresh(lat: state.lat, lng: state.lng);
    } catch (e) {
      emit(state.copyWith(message: '$e'));
    }
  }

  Future<void> start(String bookingId) async {
    try {
      await _bookings.updateStatus(
        bookingId: bookingId,
        status: BookingStatus.onWay,
      );
      emit(state.copyWith(redirectBookingId: bookingId));
    } catch (e) {
      emit(state.copyWith(message: '$e'));
    }
  }
}

