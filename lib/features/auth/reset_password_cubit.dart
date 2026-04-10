import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ResetPhase { idle, sending, sent, resetting, done, error }

class ResetPasswordState {
  const ResetPasswordState({
    this.phase = ResetPhase.idle,
    this.message,
  });

  final ResetPhase phase;
  final String? message;
}

class ForgotPasswordCubit extends Cubit<ResetPasswordState> {
  ForgotPasswordCubit(this._auth) : super(const ResetPasswordState());

  final AuthRepository _auth;

  Future<void> requestEmail(String email) async {
    emit(const ResetPasswordState(phase: ResetPhase.sending));
    try {
      await _auth.forgotPasswordEmail(email);
      emit(const ResetPasswordState(phase: ResetPhase.sent));
    } catch (e) {
      emit(ResetPasswordState(phase: ResetPhase.error, message: '$e'));
      emit(const ResetPasswordState(phase: ResetPhase.idle));
    }
  }

  Future<void> requestPhone(String phone) async {
    emit(const ResetPasswordState(phase: ResetPhase.sending));
    try {
      await _auth.forgotPasswordPhone(phone);
      emit(const ResetPasswordState(phase: ResetPhase.sent));
    } catch (e) {
      emit(ResetPasswordState(phase: ResetPhase.error, message: '$e'));
      emit(const ResetPasswordState(phase: ResetPhase.idle));
    }
  }
}

class EmailResetCubit extends Cubit<ResetPasswordState> {
  EmailResetCubit(this._auth) : super(const ResetPasswordState());

  final AuthRepository _auth;

  Future<void> submit({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    emit(const ResetPasswordState(phase: ResetPhase.resetting));
    try {
      await _auth.resetPasswordEmail(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      emit(const ResetPasswordState(phase: ResetPhase.done));
    } catch (e) {
      emit(ResetPasswordState(phase: ResetPhase.error, message: '$e'));
      emit(const ResetPasswordState(phase: ResetPhase.idle));
    }
  }
}

