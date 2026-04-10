import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/routing/go_router_refresh.dart';
import 'package:fixit_app/data/local/session_store.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/review_repository.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/features/auth/pages/forgot_password_page.dart';
import 'package:fixit_app/features/auth/pages/login_page.dart';
import 'package:fixit_app/features/auth/pages/register_page.dart';
import 'package:fixit_app/features/auth/pages/reset_password_page.dart';
import 'package:fixit_app/features/auth/pages/verify_otp_page.dart';
import 'package:fixit_app/features/client/booking/service_request_page.dart';
import 'package:fixit_app/features/client/home/client_home_page.dart';
import 'package:fixit_app/features/client/technicians/technician_list_page.dart';
import 'package:fixit_app/features/client/tracking/live_tracking_page.dart';
import 'package:fixit_app/features/client/technicians/technician_profile_page.dart';
import 'package:fixit_app/features/chat/chat_page.dart';
import 'package:fixit_app/features/onboarding/onboarding_page.dart';
import 'package:fixit_app/features/settings/edit_profile_page.dart';
import 'package:fixit_app/features/settings/settings_page.dart';
import 'package:fixit_app/features/splash/splash_page.dart';
import 'package:fixit_app/features/technician/earnings/earnings_page.dart';
import 'package:fixit_app/features/technician/jobs/tech_jobs_page.dart';
import 'package:fixit_app/features/technician/task/active_task_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:fixit_app/features/client/review/widgets/review_bottom_sheet.dart';
import 'package:flutter/material.dart';

import '../../data/models/booking_model.dart';

class _ReviewPageWrapper extends StatefulWidget {
  const _ReviewPageWrapper({
    required this.bookingId,
    required this.booking,
    required this.bookingRepository,
    required this.reviewRepository,
  });

  final String bookingId;
  final BookingModel? booking;
  final BookingRepository bookingRepository;
  final ReviewRepository reviewRepository;

  @override
  State<_ReviewPageWrapper> createState() => _ReviewPageWrapperState();
}

class _ReviewPageWrapperState extends State<_ReviewPageWrapper> {
  BookingModel? _booking;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    if (_booking == null) {
      _loadBooking();
    } else {
      _showReview();
    }
  }

  Future<void> _loadBooking() async {
    setState(() => _loading = true);
    try {
      final bookings = await widget.bookingRepository.myBookings();
      final b = bookings.firstWhere((e) => e.id == widget.bookingId);
      if (mounted) {
        setState(() {
          _booking = b;
          _loading = false;
        });
        _showReview();
      }
    } catch (_) {
      if (mounted) context.go('/client/home');
    }
  }

  void _showReview() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _booking == null) return;
      
      ReviewBottomSheet.show(
        context,
        technicianId: _booking!.technicianId ?? '',
        technicianName: _booking!.technicianName ?? '',
        bookingId: _booking!.id,
        technicianImage: _booking!.technicianImage,
        onReviewSubmitted: () {
          if (mounted) context.go('/client/home');
        },
      ).then((_) {
        if (mounted) context.go('/client/home');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _loading ? const CircularProgressIndicator() : const SizedBox.shrink(),
      ),
    );
  }
}

class AuthDeps {
  const AuthDeps({
    required this.authBloc,
    required this.session,
    required this.authRepository,
    required this.userRepository,
    required this.bookingRepository,
    required this.technicianRepository,
    required this.reviewRepository,
    required this.socketService,
  });

  final AuthBloc authBloc;
  final SessionStore session;
  final AuthRepository authRepository;
  final UserRepository userRepository;
  final BookingRepository bookingRepository;
  final TechnicianRepository technicianRepository;
  final ReviewRepository reviewRepository;
  final SocketService socketService;
}

