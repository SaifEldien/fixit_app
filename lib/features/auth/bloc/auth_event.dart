part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.emailOrPhone, required this.password});

  final String emailOrPhone;
  final String password;

  @override
  List<Object?> get props => [emailOrPhone, password];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.lat,
    this.lng,
    this.specialization = 'none',
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
  final double? lat;
  final double? lng;
  final String specialization;

  @override
  List<Object?> get props => [fullName, email, phone, password, role, lat, lng, specialization];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthSessionRestored extends AuthEvent {
  const AuthSessionRestored(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

class AuthUserUpdated extends AuthEvent {
  const AuthUserUpdated(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

