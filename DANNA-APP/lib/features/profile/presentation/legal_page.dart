// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Displays the privacy policy or the terms of service as a structured,
/// editorial legal document.
///
/// [kind] is either `privacy` or `terms`; anything else falls back to privacy.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPrivacy = kind != 'terms';
    final title = isPrivacy ? l10n.privacyTitle : l10n.termsTitle;
    final subtitle = isPrivacy
        ? l10n.legalPrivacySubtitle
        : l10n.legalTermsSubtitle;
    final lead = isPrivacy ? l10n.legalPrivacyLead : l10n.legalTermsLead;
    final sections = isPrivacy ? _privacySections(l10n) : _termsSections(l10n);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFC),
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: IgnorePointer(child: _LegalBackdrop())),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsetsDirectional.only(
                    top: AppSpacing.xs,
                    bottom:
                        MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppPageHeader(title: title, subtitle: subtitle),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const SizedBox(height: AppSpacing.md),
                            _LegalHero(
                              icon: isPrivacy
                                  ? Icons.shield_outlined
                                  : Icons.gavel_rounded,
                              label: l10n.legalUpdated,
                              lead: lead,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            for (
                              var i = 0;
                              i < sections.length;
                              i++
                            ) ...<Widget>[
                              _LegalSectionCard(
                                index: i + 1,
                                section: sections[i],
                              ),
                              if (i != sections.length - 1)
                                const SizedBox(height: AppSpacing.md),
                            ],
                            if (lead.trim().isNotEmpty) ...<Widget>[
                              const SizedBox(height: AppSpacing.lg),
                              _PendingCard(
                                title: l10n.legalPendingTitle,
                                body: l10n.legalPendingBody,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xl),
                            _LegalFooter(label: l10n.legalUpdated),
                          ],
                        ),
                      ),
                    ],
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

class _LegalSectionData {
  const _LegalSectionData(this.title, this.body, this.icon);

  final String title;
  final String body;
  final IconData icon;
}

List<_LegalSectionData> _privacySections(AppLocalizations l10n) {
  return <_LegalSectionData>[
    _LegalSectionData(
      l10n.privacyIntroTitle,
      l10n.privacyIntroBody,
      Icons.info_outline_rounded,
    ),
    _LegalSectionData(
      l10n.privacyCollectTitle,
      l10n.privacyCollectBody,
      Icons.folder_open_rounded,
    ),
    _LegalSectionData(
      l10n.privacyUseTitle,
      l10n.privacyUseBody,
      Icons.tune_rounded,
    ),
    _LegalSectionData(
      l10n.privacyLocationTitle,
      l10n.privacyLocationBody,
      Icons.location_on_outlined,
    ),
    _LegalSectionData(
      l10n.privacyAccountTitle,
      l10n.privacyAccountBody,
      Icons.manage_accounts_outlined,
    ),
    _LegalSectionData(
      l10n.privacyBookingTitle,
      l10n.privacyBookingBody,
      Icons.local_hospital_outlined,
    ),
    _LegalSectionData(
      l10n.privacySecurityTitle,
      l10n.privacySecurityBody,
      Icons.shield_outlined,
    ),
    _LegalSectionData(
      l10n.privacySharingTitle,
      l10n.privacySharingBody,
      Icons.share_outlined,
    ),
    _LegalSectionData(
      l10n.privacyRightsTitle,
      l10n.privacyRightsBody,
      Icons.verified_user_outlined,
    ),
    _LegalSectionData(
      l10n.privacyContactTitle,
      l10n.privacyContactBody,
      Icons.mark_email_unread_outlined,
    ),
  ];
}

List<_LegalSectionData> _termsSections(AppLocalizations l10n) {
  return <_LegalSectionData>[
    _LegalSectionData(
      l10n.termsIntroTitle,
      l10n.termsIntroBody,
      Icons.description_outlined,
    ),
    _LegalSectionData(
      l10n.termsAccountTitle,
      l10n.termsAccountBody,
      Icons.person_outline_rounded,
    ),
    _LegalSectionData(
      l10n.termsDiscoveryTitle,
      l10n.termsDiscoveryBody,
      Icons.travel_explore_rounded,
    ),
    _LegalSectionData(
      l10n.termsAvailabilityTitle,
      l10n.termsAvailabilityBody,
      Icons.event_busy_outlined,
    ),
    _LegalSectionData(
      l10n.termsBookingTitle,
      l10n.termsBookingBody,
      Icons.event_available_outlined,
    ),
    _LegalSectionData(
      l10n.termsCommunityTitle,
      l10n.termsCommunityBody,
      Icons.forum_outlined,
    ),
    _LegalSectionData(
      l10n.termsStoreTitle,
      l10n.termsStoreBody,
      Icons.shopping_bag_outlined,
    ),
    _LegalSectionData(
      l10n.termsMedicalTitle,
      l10n.termsMedicalBody,
      Icons.medical_information_outlined,
    ),
    _LegalSectionData(
      l10n.termsLiabilityTitle,
      l10n.termsLiabilityBody,
      Icons.balance_outlined,
    ),
    _LegalSectionData(
      l10n.termsChangesTitle,
      l10n.termsChangesBody,
      Icons.update_rounded,
    ),
    _LegalSectionData(
      l10n.termsContactTitle,
      l10n.termsContactBody,
      Icons.mark_email_unread_outlined,
    ),
  ];
}

// ---------------------------------------------------------------------------
// Atmosphere
// ---------------------------------------------------------------------------

