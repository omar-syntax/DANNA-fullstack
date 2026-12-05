// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/models/booking.dart';
import '../../../core/models/hospital.dart';
import '../../../core/models/newborn.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/availability_badge.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../hospitals/presentation/hospitals_providers.dart';
import '../../newborns/presentation/newborns_providers.dart';
import 'bookings_providers.dart';

/// Creates a new incubator booking request.
class BookingFormPage extends ConsumerStatefulWidget {
  const BookingFormPage({super.key});

  @override
  ConsumerState<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends ConsumerState<BookingFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;
  late final TextEditingController _startDateController;
  late final TextEditingController _endDateController;
  late final TextEditingController _guardianNameController;
  late final TextEditingController _guardianPhoneController;
  late final TextEditingController _relationshipController;
  late final TextEditingController _medicalController;
  late final TextEditingController _careController;
  late final TextEditingController _locationController;

  int? _newbornId;
  int? _unitId;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _quantityController = TextEditingController(text: '1');
    _startDateController = TextEditingController();
    _endDateController = TextEditingController();
    _guardianNameController = TextEditingController(text: user?.name ?? '');
    _guardianPhoneController = TextEditingController(text: user?.phone ?? '');
    _relationshipController = TextEditingController();
    _medicalController = TextEditingController();
    _careController = TextEditingController();
    _locationController = TextEditingController();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _relationshipController.dispose();
    _medicalController.dispose();
    _careController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit({
    required int hospitalId,
    required int newbornId,
    required IncubatorUnit? unit,
    required AppLocalizations l10n,
  }) async {
    if (_formKey.currentState?.validate() != true) return;
    if (unit == null) {
      _showMessage(l10n.bookingNoCapacity);
      return;
    }

    setState(() => _submitting = true);
    try {
      final request = BookingCreateRequest(
        incubatorUnitId: unit.id,
        hospitalId: hospitalId,
        newbornId: newbornId,
        requestedStartDate: _startDate,
        requestedEndDate: _endDate,
        requestedQuantity: int.tryParse(_quantityController.text.trim()) ?? 1,
        guardianName: _guardianNameController.text.trim(),
        guardianPhone: _guardianPhoneController.text.trim(),
        guardianRelationship: _relationshipController.text.trim(),
        medicalInformation: _medicalController.text.trim(),
        requiredCareDetails: _careController.text.trim(),
        currentLocation: _locationController.text.trim(),
      );
      final body = request.toJson()
        ..removeWhere(
          (key, value) => value == null || (value is String && value.isEmpty),
        );
      await ref.read(bookingsRepositoryProvider).create(body);
      if (!mounted) return;
      ref.invalidate(bookingsProvider);
      _showMessage(l10n.bookingCreated);
      context.go('/bookings');
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      if (failure.kind == FailureKind.conflict || failure.statusCode == 409) {
        _showMessage(l10n.bookingCapacityError);
      } else {
        _showMessage(bookingErrorMessage(failure, l10n));
      }
    } on Object catch (error) {
      _showMessage(bookingErrorMessage(error, l10n));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final params = GoRouterState.of(context).uri.queryParameters;
    final hospitalId = int.tryParse(params['hospitalId'] ?? '') ?? 0;
    final queryUnitId = int.tryParse(params['unitId'] ?? '');
    final newbornsAsync = ref.watch(newbornsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _BookingHeader(
              title: l10n.bookingNew,
              subtitle: l10n.hospitalBookingRequest,
            ),
            Expanded(
              child: hospitalId <= 0
                  ? _MissingHospital(l10n: l10n)
                  : ref
                        .watch(hospitalDetailProvider(hospitalId))
                        .when(
                          loading: () => LoadingView(message: l10n.loading),
                          error: (error, _) => ErrorView(
                            message: bookingErrorMessage(error, l10n),
                            retryLabel: l10n.retry,
                            onRetry: () => ref.invalidate(
                              hospitalDetailProvider(hospitalId),
                            ),
                          ),
                          data: (hospital) => newbornsAsync.when(
                            loading: () => LoadingView(message: l10n.loading),
                            error: (error, _) => ErrorView(
                              message: bookingErrorMessage(error, l10n),
                              retryLabel: l10n.retry,
                              onRetry: () => ref.invalidate(newbornsProvider),
                            ),
                            data: (newborns) {
                              if (newborns.isEmpty) {
                                return _NoNewborns(l10n: l10n);
                              }
                              return _form(
                                hospital: hospital,
                                newborns: newborns,
                                queryUnitId: queryUnitId,
                                l10n: l10n,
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

  Widget _form({
    required HospitalSummary hospital,
    required List<Newborn> newborns,
    required int? queryUnitId,
    required AppLocalizations l10n,
  }) {
    final units = hospital.incubatorUnits;
    final wantedUnitId = _unitId ?? queryUnitId;

    IncubatorUnit? selectedUnit;
    for (final unit in units) {
      if (unit.id == wantedUnitId) {
        selectedUnit = unit;
        break;
      }
    }
    if (selectedUnit == null && units.length == 1) selectedUnit = units.single;
    if (selectedUnit == null) {
      for (final unit in units) {
        if (unit.availableCapacity > 0) {
          selectedUnit = unit;
          break;
        }
      }
    }
    selectedUnit ??= units.isEmpty ? null : units.first;

    final capacity = selectedUnit?.availableCapacity ?? 0;
    final selectedNewbornId =
        _newbornId ?? (newborns.length == 1 ? newborns.single.id : null);
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(now.year + 2, now.month, now.day);

    return Column(
      children: <Widget>[
        Expanded(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: <Widget>[
                _HospitalSummaryCard(hospital: hospital),
                const SizedBox(height: AppSpacing.md),
                _ReportedNote(hospital: hospital, l10n: l10n),
                const SizedBox(height: AppSpacing.xl),
                _FormSection(
                  icon: Icons.event_note_rounded,
                  title: l10n.bookingSectionRequest,
                  children: <Widget>[
                    AppDropdown<int>(
                      label: l10n.bookingNewborn,
                      prefixIcon: const Icon(Icons.child_care_outlined),
                      value: selectedNewbornId,
                      items: <DropdownMenuItem<int>>[
                        for (final newborn in newborns)
                          DropdownMenuItem<int>(
                            value: newborn.id,
                            child: Text(
                              newborn.fullName.isNotEmpty
                                  ? newborn.fullName
                                  : l10n.bookingNewborn,
                            ),
                          ),
                      ],
                      onChanged: (value) => setState(() => _newbornId = value),
                      validator: (value) =>
                          value == null ? l10n.errorValidation : null,
                    ),
                    if (units.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      AppDropdown<int>(
                        label: l10n.bookingSelectUnit,
                        prefixIcon: const Icon(Icons.meeting_room_outlined),
                        value: selectedUnit?.id,
                        items: <DropdownMenuItem<int>>[
                          for (final unit in units)
                            DropdownMenuItem<int>(
                              value: unit.id,
                              child: Text(
                                unit.name.isNotEmpty
                                    ? unit.name
                                    : l10n.bookingUnit,
                              ),
                            ),
                        ],
                        onChanged: (value) => setState(() => _unitId = value),
                      ),
                    ],
                    if (selectedUnit != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      _SelectedUnitNote(unit: selectedUnit, l10n: l10n),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.bookingQuantity,
                      controller: _quantityController,
                      prefixIcon: Icons.numbers_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (value) {
                        final quantity = int.tryParse(value?.trim() ?? '');
                        if (quantity == null || quantity < 1) {
                          return l10n.errorValidation;
                        }
                        if (capacity <= 0) return l10n.bookingNoCapacity;
                        if (quantity > capacity) {
                          return l10n.bookingCapacityError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppDateField(
                      label: l10n.bookingStartDate,
                      controller: _startDateController,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      onPicked: (date) => setState(() => _startDate = date),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppDateField(
                      label: l10n.bookingEndDate,
                      controller: _endDateController,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      onPicked: (date) => setState(() => _endDate = date),
                      validator: (_) {
                        final start = _startDate;
                        final end = _endDate;
                        if (start != null &&
                            end != null &&
                            end.isBefore(start)) {
                          return l10n.errorValidation;
                        }
                        return null;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _FormSection(
                  icon: Icons.family_restroom_rounded,
                  title: l10n.bookingSectionGuardian,
                  children: <Widget>[
                    AppTextField(
                      label: l10n.bookingGuardianName,
                      controller: _guardianNameController,
                      prefixIcon: Icons.person_outline,
                      capitalization: TextCapitalization.words,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? l10n.errorValidation
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.bookingGuardianPhone,
                      controller: _guardianPhoneController,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? l10n.errorValidation
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.bookingRelationship,
                      controller: _relationshipController,
                      prefixIcon: Icons.favorite_border_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _FormSection(
                  icon: Icons.medical_information_outlined,
                  title: l10n.bookingMedicalInfo,
                  children: <Widget>[
                    AppTextField(
                      label: l10n.bookingMedicalInfo,
                      controller: _medicalController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.bookingCareDetails,
                      controller: _careController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.bookingCurrentLocation,
                      controller: _locationController,
                      prefixIcon: Icons.place_outlined,
                      maxLines: 2,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _SubmitBar(
          hint: l10n.bookingValidUntil,
          submitting: _submitting,
          onSubmit: () => _submit(
            hospitalId: hospital.id,
            newbornId: selectedNewbornId ?? 0,
            unit: selectedUnit,
            l10n: l10n,
          ),
        ),
      ],
    );
  }
}

class _BookingHeader extends StatelessWidget {
  const _BookingHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          GlassIconButton(
            icon: Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            tooltip: AppLocalizations.of(context).back,
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HospitalSummaryCard extends StatelessWidget {
  const _HospitalSummaryCard({required this.hospital});

  final HospitalSummary hospital;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final location = hospital.locationLabel;
    final address = hospital.address.trim();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(radius: AppSpacing.radiusXl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _HospitalThumb(url: hospital.displayImageUrl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  hospital.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                if (address.isNotEmpty || location.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          address.isNotEmpty && location.isNotEmpty
                              ? '$address · $location'
                              : address.isNotEmpty
                              ? address
                              : location,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.onSurfaceMuted,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AvailabilityBadge(hospital: hospital, compact: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HospitalThumb extends StatelessWidget {
  const _HospitalThumb({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: const BoxDecoration(gradient: AppColors.deepGradient),
      child: const Icon(
        Icons.local_hospital_rounded,
        size: 26,
        color: Colors.white,
      ),
    );
    final imageUrl = url;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: SizedBox(
        width: 58,
        height: 58,
        child: imageUrl == null || imageUrl.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                memCacheWidth: 160,
                placeholder: (context, url) => fallback,
                errorWidget: (context, url, error) => fallback,
              ),
      ),
    );
  }
}

class _ReportedNote extends StatelessWidget {
  const _ReportedNote({required this.hospital, required this.l10n});

  final HospitalSummary hospital;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updated = hospital.latestAvailabilityUpdatedAt;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.hospitalAvailabilityNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.warning,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (updated != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    l10n.hospitalUpdated(
                      DateFormat.yMMMd(l10n.localeName)
                          .add_Hm()
                          .format(updated.toLocal()),
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.warning.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedUnitNote extends StatelessWidget {
  const _SelectedUnitNote({required this.unit, required this.l10n});

  final IncubatorUnit unit;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = unit.price > 0
        ? NumberFormat.currency(
            locale: l10n.localeName,
            name: 'EGP',
          ).format(unit.price)
        : l10n.hospitalPriceUnavailable;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.crib_rounded,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  unit.availableCapacity > 0
                      ? '${l10n.hospitalAvailableBeds(unit.availableCapacity)} '
                            '${l10n.availabilityReportedSuffix}'
                      : l10n.bookingNoCapacity,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: unit.availableCapacity > 0
                        ? AppColors.success
                        : AppColors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.hospitalPrice}: $price',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(radius: AppSpacing.radiusXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppColors.tealGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.hint,
    required this.submitting,
    required this.onSubmit,
  });

  final String hint;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hint,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            PrimaryButton(
              label: AppLocalizations.of(context).bookingSubmit,
              width: double.infinity,
              icon: Icons.send_rounded,
              loading: submitting,
              onPressed: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingHospital extends StatelessWidget {
  const _MissingHospital({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      icon: Icons.local_hospital_outlined,
      title: l10n.bookingSelectHospital,
      message: l10n.homeSearchHint,
      action: PrimaryButton(
        label: l10n.search,
        icon: Icons.search_rounded,
        onPressed: () => context.go('/search'),
      ),
    );
  }
}

class _NoNewborns extends StatelessWidget {
  const _NoNewborns({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      icon: Icons.child_care_outlined,
      title: l10n.bookingNoNewborns,
      message: l10n.newbornNoNewbornsBody,
      action: PrimaryButton(
        label: l10n.bookingAddNewborn,
        icon: Icons.add_rounded,
        onPressed: () => context.go('/newborn/new'),
      ),
    );
  }
}
