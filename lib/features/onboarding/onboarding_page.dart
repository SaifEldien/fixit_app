import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/local/session_store.dart';
import 'package:fixit_app/features/onboarding/onboarding_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.session});

  final SessionStore session;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(session),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _controller = PageController();

  static const _icons = [
    Icons.location_searching_rounded,
    Icons.map_rounded,
    Icons.verified_user_rounded,
  ];

  static const _slideCount = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<(String title, String subtitle)> _copy(BuildContext context) {
    final l = context.l10n;
    return [
      (l.onboardingSlide1Title, l.onboardingSlide1Subtitle),
      (l.onboardingSlide2Title, l.onboardingSlide2Subtitle),
      (l.onboardingSlide3Title, l.onboardingSlide3Subtitle),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = _copy(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => context.push('/settings'),
                  ),
                  TextButton(
                    onPressed: () async {
                      await context.read<OnboardingCubit>().complete();
                      if (context.mounted) context.go('/login');
                    },
                    child: Text(l10n.onboardingSkip),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slideCount,
                onPageChanged: (i) => context.read<OnboardingCubit>().goToPage(i),
                itemBuilder: (context, i) {
                  final s = slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_icons[i], size: 120, color: AppTheme.brand),
                        const SizedBox(height: 32),
                        Text(
                          s.$1,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.$2,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _controller,
                    count: _slideCount,
                    effect: ExpandingDotsEffect(
                      activeDotColor: AppTheme.brand,
                      dotColor: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<OnboardingCubit, int>(
                    builder: (context, page) {
                      final last = page == _slideCount - 1;
                      return FilledButton(
                        onPressed: () async {
                          if (last) {
                            await context.read<OnboardingCubit>().complete();
                            if (context.mounted) context.go('/login');
                          } else {
                            await _controller.nextPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        },
                        child: Text(last ? l10n.onboardingGetStarted : l10n.onboardingNext),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

