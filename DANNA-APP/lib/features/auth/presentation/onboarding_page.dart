import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'locale_controller.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const int _pageCount = 3;

  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int page) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _pageController.animateToPage(
      page,
      duration: AppMotion.effective(
        context,
        reduceMotion ? Duration.zero : AppMotion.standard,
      ),
      curve: AppMotion.moveCurve,
    );
  }

  Future<void> _finish() async {
    await ref.read(onboardingCompleteProvider.notifier).complete();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final slides = <_OnboardingSlide>[
      _OnboardingSlide(
        image: 'assets/images/handoff/onboarding-1-newborn.jpg',
        alignment: const Alignment(0, -0.16),
        title: l10n.onboardingTitle1,
        body: l10n.onboardingBody1,
      ),
      _OnboardingSlide(
        image: 'assets/images/handoff/onboarding-2-doctor-with-baby.jpg',
        alignment: const Alignment(0, -0.4),
        title: l10n.onboardingTitle2,
        body: l10n.onboardingBody2,
      ),
      _OnboardingSlide(
        image: 'assets/images/handoff/onboarding-3-mother-with-baby.jpg',
        alignment: const Alignment(0, -0.44),
        title: l10n.onboardingTitle3,
        body: l10n.onboardingBody3,
      ),
    ];

    final isLast = _currentPage == _pageCount - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final safeInsets = MediaQuery.paddingOf(context);
          final compact = constraints.maxHeight < 680;
          final photoHeight = constraints.maxHeight * (compact ? 0.56 : 0.62);

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                height: photoHeight,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pageCount,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) =>
                      _OnboardingSlideView(slide: slides[index]),
                ),
              ),
              Positioned(
                left: 22,
                top: safeInsets.top + 20,
                child: _SkipChip(label: l10n.skip, onTap: _finish),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: safeInsets.bottom + (compact ? 20 : 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AnimatedSwitcher(
                          duration: AppMotion.effective(
                            context,
                            const Duration(milliseconds: 340),
                          ),
                          switchInCurve: AppMotion.enterCurve,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            final offset = Tween<Offset>(
                              begin: const Offset(0, 0.06),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: offset,
                                child: child,
                              ),
                            );
                          },
                          child: Column(
                            key: ValueKey<int>(_currentPage),
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                slides[_currentPage].title,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: compact ? 23 : 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 62,
                                ),
                                child: Text(
                                  slides[_currentPage].body,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: compact ? 13.5 : 14.5,
                                    height: 1.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _DotsIndicator(
                          count: _pageCount,
                          current: _currentPage,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          child: PrimaryButton(
                            label: isLast
                                ? l10n.getStarted
                                : l10n.onboardingContinue,
                            onPressed: () {
                              if (isLast) {
                                _finish();
                              } else {
                                _animateTo(_currentPage + 1);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.image,
    required this.alignment,
    required this.title,
    required this.body,
  });

  final String image;
  final Alignment alignment;
  final String title;
  final String body;
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          slide.image,
          fit: BoxFit.cover,
          alignment: slide.alignment,
          semanticLabel: slide.title,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Colors.transparent, Colors.white],
              stops: <double>[0.46, 0.99],
            ),
          ),
        ),
      ],
    );
  }
}

class _SkipChip extends StatelessWidget {
  const _SkipChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Material(
          color: Colors.white.withValues(alpha: 0.72),
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(count, (index) {
          final selected = index == current;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: AppMotion.effective(
                context,
                const Duration(milliseconds: 260),
              ),
              curve: Curves.easeOut,
              width: selected ? 24 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : const Color(0xFFCFDDE4),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
            ),
          );
        }),
      ),
    );
  }
}
