import 'dart:async';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

class LocationState {
  const LocationState({this.lat, this.lng, this.error});
  final double? lat;
  final double? lng;
  final String? error;
}

class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._socket, this._userRepo, this._authBloc) : super(const LocationState()) {
    debugPrint('🚀 [LocationCubit] Initialized. Waiting 2s for lifecycle...');

    Future.delayed(const Duration(seconds: 2), () {
      _startTracking();
    });

    _authSubscription = _authBloc.stream.listen((authState) {
      if (authState is AuthAuthenticated) {
        debugPrint('🔑 [Auth] User logged in, forcing location sync...');
        _updateLocation();
      }
    });
  }

  final SocketService _socket;
  final UserRepository _userRepo;
  final AuthBloc _authBloc;
  StreamSubscription? _authSubscription;
  Timer? _timer;
  bool _isProcessing = false;

  static const _pollInterval = Duration(seconds: 30);
  static const _minMovementMeters = 20.0;

  void _startTracking() {
    _timer?.cancel();
    _updateLocation();
    _timer = Timer.periodic(_pollInterval, (_) => _updateLocation());
  }

  Future<void> _updateLocation() async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(LocationState(lat: state.lat, lng: state.lng, error: 'Location services are disabled.'));
        _isProcessing = false;
        return;
      }

      final permission = await _checkAndRequestPermission();
      if (!permission) {
        emit(LocationState(lat: state.lat, lng: state.lng, error: 'Location permissions are denied.'));
        _isProcessing = false;
        return;
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );
      } catch (e) {
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        emit(LocationState(lat: state.lat, lng: state.lng, error: 'Could not determine location.'));
        _isProcessing = false;
        return;
      }

      final prevLat = state.lat;
      final prevLng = state.lng;
      if (prevLat != null && prevLng != null) {
        final moved = Geolocator.distanceBetween(prevLat, prevLng, position.latitude, position.longitude);
        if (moved < _minMovementMeters) {
          _isProcessing = false;
          return;
        }
      }
      emit(LocationState(lat: position.latitude, lng: position.longitude));

      final authState = _authBloc.state;
      final userId = authState is AuthAuthenticated ? authState.user.id : null;

      if (userId != null) {
        if (_socket.isConnected) {
          _socket.emitUserLocation(
            userId: userId,
            lat: position.latitude,
            lng: position.longitude,
          );
        }
        _userRepo.updateLocation(position.latitude, position.longitude)
            .catchError((e) => debugPrint('❌ [REST API ERROR] $e'));
      }
    } catch (e) {
      emit(LocationState(lat: state.lat, lng: state.lng, error: e.toString()));
    } finally {
      _isProcessing = false;
    }
  }

  Future<bool> _checkAndRequestPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission != LocationPermission.denied && permission != LocationPermission.deniedForever;
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    _timer?.cancel();
    return super.close();
  }
}

