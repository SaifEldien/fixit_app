import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/data/models/chat_message.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatState {
  const ChatState({
    this.messages = const [],
    this.loading = false,
    this.error,
    this.peerPhone,
    this.peerName,
  });

  final List<ChatMessage> messages;
  final bool loading;
  final String? error;
  final String? peerPhone;
  final String? peerName;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    String? error,
    String? peerPhone,
    String? peerName,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      error: error,
      peerPhone: peerPhone ?? this.peerPhone,
      peerName: peerName ?? this.peerName,
    );
  }
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required this.bookingId,
    required this.currentUserId,
    required BookingRepository bookingRepository,
    required SocketService socketService,
  })  : _bookingRepository = bookingRepository,
        _socketService = socketService,
        super(const ChatState()) {
    _subscribeToMessages();
    _fetchBookingDetails();
    _initSocket();
  }

  final String bookingId;
  final String currentUserId;
  final BookingRepository _bookingRepository;
  final SocketService _socketService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription? _subscription;
  StreamSubscription? _statusSub;

  void _initSocket() {
    _socketService.joinBookingRoom(bookingId);
    _statusSub = _socketService.statusUpdates.listen((event) {
      if (event['bookingId'] == bookingId) {
        _fetchBookingDetails();
      }
    });
  }

  void _subscribeToMessages() {
    emit(state.copyWith(loading: true));
    _subscription = _firestore
        .collection('chats')
        .doc(bookingId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        final messages = snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList();
        emit(state.copyWith(messages: messages, loading: false));
      },
      onError: (e) {
        emit(state.copyWith(loading: false, error: e.toString()));
      },
    );
  }

  Future<void> _fetchBookingDetails() async {
    try {
      final bookings = await _bookingRepository.myBookings();
      final booking = bookings.firstWhere((e) => e.id == bookingId);
      final phone = currentUserId == booking.clientId
          ? booking.technicianPhone
          : booking.clientPhone;
      final name = currentUserId == booking.clientId
          ? booking.technicianName
          : booking.clientName;
      emit(state.copyWith(peerPhone: phone, peerName: name));
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    try {
      final message = ChatMessage(
        id: '',
        senderId: currentUserId,
        text: text.trim(),
        timestamp: DateTime.now(),
      );
      await _firestore
          .collection('chats')
          .doc(bookingId)
          .collection('messages')
          .add(message.toFirestore());
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _statusSub?.cancel();
    _socketService.leaveBookingRoom(bookingId);
    return super.close();
  }
}

