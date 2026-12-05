// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/model_helpers.dart';
import '../../../core/models/newborn.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'newborns_providers.dart';

/// Creates a baby profile when the id is `0`, otherwise edits the existing one.
class NewbornFormPage extends ConsumerStatefulWidget {
  const NewbornFormPage({super.key, required this.newbornId});

  /// `0` means "create a new profile".
  final int newbornId;

  @override
  ConsumerState<NewbornFormPage> createState() => _NewbornFormPageState();
}

class _NewbornFormPageState extends ConsumerState<NewbornFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _dateController;
  late final TextEditingController _medicalNotesController;
  late final TextEditingController _careController;
  late final TextEditingController _locationController;

  DateTime? _dateOfBirth;
  String? _gender;
  bool _submitting = false;
  bool _prefilled = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _dateController = TextEditingController();
    _medicalNotesController = TextEditingController();
    _careController = TextEditingController();
    _locationController = TextEditingController();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _dateController.dispose();
    _medicalNotesController.dispose();
    _careController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = widget.newbornId == 0
        ? null
        : ref.watch(newbornDetailProvider(widget.newbornId));

    final loaded = detail?.value;
    if (loaded != null && !_prefilled) {
      _prefilled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _prefill(loaded);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.newbornId == 0 ? l10n.newbornAdd : l10n.newbornEdit),
      ),
      body: SafeArea(
        child: detail == null
            ? _form(l10n)
            : detail.when(
                loading: () => LoadingView(message: l10n.loading),
                error: (error, _) => ErrorView(
                  message: _localizedError(error, l10n),
                  retryLabel: l10n.retry,
                  onRetry: () =>
                      ref.invalidate(newbornDetailProvider(widget.newbornId)),
                ),
                data: (_) => _form(l10n),
              ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          if (_errorMessage != null) ...[
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          AppTextField(
            label: l10n.newbornFullName,
            controller: _fullNameController,
            capitalization: TextCapitalization.words,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(255),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppDateField(
            label: l10n.dateOfBirth,
            controller: _dateController,
            initialDate: _dateOfBirth,
            lastDate: DateTime.now(),
            onPicked: (date) => setState(() => _dateOfBirth = date),
            validator: (value) {
              if (_dateOfBirth == null ||
                  value == null ||
                  value.trim().isEmpty) {
                return l10n.errorValidation;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppDropdown<String>(
            label: l10n.newbornGender,
            value: _gender,
            items: <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(value: 'male', child: Text(l10n.male)),
              DropdownMenuItem<String>(
                value: 'female',
                child: Text(l10n.female),
              ),
              DropdownMenuItem<String>(value: '', child: Text(l10n.optional)),
            ],
            onChanged: (value) => setState(() => _gender = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: l10n.medicalNotes,
            controller: _medicalNotesController,
            maxLines: 4,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(10000),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: l10n.requiredCareDetails,
            controller: _careController,
            maxLines: 4,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(10000),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: l10n.currentLocation,
            controller: _locationController,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(255),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: l10n.save,
            loading: _submitting,
            width: double.infinity,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  void _prefill(Newborn newborn) {
    setState(() {
      _fullNameController.text = newborn.fullName;
      _dateOfBirth = newborn.dateOfBirth;
      _dateController.text = formatDateOnly(newborn.dateOfBirth) ?? '';
      final gender = newborn.gender.trim().toLowerCase();
      _gender = gender == 'male' || gender == 'female' ? gender : '';
      _medicalNotesController.text = newborn.medicalNotes;
      _careController.text = newborn.requiredCareDetails;
      _locationController.text = newborn.currentLocation;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    final date = _dateOfBirth;
    if (date == null) return;

    final body = <String, dynamic>{
      'full_name': _fullNameController.text.trim(),
      'date_of_birth': formatDateOnly(date),
      'gender': _gender ?? '',
      'medical_notes': _medicalNotesController.text.trim(),
      'required_care_details': _careController.text.trim(),
      'current_location': _locationController.text.trim(),
    };

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(newbornsRepositoryProvider);
      if (widget.newbornId == 0) {
        await repo.create(body);
      } else {
        await repo.update(widget.newbornId, body);
      }
      if (!mounted) return;
      ref.invalidate(newbornsProvider);
      if (widget.newbornId != 0) {
        ref.invalidate(newbornDetailProvider(widget.newbornId));
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.newbornId == 0 ? l10n.newbornCreated : l10n.newbornUpdated,
            ),
          ),
        );
      context.go('/newborns');
    } on ApiFailure catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = _localizedError(error, l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = l10n.errorGeneric;
      });
    }
  }
}

String _localizedError(Object? error, AppLocalizations l10n) {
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
