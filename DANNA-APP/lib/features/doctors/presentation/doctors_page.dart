// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_doctors.dart';
import 'doctor_providers.dart';
import 'doctor_widgets.dart';

class DoctorsPage extends ConsumerStatefulWidget {
  const DoctorsPage({super.key});

  @override
  ConsumerState<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends ConsumerState<DoctorsPage> {
  final TextEditingController _search = TextEditingController();
  DoctorSpecialty? _specialty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _specialty = null);
  }

  bool _matches(DemoDoctor doctor, String query, AppLocalizations l10n) {
    if (query.isEmpty) return true;
    final needle = query.toLowerCase();
    return <String>[
      doctor.name.en,
      doctor.name.ar,
      doctor.hospital.en,
      doctor.hospital.ar,
      doctorSpecialtyLabel(l10n, doctor.specialty),
    ].any((value) => value.toLowerCase().contains(needle));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final doctorsAsync = ref.watch(doctorsProvider);
    final doctors = doctorsAsync.value ?? const <DemoDoctor>[];
    final query = _search.text.trim();
    final filtered = doctors
        .where((doctor) {
          final matchesSpecialty =
              _specialty == null || doctor.specialty == _specialty;
          return matchesSpecialty && _matches(doctor, query, l10n);
        })
        .toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.doctorsTitle,
              trailing: _CountPill(label: l10n.doctorsCount(filtered.length)),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    children: <Widget>[
                      _SearchField(
                        controller: _search,
                        hint: l10n.doctorSearchHint,
                        onChanged: (_) => setState(() {}),
                        onClear: _search.text.isEmpty
                            ? null
                            : () {
                                _search.clear();
                                setState(() {});
                              },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _SpecialtyChips(
                        selected: _specialty,
                        onSelected: (value) =>
                            setState(() => _specialty = value),
                        l10n: l10n,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (doctorsAsync.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.xxl),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (doctorsAsync.hasError)
                        ErrorView(
                          message: l10n.errorGeneric,
                          retryLabel: l10n.retry,
                          onRetry: () => ref.invalidate(doctorsProvider),
                        )
                      else if (filtered.isEmpty)
                        EmptyView(
                          icon: Icons.person_search_outlined,
                          title: l10n.doctorNoResults,
                          message: l10n.doctorNoResultsBody,
                          action: SecondaryButton(
                            label: l10n.doctorClearFilters,
                            icon: Icons.filter_alt_off_rounded,
                            onPressed: _clearFilters,
                          ),
                        )
                      else
                        for (final doctor in filtered) ...<Widget>[
                          _DoctorCard(
                            doctor: doctor,
                            isArabic: isArabic,
                            l10n: l10n,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                    ],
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

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.primaryDeep,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: onClear == null
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

class _SpecialtyChips extends StatelessWidget {
  const _SpecialtyChips({
    required this.selected,
    required this.onSelected,
    required this.l10n,
  });

  final DoctorSpecialty? selected;
  final ValueChanged<DoctorSpecialty?> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final options = <(DoctorSpecialty?, String)>[
      (null, l10n.doctorSpecialtyAll),
      (DoctorSpecialty.neonatology, l10n.doctorSpecialtyNeonatology),
      (DoctorSpecialty.pediatrics, l10n.doctorSpecialtyPediatrics),
      (DoctorSpecialty.preterm, l10n.doctorSpecialtyPreterm),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final option in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                label: Text(option.$2),
                selected: selected == option.$1,
                showCheckmark: false,
                selectedColor: AppColors.primarySoft,
                side: BorderSide(
                  color: selected == option.$1
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : AppColors.border,
                ),
                labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected == option.$1
                      ? AppColors.primaryDeep
                      : AppColors.onSurfaceMuted,
                  fontWeight: selected == option.$1
                      ? FontWeight.w700
                      : FontWeight.w600,
                ),
                onSelected: (_) => onSelected(option.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.isArabic,
    required this.l10n,
  });

  final DemoDoctor doctor;
  final bool isArabic;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = doctor.name.resolve(isArabic);
    final hospital = doctor.hospital.resolve(isArabic);
    return PremiumPressable(
      borderRadius: AppSpacing.radiusLg,
      onTap: () => context.push('/doctors/${doctor.id}'),
      child: PremiumSurface(
        radius: AppSpacing.radiusLg,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DoctorInitialAvatar(name: name),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.verified_rounded,
                        size: 17,
                        color: AppColors.primary,
                        semanticLabel: l10n.doctorVerified,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    doctorSpecialtyLabel(l10n, doctor.specialty),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$hospital · '
                    '${l10n.doctorExperienceYears(doctor.experienceYears)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DoctorAvailabilityPill(
                      availability: doctor.availability,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
              child: Icon(
                doctorChevron(context),
                size: 20,
                color: AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
