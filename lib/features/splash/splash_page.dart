import 'package:fixit_app/core/routing/app_router.dart';
import 'package:fixit_app/features/splash/splash_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/fixit_logo.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key, required this.deps});

  final AuthDeps deps;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashCubit(deps.session, deps.authRepository)..bootstrap(),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (p, c) => c.destination != null && p.destination != c.destination,
      listener: (context, state) {
        final d = state.destination;
        if (d == null) return;
        switch (d) {
          case SplashDestination.onboarding:
            context.go('/onboarding');
          case SplashDestination.login:
            context.go('/login');
          case SplashDestination.clientHome:
            context.go('/client/home');
          case SplashDestination.techHome:
            context.go('/tech/jobs');
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: const FixItLogo(size: 112),
              ),
              const SizedBox(height: 28),
              BlocBuilder<SplashCubit, SplashState>(
                builder: (context, s) {
                  return Text(
                    'v${s.appVersion}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  );
                },
              ),
              const SizedBox(height: 8),
              BlocBuilder<SplashCubit, SplashState>(
                builder: (context, s) {
                  final l10n = context.l10n;
                  if (s.serverOk == null) {
                    return const LoadingShimmer.circular(size: 24);
                  }
                  return Text(
                    s.serverOk == true ? l10n.splashServiceReachable : l10n.splashOfflineDemo,
                    style: Theme.of(context).textTheme.labelMedium,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