GoRouter createAppRouter(AuthDeps deps) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(deps.authBloc.stream),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == '/splash') return null;

      final onboard = deps.session.onboardingDone;
      if (!onboard && loc != '/onboarding') return '/onboarding';

      final auth = deps.authBloc.state;
      final isAuth = auth is AuthAuthenticated;
      final public = loc == '/login' ||
          loc == '/register' ||
          loc == '/forgot' ||
          loc == '/settings' ||
          loc.startsWith('/reset-password') ||
          loc.startsWith('/verify-otp') ||
          loc == '/onboarding';

      if (loc == '/onboarding' && auth is AuthAuthenticated) {
        final user = auth.user;
        return user.role == UserRole.technician ? '/tech/jobs' : '/client/home';
      }

      if (!isAuth && !public) return '/login';

      if (auth is AuthAuthenticated) {
        final user = auth.user;
        if (public &&
            loc != '/onboarding' &&
            !loc.startsWith('/verify-otp') &&
            loc != '/settings') {
          return user.role == UserRole.technician ? '/tech/jobs' : '/client/home';
        }
        if (loc.startsWith('/client') && user.role != UserRole.client) {
          return '/tech/jobs';
        }
        if (loc.startsWith('/tech') && user.role != UserRole.technician) {
          return '/client/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (context, state) => EditProfilePage(userRepository: deps.userRepository),
          ),
        ],
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => SplashPage(deps: deps),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingPage(session: deps.session),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => BlocProvider.value(
          value: deps.authBloc,
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => BlocProvider.value(
          value: deps.authBloc,
          child: const RegisterPage(),
        ),
      ),
      GoRoute(
        path: '/forgot',
        builder: (context, state) => ForgotPasswordPage(repository: deps.authRepository),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return ResetPasswordPage(
            authRepository: deps.authRepository,
            email: email,
          );
        },
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];
          final phone = state.uri.queryParameters['phone'];
          return BlocProvider.value(
            value: deps.authBloc,
            child: VerifyOtpPage(email: email, phone: phone),
          );
        },
      ),
      GoRoute(
        path: '/client/home',
        builder: (context, state) => BlocProvider.value(
          value: deps.authBloc,
          child: ClientHomePage(
            technicianRepository: deps.technicianRepository,
            bookingRepository: deps.bookingRepository,
          ),
        ),
      ),
      GoRoute(
        path: '/client/technicians',
        builder: (context, state) {
          final category = state.uri.queryParameters['category'];
          return TechnicianListPage(
            repository: deps.technicianRepository,
            initialCategory: category,
          );
        },
      ),
      GoRoute(
        path: '/client/technician-profile',
        builder: (context, state) {
          final tech = state.extra as TechnicianCard;
          return TechnicianProfilePage(technician: tech);
        },
      ),
      GoRoute(
        path: '/client/book',
        builder: (context, state) {
          final category = state.uri.queryParameters['category'];
          return ServiceRequestPage(
            bookingRepository: deps.bookingRepository,
            initialCategory: category,
          );
        },
      ),
      GoRoute(
        path: '/client/review/:bookingId',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          final booking = state.extra as BookingModel?;
          
          return BlocProvider.value(
            value: deps.authBloc,
            child: _ReviewPageWrapper(
              bookingId: bookingId,
              booking: booking,
              bookingRepository: deps.bookingRepository,
              reviewRepository: deps.reviewRepository,
            ),
          );
        },
      ),
      GoRoute(
        path: '/client/track/:bookingId',
        builder: (context, state) {
          final id = state.pathParameters['bookingId']!;

          final latRaw = state.uri.queryParameters['lat'] ?? '';
          final lngRaw = state.uri.queryParameters['lng'] ?? '';

          final latParsed = (latRaw == 'null' || latRaw.isEmpty) ? 0.0 : (double.tryParse(latRaw) ?? 0.0);
          final lngParsed = (lngRaw == 'null' || lngRaw.isEmpty) ? 0.0 : (double.tryParse(lngRaw) ?? 0.0);

          final lat = latParsed.isFinite ? latParsed : 0.0;
          final lng = lngParsed.isFinite ? lngParsed : 0.0;

          final booking = state.extra as BookingModel?;
          return LiveTrackingPage(
            bookingId: id,
            clientLat: lat,
            clientLng: lng,
            socketService: deps.socketService,
            bookingRepository: deps.bookingRepository,
            userRepository: deps.userRepository,
            technicianRepository: deps.technicianRepository,
            initialBooking: booking,
          );
        },
      ),
      GoRoute(
        path: '/tech/jobs',
        builder: (context, state) => BlocProvider.value(
          value: deps.authBloc,
          child: TechJobsPage(bookingRepository: deps.bookingRepository),
        ),
      ),
      GoRoute(
        path: '/tech/task/:bookingId',
        builder: (context, state) {
          final id = state.pathParameters['bookingId']!;
          final booking = state.extra as BookingModel?;
          return ActiveTaskPage(
            bookingId: id,
            bookingRepository: deps.bookingRepository,
            socketService: deps.socketService,
            userRepository: deps.userRepository,
            initialBooking: booking,
          );
        },
      ),
      GoRoute(
        path: '/tech/earnings',
        builder: (context, state) => const EarningsPage(),
      ),
      GoRoute(
        path: '/chat/:bookingId',
        builder: (context, state) {
          final id = state.pathParameters['bookingId']!;
          return ChatPage(bookingId: id);
        },
      ),
    ],
  );
}

