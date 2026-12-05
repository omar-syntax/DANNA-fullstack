import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/hospital.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../nearby/presentation/location_providers.dart';
import 'saved_hospitals_providers.dart';
import 'widgets/hospital_card.dart';

/// Persistent shortlist of hospitals the family wants to revisit.
class SavedPage extends ConsumerStatefulWidget {
  const SavedPage({super.key});

  @override
  ConsumerState<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends ConsumerState<SavedPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(savedHospitalsProvider.notifier).refresh());
      }
    });
  }

  double? _distanceFor(HospitalSummary hospital) {
    final location = ref.read(currentLocationProvider).location;
    if (location == null || !hospital.hasCoordinates) return null;
    return Geo.distanceKm(
      location.latitude,
      location.longitude,
      hospital.latitude!,
      hospital.longitude!,
    );
  }

  Future<void> _refresh() =>
      ref.read(savedHospitalsProvider.notifier).refresh();

  Future<void> _remove(HospitalSummary hospital) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(savedHospitalsProvider.notifier).remove(hospital.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.hospitalRemoved),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => unawaited(
              ref.read(savedHospitalsProvider.notifier).toggle(hospital),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(currentLocationProvider);
    final hospitals = ref.watch(savedHospitalsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.savedTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.savedSubtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.savedCount(hospitals.length),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: hospitals.isEmpty
                  ? EmptyView(
                      icon: Icons.favorite_border_rounded,
                      title: l10n.savedEmptyTitle,
                      message: l10n.savedEmptyBody,
                      action: FilledButton.icon(
                        onPressed: () => context.go('/search'),
                        icon: const Icon(
                          Icons.travel_explore_rounded,
                          size: 18,
                        ),
                        label: Text(l10n.savedExplore),
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _refresh,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          AppSpacing.floatingNavSpace(context),
                        ),
                        itemCount: hospitals.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final hospital = hospitals[index];
                          return HospitalCard(
                            hospital: hospital,
                            distanceKm: _distanceFor(hospital),
                            onTap: () =>
                                context.push('/hospital/${hospital.id}'),
                            trailing: IconButton(
                              tooltip: l10n.savedRemove,
                              onPressed: () => unawaited(_remove(hospital)),
                              icon: const Icon(
                                Icons.favorite_rounded,
                                size: 20,
                                color: AppColors.danger,
                              ),
                            ),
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
