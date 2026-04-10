import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:fixit_app/core/config/app_config.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  io.Socket? _socket;
  bool _connecting = false;

  final _locationCtrl = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get locationUpdates => _locationCtrl.stream;

  final _statusCtrl = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get statusUpdates => _statusCtrl.stream;
  Stream<Map<String, dynamic>> get bookingStatusUpdated => _statusCtrl.stream;

  final _bookingCreatedCtrl = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get bookingCreated => _bookingCreatedCtrl.stream;

  final _bookingRemovedCtrl = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get bookingRemoved => _bookingRemovedCtrl.stream;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect({String? userId}) async {
    if (_socket?.connected == true) {
      if (userId != null) goOnline(userId);
      return;
    }

    if (_connecting) return;
    _connecting = true;

    if (_socket != null) {
      _socket!.disconnect();
      _socket!.close();
      _socket = null;
    }

    final url = AppConfig.effectiveSocketUrl;
    debugPrint('🔗 [Socket] Attempting connection: $url');

    _socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setReconnectionAttempts(10)
          .setReconnectionDelay(2000)
          .enableReconnection()
          .enableForceNew()
          .disableAutoConnect()
          .build(),
    );

    final Completer<void> completer = Completer<void>();
    _socket!.onConnect((_) {
      _connecting = false;
      debugPrint('✅ [Socket] Connected: ${_socket?.id}');
      if (userId != null) goOnline(userId);
      if (!completer.isCompleted) completer.complete();
    });

    _socket!.onConnectError((data) {
      _connecting = false;
      debugPrint('❌ [Socket] Connect Error: $data');
      if (!completer.isCompleted) completer.completeError(data);
    });

    _socket!.onReconnect((_) {
      debugPrint('🔁 [Socket] Reconnected');
      if (userId != null) goOnline(userId);
    });

    _socket!.onReconnectAttempt((attempt) {
      if (attempt == 1 || attempt % 3 == 0) {
        debugPrint('🔄 [Socket] Reconnect attempt: $attempt');
      }
    });

    _socket!.onError((data) {
      debugPrint('❌ [Socket] Error: $data');
    });

    _socket!.onDisconnect((_) {
      _connecting = false;
      debugPrint('🔴 [Socket] Disconnected');
    });

    _socket!.on('location-changed', (data) {
      if (data is Map) _locationCtrl.add(Map<String, dynamic>.from(data));
    });

    _socket!.on('booking-status-updated', (data) {
      debugPrint('🔔 [Socket] Status updated: ${data['bookingId']} → ${data['status']}');
      if (data is Map) _statusCtrl.add(Map<String, dynamic>.from(data));
    });

    _socket!.on('booking-created', (data) {
      debugPrint('🆕 [Socket] Booking created: ${data['bookingId']}');
      if (data is Map) _bookingCreatedCtrl.add(Map<String, dynamic>.from(data));
    });

    _socket!.on('booking-removed', (data) {
      debugPrint('🗑️ [Socket] Booking removed: ${data['bookingId']}');
      if (data is Map) _bookingRemovedCtrl.add(Map<String, dynamic>.from(data));
    });

    _socket!.connect();
    return completer.future.timeout(const Duration(seconds: 10)).catchError((e) {
      debugPrint('⌛ [Socket] Connection timeout or error: $e');
    });
  }

  void goOnline(String userId) {
    if (_socket?.connected == true) {
      debugPrint('📡 [Socket] go-online: $userId');
      _socket!.emitWithAck(
        'go-online',
        {'userId': userId},
        ack: (response) {
          debugPrint('✅ ACK FROM SERVER: $response');
        },
      );
    } else {
      debugPrint('⚠️ Not connected → reconnecting...');
      connect(userId: userId);
    }
  }

  void joinBookingRoom(String bookingId) {
    debugPrint('📦 [Socket] Join room: $bookingId');
    _socket?.emit('join-booking', bookingId);
  }

  void leaveBookingRoom(String bookingId) {
    debugPrint('🚪 [Socket] Leave room: $bookingId');
    _socket?.emit('leave-booking', bookingId);
  }

  void joinTechnicianRoom() {
    debugPrint('📡 [Socket] Join technician global room');
    _socket?.emit('join-technician-room');
  }

  void leaveTechnicianRoom() {
    debugPrint('🚪 [Socket] Leave technician global room');
    _socket?.emit('leave-technician-room');
  }

  void emitLiveLocation({
    required String userId,
    required String bookingId,
    required double lat,
    required double lng,
    BookingStatus? status,
  }) {
    if (_socket?.connected != true) return;
    _socket!.emit('update-live-location', {
      'userId': userId,
      'bookingId': bookingId,
      'lat': lat,
      'lng': lng,
      if (status != null) 'status': bookingStatusToApi(status),
    });
  }

  void emitUserLocation({
    required String userId,
    required double lat,
    required double lng,
  }) {
    if (_socket?.connected != true) return;
    _socket!.emit('update-my-location', {
      'userId': userId,
      'lat': lat,
      'lng': lng,
    });
  }

  void disconnect() {
    debugPrint('🚨 [Socket] Disconnecting...');
    _connecting = false;
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.close();
      _socket = null;
    }
  }

  void dispose() {
    disconnect();
    _locationCtrl.close();
    _statusCtrl.close();
    _bookingCreatedCtrl.close();
    _bookingRemovedCtrl.close();
  }
}

