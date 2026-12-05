// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_doctors.dart';

String doctorSpecialtyLabel(AppLocalizations l10n, DoctorSpecialty specialty) =>
    switch (specialty) {
      DoctorSpecialty.neonatology => l10n.doctorSpecialtyNeonatology,
      DoctorSpecialty.pediatrics => l10n.doctorSpecialtyPediatrics,
      DoctorSpecialty.preterm => l10n.doctorSpecialtyPreterm,
    };

String doctorAvailabilityLabel(
  AppLocalizations l10n,
  DoctorAvailability availability,
) => switch (availability) {
  DoctorAvailability.today => l10n.doctorAvailableToday,
  DoctorAvailability.tomorrow => l10n.doctorAvailableTomorrow,
  DoctorAvailability.unavailable => l10n.doctorUnavailable,
};

IconData doctorChevron(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? Icons.chevron_left_rounded
    : Icons.chevron_right_rounded;

class DoctorInitialAvatar extends StatelessWidget {
  const DoctorInitialAvatar({super.key, required this.name, this.size = 56});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: AlignmentDirectional.center,
      decoration: BoxDecoration(
        gradient: AppColors.softHeroGradient,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.16)),
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: AppColors.primaryDeep,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class DoctorAvailabilityPill extends StatelessWidget {
  const DoctorAvailabilityPill({super.key, required this.availability});

  final DoctorAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (
      Color background,
      Color foreground,
      IconData icon,
    ) = switch (availability) {
      DoctorAvailability.today => (
        AppColors.primarySoft,
        AppColors.primaryDeep,
        Icons.check_circle_outline_rounded,
      ),
      DoctorAvailability.tomorrow => (
        AppColors.goldSoft,
        const Color(0xFFA47714),
        Icons.schedule_rounded,
      ),
      DoctorAvailability.unavailable => (
        AppColors.gray100,
        AppColors.gray500,
        Icons.block_rounded,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                doctorAvailabilityLabel(l10n, availability),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DoctorDemoNotice extends StatelessWidget {
  const DoctorDemoNotice({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon ?? Icons.info_outline_rounded,
            size: 16,
            color: AppColors.primaryDeep,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.primaryDeep, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
