import 'package:fixit_app/core/graphql/fixit_graphql_client.dart';
import 'package:fixit_app/core/network/dio_client.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/routing/app_router.dart';
import 'package:fixit_app/core/settings/app_settings_cubit.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/local/session_store.dart';
import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/review_repository.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/features/location/bloc/location_cubit.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/l10n/app_localizations.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FixItApp extends StatefulWidget {
  const FixItApp({super.key});

  @override
  State<FixItApp> createState() => _FixItAppState();
}

class _FixItAppState extends State<FixItApp> {
  Object? _error;
  GoRouter? _router;
  AuthBloc? _authBloc;
  SessionStore? _session;
  AuthRepository? _authRepository;
  UserRepository? _userRepository;
  BookingRepository? _bookingRepository;
  TechnicianRepository? _technicianRepository;
  ReviewRepository? _reviewRepository;
  SocketService? _socketService;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    debugPrint('📦 [Bootstrap] Starting...');
    try {
      final prefs = await SharedPreferences.getInstance();
      debugPrint('📦 [Bootstrap] SharedPreferences loaded');
      final session = SessionStore(prefs);
      final dio = DioClient(
        readToken: session.readToken,
        writeToken: session.writeToken,
      ).dio;
      final authRepository = AuthRepository(dio, session);
      final userRepository = UserRepository(dio);
      final bookingRepository = BookingRepository(dio);
      final reviewRepository = ReviewRepository(dio);
      final gql = buildFixitGraphqlClient();
      final technicianRepository = TechnicianRepository(dio, gql);
      final socketService = SocketService();
      final authBloc = AuthBloc(authRepository, socketService)..add(const AuthStarted());

      debugPrint('📦 [Bootstrap] Creating router...');
      final router = createAppRouter(
        AuthDeps(
          authBloc: authBloc,
          session: session,
          authRepository: authRepository,
          userRepository: userRepository,
          bookingRepository: bookingRepository,
          technicianRepository: technicianRepository,
          reviewRepository: reviewRepository,
          socketService: socketService,
        ),
      );

      if (!mounted) return;
      debugPrint('📦 [Bootstrap] State update...');
      setState(() {
        _session = session;
        _authRepository = authRepository;
        _userRepository = userRepository;
        _bookingRepository = bookingRepository;
        _technicianRepository = technicianRepository;
        _reviewRepository = reviewRepository;
        _socketService = socketService;
        _authBloc = authBloc;
        _router = router;
      });
      debugPrint('📦 [Bootstrap] Completed');
    } catch (e, st) {
      debugPrint('❌ [Bootstrap Error] $e\n$st');
      if (mounted) {
        setState(() => _error = '$e\n$st');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(
                builder: (context) {
                  return Text(
                    '${context.l10n.appStartFailed}\n$_error',
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ),
          ),
        ),
      );
    }
    if (_router == null ||
        _authBloc == null ||
        _session == null ||
        _authRepository == null ||
        _userRepository == null ||
        _bookingRepository == null ||
        _technicianRepository == null ||
        _reviewRepository == null ||
        _socketService == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Center(child: LoadingShimmer.circular(size: 32)),
        ),
      );
    }

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _session!),
        RepositoryProvider.value(value: _authRepository!),
        RepositoryProvider.value(value: _userRepository!),
        RepositoryProvider.value(value: _bookingRepository!),
        RepositoryProvider.value(value: _technicianRepository!),
        RepositoryProvider.value(value: _reviewRepository!),
        RepositoryProvider.value(value: _socketService!),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc!),
          BlocProvider(
            create: (context) => LocationCubit(_socketService!, _userRepository!, _authBloc!),
            lazy: false,
          ),
          BlocProvider(create: (_) => AppSettingsCubit(_session!)),
        ],
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, settings) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              title: 'FixIt',
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: settings.themeMode,
              locale: settings.locale,
              localeResolutionCallback: (device, supported) {
                if (settings.locale != null) return settings.locale!;
                if (device != null) {
                  for (final l in supported) {
                    if (l.languageCode == device.languageCode) return l;
                  }
                }
                return const Locale('en');
              },
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router!,
            );
          },
        ),
      ),
    );
  }
}

