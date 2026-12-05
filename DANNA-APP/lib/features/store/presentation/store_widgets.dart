// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_store.dart';

String storeCategoryLabel(AppLocalizations l10n, StoreCategory category) =>
    switch (category) {
      StoreCategory.clothing => l10n.storeCategoryClothing,
      StoreCategory.feeding => l10n.storeCategoryFeeding,
      StoreCategory.care => l10n.storeCategoryCare,
      StoreCategory.hygiene => l10n.storeCategoryHygiene,
      StoreCategory.sleeping => l10n.storeCategorySleeping,
      StoreCategory.toys => l10n.storeCategoryToys,
      StoreCategory.essentials => l10n.storeCategoryEssentials,
      StoreCategory.other => l10n.storeCategoryEssentials,
    };

String storePriceLabel(AppLocalizations l10n, num price) =>
    '${price.toStringAsFixed(2)} ${l10n.storeCurrency}';

class StoreDemoNotice extends StatelessWidget {
  const StoreDemoNotice({super.key, required this.text, this.icon});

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

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    this.min = 1,
    this.compact = false,
  });

  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final int min;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = compact ? 28.0 : 34.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: l10n.storeDecreaseQuantity,
            size: size,
            enabled: value > min,
            onPressed: onDecrement,
          ),
          SizedBox(
            width: compact ? 24 : 30,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: l10n.storeIncreaseQuantity,
            size: size,
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: enabled ? onPressed : null,
        radius: size / 2,
        containedInkWell: true,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? AppColors.navy : AppColors.gray300,
          ),
        ),
      ),
    );
  }
}
