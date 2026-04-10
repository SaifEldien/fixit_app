import 'package:equatable/equatable.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo, this._socket) : super(const AuthUnknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthSessionRestored>(_onRestored);
    on<AuthUserUpdated>(_onUserUpdated);
  }

  final AuthRepository _repo;
  final SocketService _socket;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final user = await _repo.currentUser();
    final token = await _repo.token();
    if (user != null && token != null && token.isNotEmpty) {
      await _socket.connect(userId: user.id);
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repo.login(
        emailOrPhone: event.emailOrPhone,
        password: event.password,
      );
      await _socket.connect(userId: user.id);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure('$e'));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onRegister(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repo.register(
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
        password: event.password,
        role: event.role,
        lat: event.lat,
        lng: event.lng,
        specialization: event.specialization,
      );
      await _socket.connect(userId: user.id);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure('$e'));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    _socket.disconnect();
    await _repo.logout();
    emit(const AuthUnauthenticated());
  }

  void _onRestored(AuthSessionRestored event, Emitter<AuthState> emit) {
    _socket.connect(userId: event.user.id);
    emit(AuthAuthenticated(event.user));
  }

  void _onUserUpdated(AuthUserUpdated event, Emitter<AuthState> emit) {
    emit(AuthAuthenticated(event.user));
  }
}

