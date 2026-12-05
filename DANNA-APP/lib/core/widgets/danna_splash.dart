import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Brand introduction. The only motion here is the logo reveal: the mark is
/// wiped in from top to bottom and settles from a soft blur into focus, then
/// the tagline fades in. No looping or decorative animation.
class DannaSplashScreen extends StatefulWidget {
  const DannaSplashScreen({super.key});

  @override
  State<DannaSplashScreen> createState() => _DannaSplashScreenState();
}

class _DannaSplashScreenState extends State<DannaSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoReveal;
  late final Animation<double> _taglineReveal;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.splash)
      ..forward();
    _logoReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.66, curve: Curves.easeOutCubic),
    );
    _taglineReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 0.96, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final appName = l10n?.appName ?? 'DANNA';
    final tagline =
        l10n?.brandTagline ?? 'Connecting Care. Protecting Beginnings.';
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      key: const ValueKey<String>('danna-splash'),
      backgroundColor: Colors.white,
      body: ColoredBox(
        key: const ValueKey<String>('danna-splash-background'),
        color: Colors.white,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const _SplashBackdrop(),
            SafeArea(
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final logoProgress = reduceMotion ? 1.0 : _logoReveal.value;
                    final taglineProgress = reduceMotion
                        ? 1.0
                        : _taglineReveal.value;
                    final blur = 7 * (1 - logoProgress);

                    Widget logo = Image.asset(
                      'assets/images/handoff/danna-logo-transparent.png',
                      width: 236,
                      fit: BoxFit.contain,
                      semanticLabel: appName,
                    );
                    if (blur > 0.05) {
                      logo = ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: blur,
                          sigmaY: blur,
                        ),
                        child: logo,
                      );
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        ClipRect(
                          clipper: _TopDownRevealClipper(logoProgress),
                          child: logo,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Opacity(
                          opacity: taglineProgress,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - taglineProgress)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                              ),
                              child: Text(
                                tagline,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  height: 1.6,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashBackdrop extends StatelessWidget {
  const _SplashBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFF7FCFC), Colors.white],
        ),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -110,
            end: -80,
            child: _Glow(
              size: 320,
              color: AppColors.accent.withValues(alpha: 0.22),
            ),
          ),
          PositionedDirectional(
            top: -90,
            start: -100,
            child: _Glow(
              size: 280,
              color: AppColors.gold.withValues(alpha: 0.18),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _TopDownRevealClipper extends CustomClipper<Rect> {
  const _TopDownRevealClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * progress.clamp(0.0, 1.0));

  @override
  bool shouldReclip(_TopDownRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}