class _LegalBackdrop extends StatelessWidget {
  const _LegalBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFFDFEFE),
            Color(0xFFF0F9FA),
            Color(0xFFF8FBFC),
          ],
          stops: <double>[0, 0.4, 1],
        ),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -140,
            end: -100,
            child: _Glow(
              size: 320,
              color: AppColors.primaryMint.withValues(alpha: 0.18),
            ),
          ),
          PositionedDirectional(
            top: 420,
            start: -150,
            child: _Glow(
              size: 300,
              color: AppColors.gold.withValues(alpha: 0.12),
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
// Hero
// ---------------------------------------------------------------------------

class _LegalHero extends StatelessWidget {
  const _LegalHero({
    required this.icon,
    required this.label,
    required this.lead,
  });

  final IconData icon;
  final String label;
  final String lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(AppSpacing.radiusXl);

    return Container(
      key: const ValueKey<String>('legal-hero'),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: <Color>[
                      AppColors.navy,
                      Color(0xFF0B5F6A),
                      AppColors.primary,
                    ],
                    stops: <double>[0, 0.55, 1],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: -60,
              end: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: -54,
              start: -30,
              child: Icon(
                icon,
                size: 150,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              Colors.white.withValues(alpha: 0.26),
                              Colors.white.withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(icon, color: AppColors.gold, size: 23),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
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
                              Flexible(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                    letterSpacing: rtl ? 0 : 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    lead,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 13.5,
                      height: rtl ? 1.8 : 1.6,
                      fontWeight: FontWeight.w500,
                    ),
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

// ---------------------------------------------------------------------------
// Sections
// ---------------------------------------------------------------------------

class _LegalSectionCard extends StatelessWidget {
  const _LegalSectionCard({required this.index, required this.section});

  final int index;
  final _LegalSectionData section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final palette = _accentPalette(index);
    final number = index.toString().padLeft(2, '0');

    return Container(
      key: ValueKey<String>('legal-section-$index'),
      decoration: AppDecorations.card(radius: AppSpacing.radiusXl),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.accent.withValues(alpha: 0.14)),
            ),
            child: Icon(section.icon, size: 21, color: palette.accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      number,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.accent.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: rtl ? 0 : 1.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        section.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: rtl ? 1.5 : 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _LegalBody(
                  text: section.body,
                  accent: palette.accent,
                  textColor: AppColors.gray700,
                  bodyHeight: rtl ? 1.85 : 1.65,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalBody extends StatelessWidget {
  const _LegalBody({
    required this.text,
    required this.accent,
    required this.textColor,
    this.bodyHeight = 1.65,
    this.fontSize = 13.5,
  });

  final String text;
  final Color accent;
  final Color textColor;
  final double bodyHeight;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: textColor,
      fontSize: fontSize,
      height: bodyHeight,
    );
    final blocks = _blocks(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var i = 0; i < blocks.length; i++) ...<Widget>[
          if (blocks[i].isBullet)
            _Bullet(
              text: blocks[i].text,
              style: style,
              accent: accent,
              bottomPadding: 7,
            )
          else
            Padding(
              padding: EdgeInsets.only(bottom: i == blocks.length - 1 ? 0 : 10),
              child: Text(blocks[i].text, style: style),
            ),
        ],
      ],
    );
  }

  /// Splits a localized body into paragraphs and bullets. Consecutive plain
  /// lines are joined into one paragraph; lines that start with a bullet are
  /// rendered separately.
  List<_BodyBlock> _blocks(String value) {
    final result = <_BodyBlock>[];
    final paragraph = StringBuffer();

    void flushParagraph() {
      final text = paragraph.toString().trim();
      paragraph.clear();
      if (text.isNotEmpty) result.add(_BodyBlock(text, isBullet: false));
    }

    for (final raw in value.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        flushParagraph();
        continue;
      }
      if (line.startsWith('•')) {
        flushParagraph();
        final bullet = line.replaceFirst('•', '').trim();
        if (bullet.isNotEmpty) result.add(_BodyBlock(bullet, isBullet: true));
      } else {
        if (paragraph.isNotEmpty) paragraph.write(' ');
        paragraph.write(line);
      }
    }
    flushParagraph();
    return result;
  }
}

class _BodyBlock {
  const _BodyBlock(this.text, {required this.isBullet});

  final String text;
  final bool isBullet;
}

class _Bullet extends StatelessWidget {
  const _Bullet({
    required this.text,
    required this.style,
    required this.accent,
    required this.bottomPadding,
  });

  final String text;
  final TextStyle? style;
  final Color accent;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pending / confirmation note
// ---------------------------------------------------------------------------

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      key: const ValueKey<String>('legal-pending'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[AppColors.goldSoft, Color(0xFFFFFBF0)],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.pending_actions_rounded,
                  size: 18,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _LegalBody(
            text: body,
            accent: AppColors.warning,
            textColor: AppColors.gray700,
            bodyHeight: rtl ? 1.8 : 1.6,
            fontSize: 12.5,
          ),
        ],
      ),
    );
  }
}

class _LegalFooter extends StatelessWidget {
  const _LegalFooter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(7),
          ),
          child: const Icon(
            Icons.verified_user_outlined,
            size: 13,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.gray500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

({Color accent, Color background}) _accentPalette(int index) {
  return switch (index % 4) {
    0 => (accent: AppColors.primary, background: AppColors.primarySoft),
    1 => (accent: const Color(0xFF1D8595), background: AppColors.accentSoft),
    2 => (accent: AppColors.warning, background: AppColors.goldSoft),
    _ => (accent: AppColors.navy, background: AppColors.navySoft),
  };
}
