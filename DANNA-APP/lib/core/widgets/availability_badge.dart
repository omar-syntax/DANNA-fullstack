// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/hospital.dart';
import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';

class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({
    super.key,
    required this.hospital,
    this.compact = false,
  });

  final HospitalSummary hospital;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = hospital.availability;

    final (Color foreground, Color background, String label) = switch (status) {
      HospitalAvailability.available => (
        AppColors.success,
        AppColors.successSoft,
        l10n.availabilityAvailable,
      ),
      HospitalAvailability.limited => (
        AppColors.warning,
        AppColors.warningSoft,
        l10n.availabilityLimited,
      ),
      HospitalAvailability.unknown => (
        AppColors.gray500,
        AppColors.gray100,
        l10n.availabilityUnknown,
      ),
    };
    final displayLabel = status == HospitalAvailability.unknown
        ? label
        : '$label ${l10n.availabilityReportedSuffix}';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: foreground.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: compact ? 6 : 7,
            height: compact ? 6 : 7,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              displayLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (compact
                          ? theme.textTheme.labelSmall
                          : theme.textTheme.labelMedium)
                      ?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 10.5 : 11.5,
                        height: 1.1,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
