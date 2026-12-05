// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import 'profile_providers.dart';

class PatientProfilePage extends ConsumerStatefulWidget {
  const PatientProfilePage({super.key});

  @override
  ConsumerState<PatientProfilePage> createState() => _PatientProfilePageState();
}

class _PatientProfilePageState extends ConsumerState<PatientProfilePage> {
  static const int _maxAddressLength = 1000;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _governorateController;
  late final TextEditingController _emergencyNameController;
  late final TextEditingController _emergencyPhoneController;

  Object? _seeded;
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _governorateController = TextEditingController();
    _emergencyNameController = TextEditingController();
    _emergencyPhoneController = TextEditingController();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _governorateController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final patientProfile = ref.watch(patientProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profilePatient)),
      body: SafeArea(
        child: patientProfile.when(
          loading: () => const LoadingView(),
          error: (Object error, StackTrace _) => ErrorView(
            message: _localizedError(error, l10n),
            onRetry: () => ref.invalidate(patientProfileProvider),
            retryLabel: l10n.retry,
          ),
          data: (profile) {
            if (!identical(_seeded, profile)) {
              _seeded = profile;
              _addressController.text = profile.address;
              _cityController.text = profile.city;
              _governorateController.text = profile.governorate;
              _emergencyNameController.text = profile.emergencyContactName;
              _emergencyPhoneController.text = profile.emergencyContactPhone;
            }
            return _buildForm(l10n);
          },
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(
              label: l10n.address,
              controller: _addressController,
              prefixIcon: Icons.home_outlined,
              maxLines: 3,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(_maxAddressLength),
              ],
              validator: (value) => (value?.length ?? 0) > _maxAddressLength
                  ? l10n.errorValidation
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: l10n.city,
              controller: _cityController,
              prefixIcon: Icons.location_city_outlined,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: l10n.governorate,
              controller: _governorateController,
              prefixIcon: Icons.map_outlined,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: l10n.profileEmergencyName,
              controller: _emergencyNameController,
              prefixIcon: Icons.person_outline_rounded,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: l10n.profileEmergencyPhone,
              controller: _emergencyPhoneController,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            if (_errorMessage != null) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              _FormError(
                message: _errorMessage!,
                color: theme.colorScheme.error,
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.save,
              icon: Icons.save_outlined,
              loading: _saving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    final Map<String, dynamic> body = <String, dynamic>{
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'governorate': _governorateController.text.trim(),
      'emergency_contact_name': _emergencyNameController.text.trim(),
      'emergency_contact_phone': _emergencyPhoneController.text.trim(),
    };

    try {
      await ref.read(profileRepositoryProvider).updatePatientProfile(body);
      if (!mounted) return;
      ref.invalidate(patientProfileProvider);
      await ref.read(authProvider.notifier).refreshUser();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _errorMessage = _localizedError(failure, l10n));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.message, required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline_rounded, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

String _localizedError(Object error, AppLocalizations l10n) {
  if (error is! ApiFailure) return l10n.errorGeneric;
  if (error.fieldErrors.isNotEmpty) return l10n.errorValidation;

  return switch (error.kind) {
    FailureKind.network => l10n.offlineMessage,
    FailureKind.timeout => l10n.errorTimeout,
    FailureKind.unauthorized => l10n.errorUnauthorized,
    FailureKind.forbidden => l10n.errorForbidden,
    FailureKind.notFound => l10n.errorNotFound,
    FailureKind.conflict => l10n.errorConflict,
    FailureKind.validation => l10n.errorValidation,
    FailureKind.rateLimited => l10n.errorTooManyRequests,
    FailureKind.server => l10n.errorServer,
    FailureKind.cancelled => l10n.errorGeneric,
    FailureKind.unknown => l10n.errorGeneric,
  };
}
