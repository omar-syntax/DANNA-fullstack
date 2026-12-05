// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_spacing.dart';

/// Rounded white discovery field with a clear filter affordance.
class HospitalSearchBar extends StatelessWidget {
  const HospitalSearchBar({
    super.key,
    this.controller,
    this.hint,
    this.onChanged,
    this.onTap,
    this.onFilterTap,
    this.onClear,
    this.autofocus = false,
    this.filterTooltip,
    this.prominentFilter = false,
  });

  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final VoidCallback? onClear;
  final bool autofocus;
  final String? filterTooltip;
  final bool prominentFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canClear =
        controller != null && controller!.text.isNotEmpty && onClear != null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.border),
        boxShadow: AppDecorations.softShadow,
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: AppSpacing.lg),
          const Icon(Icons.search_rounded, color: AppColors.navy, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onTap: onTap,
              autofocus: autofocus,
              readOnly: onTap != null && controller == null,
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceMuted,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
          if (canClear)
            IconButton(
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, size: 20),
              color: AppColors.onSurfaceMuted,
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            ),
          if (onFilterTap != null) ...<Widget>[
            Container(width: 1, height: 24, color: AppColors.border),
            if (prominentFilter)
              Padding(
                padding: const EdgeInsets.all(6),
                child: Tooltip(
                  message: filterTooltip ?? '',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onFilterTap,
                      borderRadius: BorderRadius.circular(16),
                      child: Ink(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: AppColors.tealGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 21,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              IconButton(
                tooltip: filterTooltip,
                onPressed: onFilterTap,
                icon: const Icon(Icons.tune_rounded, size: 21),
                color: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
          ] else
            const SizedBox(width: AppSpacing.md),
        ],
      ),
    );
  }
}
