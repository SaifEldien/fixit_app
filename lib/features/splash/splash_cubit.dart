import 'package:dio/dio.dart';
import 'package:fixit_app/core/config/app_config.dart';
import 'package:fixit_app/data/local/session_store.dart';
import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum SplashDestination { onboarding, login, clientHome, techHome }

class SplashState {
  const SplashState({
    this.appVersion = '',
    this.serverOk,
    this.destination,
    this.message,
  });

  final String appVersion;
  final bool? serverOk;
  final SplashDestination? destination;
  final String? message;

  SplashState copyWith({
    String? appVersion,
    bool? serverOk,
    SplashDestination? destination,
    String? message,
  }) =>
      SplashState(
        appVersion: appVersion ?? this.appVersion,
        serverOk: serverOk ?? this.serverOk,
        destination: destination ?? this.destination,
        message: message ?? this.message,
      );
}

class SplashCubit extends Cubit<SplashState> {
  SplashCubit(
    this._session,
    this._auth,
  ) : super(const SplashState());

  final SessionStore _session;
  final AuthRepository _auth;

  Future<void> bootstrap() async {
    final info = await PackageInfo.fromPlatform();
    emit(state.copyWith(appVersion: info.version));

    try {
      final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
      final path = AppConfig.versionCheckPath.startsWith('/')
          ? AppConfig.versionCheckPath
          : '/${AppConfig.versionCheckPath}';
      await dio.get(path).timeout(const Duration(seconds: 5));
      emit(state.copyWith(serverOk: true));
    } catch (_) {
      emit(state.copyWith(serverOk: false, message: 'Version check unreachable (optional).'));
    }

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    if (!_session.onboardingDone) {
      emit(state.copyWith(destination: SplashDestination.onboarding));
      return;
    }

    final user = await _auth.currentUser();
    final token = await _auth.token();
    if (user != null && token != null && token.isNotEmpty) {
      emit(
        state.copyWith(
          destination: user.role == UserRole.technician
              ? SplashDestination.techHome
              : SplashDestination.clientHome,
        ),
      );
      return;
    }

    emit(state.copyWith(destination: SplashDestination.login));
  }
}

