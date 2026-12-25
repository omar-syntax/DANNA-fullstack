import 'dart:math' as math;
import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/hospital_search_bar.dart';
import '../../../l10n/generated/app_localizations.dart';

/// DANNA's home experience.
///
/// The screen is deliberately editorial: a warm photographic hero framed by
/// layered brand gradients, then an asymmetric "bento" of the four real
/// destinations. Everything here is presentation only — navigation and data
/// still live in their existing pages and providers.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _reduceMotion = true;
      _entrance.value = 1;
    } else if (_entrance.value == 0) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  /// Staggered, one-shot entrance. It never repeats, so scrolling and
  /// `pumpAndSettle` remain deterministic.
  Widget _reveal({required double start, required Widget child}) {
    if (_reduceMotion) return child;
    final animation = CurvedAnimation(
      parent: _entrance,
      curve: Interval(
        start,
        math.min(1.0, start + 0.6),
        curve: AppMotion.enterCurve,
      ),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFB),
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: IgnorePointer(child: _HomeBackdrop())),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsetsDirectional.only(
                    top: AppSpacing.sm,
                    bottom:
                        AppSpacing.floatingNavSpace(context) + AppSpacing.lg,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _reveal(
                          start: 0,
                          child: _BrandBar(kicker: l10n.homeBrandKicker),
                        ),
                        const SizedBox(height: 18),
                        _reveal(
                          start: 0.06,
                          child: _HeroSection(
                            title: l10n.homeHeroTitle,
                            subtitle: l10n.homeHeroSubtitle,
                            tag: l10n.homeReportedShort,
                            searchHint: l10n.homeHeroSearchHint,
                            filterTooltip: l10n.searchFilters,
                            photoAlt: l10n.homePhotoAlt,
                            onSearch: () => context.go('/explore'),
                            onFilter: () => context.go('/explore?filters=1'),
                          ),
                        ),
                        const SizedBox(height: 26),
                        _reveal(
                          start: 0.16,
                          child: _SectionHeader(
                            eyebrow: l10n.homeQuickAccess,
                            title: l10n.homeExploreCare,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _reveal(
                          start: 0.24,
                          child: _ShowcaseCard(
                            key: const ValueKey<String>('home-card-hospitals'),
                            badge: l10n.homeHospitalBadge,
                            title: l10n.homeHospitalsNurseries,
                            body: l10n.homeCardHospitalsBody,
                            icon: Icons.local_hospital_rounded,
                            imageAsset:
                                'assets/images/handoff/home-hero-nicu.jpg',
                            imageKey: const ValueKey<String>(
                              'home-card-hospitals-image',
                            ),
                            onTap: () => context.push('/hospitals'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _reveal(
                          start: 0.32,
                          child: _TwinFeatureRow(
                            first: _HalfFeatureCard(
                              key: const ValueKey<String>('home-card-doctors'),
                              title: l10n.homeDoctors,
                              body: l10n.homeCardDoctorsBody,
                              icon: Icons.medical_services_rounded,
                              accent: AppColors.primary,
                              tint: const Color(0xFFE9F8FB),
                              imageAsset: 'assets/images/handoff/onboarding-2-doctor-with-baby.jpg',
                              imageKey: const ValueKey<String>(
                                'home-card-doctors-image',
                              ),
                              imageAlignment: const Alignment(0, -0.32),
                              onTap: () => context.push('/doctors'),
                            ),
                            second: _HalfFeatureCard(
                              key: const ValueKey<String>(
                                'home-card-community',
                              ),
                              title: l10n.homeCommunity,
                              body: l10n.homeCardCommunityBody,
                              icon: Icons.forum_rounded,
                              accent: const Color(0xFFD99A2B),
                              tint: const Color(0xFFFFF5E2),
                              imageAsset: 'assets/images/mother_baby_hero.jpg',
                              imageKey: const ValueKey<String>(
                                'home-card-community-image',
                              ),
                              imageAlignment: Alignment.center,
                              onTap: () => context.go('/community'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _reveal(
                          start: 0.4,
                          child: _ShowcaseCard(
                            key: const ValueKey<String>('home-card-articles'),
                            badge: l10n.homeArticlesBadge,
                            title: l10n.homeArticles,
                            body: l10n.homeCardArticlesBody,
                            icon: Icons.menu_book_rounded,
                            imageAsset:
                                'assets/images/handoff/home-hero-nicu.jpg',
                            imageKey: const ValueKey<String>(
                              'home-card-articles-image',
                            ),
                            onTap: () => context.push('/articles'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _reveal(
                          start: 0.48,
                          child: _StoreCard(
                            key: const ValueKey<String>('home-card-store'),
                            badge: l10n.homeStoreBadge,
                            title: l10n.homeStore,
                            body: l10n.homeCardStoreBody,
                            imageAsset: 'assets/images/handoff/store-banner-and-products.jpg',
                            imageKey: const ValueKey<String>(
                              'home-card-store-image',
                            ),
                            onTap: () => context.push('/store'),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _reveal(
                          start: 0.56,
                          child: _TrustNote(text: l10n.homeTrustNote),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Atmosphere
// ---------------------------------------------------------------------------

class _HomeBackdrop extends StatelessWidget {
  const _HomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFFDFEFE),
            Color(0xFFF1FAFB),
            Color(0xFFF7FAFC),
          ],
          stops: <double>[0, 0.42, 1],
        ),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -150,
            end: -90,
            child: _Orb(
              size: 350,
              color: AppColors.primaryMint.withValues(alpha: 0.2),
            ),
          ),
          PositionedDirectional(
            top: 300,
            start: -140,
            child: _Orb(
              size: 310,
              color: AppColors.gold.withValues(alpha: 0.16),
            ),
          ),
          PositionedDirectional(
            bottom: -90,
            end: -70,
            child: _Orb(
              size: 340,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Card imagery
// ---------------------------------------------------------------------------

/// Full-height photo plate pinned to the end side of a wide card. A gradient
/// in the card's base colour fades the photo into the text area so titles stay
/// readable in both LTR and RTL.
class _CardSideImage extends StatelessWidget {
  const _CardSideImage({
    required this.asset,
    required this.imageKey,
    required this.fadeColor,
    this.alignment = Alignment.center,
    this.widthFactor = 0.46,
  });

  final String asset;
  final Key imageKey;
  final Color fadeColor;
  final Alignment alignment;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FractionallySizedBox(
          widthFactor: widthFactor,
          heightFactor: 1,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(
                asset,
                key: imageKey,
                fit: BoxFit.cover,
                alignment: alignment,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: <Color>[
                      fadeColor,
                      fadeColor.withValues(alpha: 0.72),
                      fadeColor.withValues(alpha: 0),
                    ],
                    stops: const <double>[0, 0.44, 1],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      fadeColor.withValues(alpha: 0.16),
                      Colors.transparent,
                      fadeColor.withValues(alpha: 0.24),
                    ],
                    stops: const <double>[0, 0.45, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded photo banner for the compact feature cards, with a floating icon
/// chip and open affordance layered over the image.
class _FeaturePhoto extends StatelessWidget {
  const _FeaturePhoto({
    required this.asset,
    required this.imageKey,
    required this.alignment,
    required this.accent,
    required this.tint,
    required this.icon,
  });

  final String asset;
  final Key imageKey;
  final Alignment alignment;
  final Color accent;
  final Color tint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 96,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              asset,
              key: imageKey,
              fit: BoxFit.cover,
              alignment: alignment,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.transparent,
                    tint.withValues(alpha: 0.16),
                    tint.withValues(alpha: 0.94),
                  ],
                  stops: const <double>[0, 0.58, 1],
                ),
              ),
            ),
            PositionedDirectional(
              top: 8,
              start: 8,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
                child: Transform.flip(
                  flipX: Directionality.of(context) == TextDirection.rtl,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 15,
                    color: accent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Brand header
// ---------------------------------------------------------------------------

class _BrandBar extends StatelessWidget {
  const _BrandBar({required this.kicker});

  final String kicker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final showWordmark = constraints.maxWidth >= 360;
        return Row(
          children: <Widget>[
            const _LogoBadge(),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    rtl ? 'ضنى' : 'DANNA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: rtl ? 24 : 21,
                      height: 1.1,
                      letterSpacing: rtl ? 0 : 3.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    rtl ? kicker : kicker.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 9.5,
                      height: 1.3,
                      letterSpacing: rtl ? 0 : 1.6,
                    ),
                  ),
                ],
              ),
            ),
            if (showWordmark) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              _WordmarkChip(text: rtl ? 'DANNA' : 'ضنى'),
            ],
          ],
        );
      },
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
        boxShadow: AppDecorations.softShadow,
      ),
      child: Image.asset(
        'assets/images/handoff/danna-logo-transparent.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _WordmarkChip extends StatelessWidget {
  const _WordmarkChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final latin = text == 'DANNA';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: Colors.white),
        boxShadow: AppDecorations.softShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
              height: 1.1,
              letterSpacing: latin ? 1.4 : 0,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.searchHint,
    required this.filterTooltip,
    required this.photoAlt,
    required this.onSearch,
    required this.onFilter,
  });

  final String title;
  final String subtitle;
  final String tag;
  final String searchHint;
  final String filterTooltip;
  final String photoAlt;
  final VoidCallback onSearch;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(30);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33102F50),
            blurRadius: 34,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Semantics(
                image: true,
                label: photoAlt,
                child: Image.asset(
                  'assets/images/handoff/onboarding-3-mother-with-baby.jpg',
                  key: const ValueKey<String>('home-hero-image'),
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.18),
                  excludeFromSemantics: true,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      AppColors.navy.withValues(alpha: 0.34),
                      AppColors.navy.withValues(alpha: 0.16),
                      AppColors.navy.withValues(alpha: 0.74),
                      AppColors.navy.withValues(alpha: 0.96),
                    ],
                    stops: const <double>[0, 0.32, 0.68, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: <Color>[
                      AppColors.navy.withValues(alpha: 0.5),
                      AppColors.navy.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                    stops: const <double>[0, 0.44, 1],
                  ),
                ),
              ),
            ),
            const PositionedDirectional(top: 16, end: 16, child: _HeroSpark()),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: 100),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _GlassTag(
                      icon: Icons.verified_user_outlined,
                      label: tag,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 29,
                      height: rtl ? 1.45 : 1.22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: rtl ? 0 : -0.4,
                      shadows: const <Shadow>[
                        Shadow(
                          color: Color(0x44000000),
                          blurRadius: 14,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 12.5,
                      height: rtl ? 1.7 : 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HospitalSearchBar(
                    hint: searchHint,
                    onTap: onSearch,
                    onFilterTap: onFilter,
                    filterTooltip: filterTooltip,
                    prominentFilter: true,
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

class _HeroSpark extends StatelessWidget {
  const _HeroSpark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _ring(104, 0.1),
          _ring(78, 0.16),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Colors.white.withValues(alpha: 0.3),
                  Colors.white.withValues(alpha: 0.12),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              size: 19,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: alpha)),
      ),
    );
  }
}

class _GlassTag extends StatelessWidget {
  const _GlassTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 288),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.navy.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 14, color: AppColors.gold),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section heading
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Row(
      children: <Widget>[
        Container(
          width: 4,
          height: 30,
          decoration: BoxDecoration(
            gradient: AppColors.tealGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                rtl ? eyebrow : eyebrow.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 9.5,
                  letterSpacing: rtl ? 0 : 1.8,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.goldSoft,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 17,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Feature cards — asymmetric bento
// ---------------------------------------------------------------------------

class _ShowcaseCard extends StatelessWidget {
  const _ShowcaseCard({
    super.key,
    required this.badge,
    required this.title,
    required this.body,
    required this.icon,
    required this.imageAsset,
    required this.imageKey,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String body;
  final IconData icon;
  final String imageAsset;
  final Key imageKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(28);

    return _Pressable(
      onTap: onTap,
      borderRadius: radius,
      semanticLabel: title,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x33087880),
              blurRadius: 30,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    Color(0xFF066E72),
                    AppColors.primary,
                    AppColors.primaryMint,
                  ],
                  stops: <double>[0, 0.55, 1],
                ),
              ),
              child: InkWell(
                onTap: onTap,
                splashColor: Colors.white.withValues(alpha: 0.1),
                highlightColor: Colors.transparent,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: _CardSideImage(
                        asset: imageAsset,
                        imageKey: imageKey,
                        alignment: Alignment.center,
                        fadeColor: const Color(0xFF0A7B7D),
                      ),
                    ),
                    PositionedDirectional(
                      top: -70,
                      end: -50,
                      child: _Orb(
                        size: 200,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: -90,
                      start: -40,
                      child: _Orb(
                        size: 190,
                        color: AppColors.accent.withValues(alpha: 0.3),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        18,
                        20,
                        20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              _EyebrowPill(label: badge, light: true),
                              const Spacer(),
                              const _ArrowChip(light: true),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _IconBloom(
                            icon: icon,
                            size: 54,
                            accent: AppColors.primaryMint,
                            light: true,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              height: rtl ? 1.4 : 1.15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: 12.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TwinFeatureRow extends StatelessWidget {
  const _TwinFeatureRow({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 330) {
          return Column(
            children: <Widget>[first, const SizedBox(height: 12), second],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(child: first),
              const SizedBox(width: 12),
              Expanded(child: second),
            ],
          ),
        );
      },
    );
  }
}

class _HalfFeatureCard extends StatelessWidget {
  const _HalfFeatureCard({
    super.key,
    required this.title,
    required this.body,
    required this.icon,
    required this.accent,
    required this.tint,
    required this.imageAsset,
    required this.imageKey,
    this.imageAlignment = Alignment.center,
    required this.onTap,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color accent;
  final Color tint;
  final String imageAsset;
  final Key imageKey;
  final Alignment imageAlignment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(24);

    return _Pressable(
      onTap: onTap,
      borderRadius: radius,
      semanticLabel: title,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppDecorations.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[Colors.white, tint],
                ),
                border: Border.all(color: Colors.white, width: 1.2),
              ),
              child: InkWell(
                onTap: onTap,
                splashColor: accent.withValues(alpha: 0.08),
                highlightColor: Colors.transparent,
                child: Stack(
                  children: <Widget>[
                    PositionedDirectional(
                      top: -36,
                      end: -30,
                      child: _Orb(
                        size: 132,
                        color: accent.withValues(alpha: 0.16),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _FeaturePhoto(
                            asset: imageAsset,
                            imageKey: imageKey,
                            alignment: imageAlignment,
                            accent: accent,
                            tint: tint,
                            icon: icon,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Container(
                                width: 22,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Transform.flip(
                                flipX:
                                    Directionality.of(context) ==
                                    TextDirection.rtl,
                                child: Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 16,
                                  color: accent.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              height: rtl ? 1.4 : 1.2,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.onSurfaceMuted,
                              fontSize: 11.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({
    super.key,
    required this.badge,
    required this.title,
    required this.body,
    required this.imageAsset,
    required this.imageKey,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String body;
  final String imageAsset;
  final Key imageKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(26);

    return _Pressable(
      onTap: onTap,
      borderRadius: radius,
      semanticLabel: title,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x2E102F50),
              blurRadius: 26,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    AppColors.navy,
                    Color(0xFF153F5C),
                    AppColors.primaryDeep,
                  ],
                ),
              ),
              child: InkWell(
                onTap: onTap,
                splashColor: Colors.white.withValues(alpha: 0.1),
                highlightColor: Colors.transparent,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: _CardSideImage(
                        asset: imageAsset,
                        imageKey: imageKey,
                        alignment: const Alignment(0, -0.1),
                        fadeColor: const Color(0xFF123D58),
                        widthFactor: 0.4,
                      ),
                    ),
                    PositionedDirectional(
                      top: -60,
                      end: -40,
                      child: _Orb(
                        size: 170,
                        color: AppColors.gold.withValues(alpha: 0.22),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: <Widget>[
                          const _IconBloom(
                            icon: Icons.shopping_bag_rounded,
                            size: 48,
                            accent: AppColors.gold,
                            iconColor: AppColors.navy,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: const BoxDecoration(
                                        color: AppColors.gold,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        badge,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.gold,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          height: 1.2,
                                          letterSpacing: rtl ? 0 : 1.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    height: rtl ? 1.35 : 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 11.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const _ArrowChip(light: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsetsDirectional.only(top: 1),
          child: Icon(
            Icons.shield_outlined,
            size: 15,
            color: AppColors.gray400,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.gray400,
              fontSize: 10.5,
              height: 1.55,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared primitives
// ---------------------------------------------------------------------------

class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.onTap,
    required this.borderRadius,
    required this.semanticLabel,
    required this.child,
  });

  final VoidCallback onTap;
  final BorderRadius borderRadius;
  final String semanticLabel;
  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed ? 0.974 : 1,
          duration: reduceMotion ? Duration.zero : AppMotion.micro,
          curve: AppMotion.pressCurve,
          child: widget.child,
        ),
      ),
    );
  }
}

class _IconBloom extends StatelessWidget {
  const _IconBloom({
    required this.icon,
    required this.size,
    required this.accent,
    this.light = false,
    this.iconColor,
  });

  final IconData icon;
  final double size;
  final Color accent;
  final bool light;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: light
              ? <Color>[
                  Colors.white.withValues(alpha: 0.3),
                  Colors.white.withValues(alpha: 0.12),
                ]
              : <Color>[accent, Color.lerp(accent, Colors.white, 0.28)!],
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: Colors.white.withValues(alpha: light ? 0.4 : 0.62),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: light
                ? const Color(0x33000000)
                : accent.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor ?? Colors.white, size: size * 0.48),
    );
  }
}

class _ArrowChip extends StatelessWidget {
  const _ArrowChip({this.light = false});

  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : AppColors.primary;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.16)
            : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: light
              ? Colors.white.withValues(alpha: 0.28)
              : color.withValues(alpha: 0.16),
        ),
      ),
      child: Transform.flip(
        flipX: rtl,
        child: Icon(Icons.arrow_forward_rounded, size: 18, color: color),
      ),
    );
  }
}

class _EyebrowPill extends StatelessWidget {
  const _EyebrowPill({required this.label, this.light = false});

  final String label;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final color = light ? Colors.white : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.16)
            : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(
          color: light
              ? Colors.white.withValues(alpha: 0.24)
              : color.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: light ? AppColors.gold : color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: light ? Colors.white.withValues(alpha: 0.94) : color,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: rtl ? 0 : 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
