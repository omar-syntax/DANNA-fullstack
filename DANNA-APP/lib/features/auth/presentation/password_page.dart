// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'auth_controller.dart';
import 'locale_controller.dart';

String _messageForFailure(AppLocalizations l10n, ApiFailure failure) =>
    switch (failure.kind) {
      FailureKind.validation => l10n.errorValidation,
      FailureKind.unauthorized => l10n.errorUnauthorized,
      FailureKind.forbidden => l10n.errorForbidden,
      FailureKind.notFound => l10n.errorNotFound,
      FailureKind.conflict => l10n.errorConflict,
      FailureKind.rateLimited => l10n.errorTooManyRequests,
      FailureKind.server => l10n.errorServer,
      FailureKind.network => l10n.offlineMessage,
      FailureKind.timeout => l10n.errorTimeout,
      FailureKind.cancelled || FailureKind.unknown => l10n.errorGeneric,
    };

final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

void _goBack(BuildContext context, String fallbackLocation) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallbackLocation);
  }
}

String? _validateEmail(String? value, AppLocalizations l10n) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return l10n.email;
  if (!_emailPattern.hasMatch(text)) return l10n.errorValidation;
  return null;
}

String? _validatePassword(String? value, AppLocalizations l10n) {
  if (value == null || value.isEmpty) return l10n.password;
  if (value.length < 12) return l10n.passwordMin;
  return null;
}

String? _validateConfirm(
  String? value,
  TextEditingController passwordController,
  AppLocalizations l10n,
) {
  if (value == null || value.isEmpty) return l10n.confirmPassword;
  if (value != passwordController.text) return l10n.confirmPassword;
  return null;
}

Widget _fieldError(BuildContext context, String? message) {
  if (message == null || message.isEmpty) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.sm),
    child: Text(
      message,
      style: TextStyle(
        color: Theme.of(context).colorScheme.error,
        fontSize: 12,
      ),
    ),
  );
}

Widget _errorBanner(BuildContext context, String? message) {
  if (message == null || message.isEmpty) return const SizedBox.shrink();
  final theme = Theme.of(context);
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: AppSpacing.lg),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: theme.colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    ),
    child: Text(
      message,
      style: TextStyle(color: theme.colorScheme.onErrorContainer),
    ),
  );
}

class _PasswordScaffold extends ConsumerWidget {
  const _PasswordScaffold({
    required this.title,
    required this.child,
    required this.backLocation,
  });

  final String title;
  final Widget child;
  final String backLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        title: Text(title),
        leading: IconButton(
          icon: Icon(
            rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
          ),
          tooltip: l10n.back,
          onPressed: () => _goBack(context, backLocation),
        ),
        actions: <Widget>[
          IconActionButton(
            icon: Icons.language_rounded,
            tooltip: l10n.language,
            onPressed: () => ref.read(localeProvider.notifier).toggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _busy = false;
  ApiFailure? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .forgotPassword(_emailController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.resetSent)));
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _error = failure);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = const ApiFailure(kind: FailureKind.unknown));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return _PasswordScaffold(
      title: l10n.resetPassword,
      backLocation: '/auth',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _errorBanner(
              context,
              _error == null ? null : _messageForFailure(l10n, _error!),
            ),
            AppTextField(
              label: l10n.email,
              controller: _emailController,
              hint: l10n.emailHint,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) => _validateEmail(value, l10n),
              enabled: !_busy,
            ),
            _fieldError(context, _error?.fieldErrors['email']),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.send,
              loading: _busy,
              onPressed: _busy ? null : () => _submit(l10n),
            ),
            if (_busy) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.loading,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: l10n.back,
              onPressed: _busy ? null : () => _goBack(context, '/auth'),
            ),
          ],
        ),
      ),
    );
  }
}

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _token = '';
  String _email = '';
  bool _busy = false;
  ApiFailure? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final params = GoRouterState.of(context).uri.queryParameters;
    _token = params['token'] ?? '';
    _email = params['email'] ?? '';
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (_token.isEmpty || _email.isEmpty) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(
            token: _token,
            email: _email,
            password: _passwordController.text,
          );
      if (!mounted) return;
      context.go('/auth');
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _error = failure);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = const ApiFailure(kind: FailureKind.unknown));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final paramsValid = _token.isNotEmpty && _email.isNotEmpty;
    final banner = _error == null
        ? (paramsValid ? null : l10n.errorValidation)
        : _messageForFailure(l10n, _error!);

    return _PasswordScaffold(
      title: l10n.resetPassword,
      backLocation: '/auth',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _errorBanner(context, banner),
            AppTextField(
              label: l10n.password,
              controller: _passwordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              validator: (value) => _validatePassword(value, l10n),
              enabled: !_busy && paramsValid,
            ),
            _fieldError(context, _error?.fieldErrors['password']),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.passwordMin, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.confirmPassword,
              controller: _confirmController,
              prefixIcon: Icons.lock_reset_outlined,
              obscureText: true,
              validator: (value) =>
                  _validateConfirm(value, _passwordController, l10n),
              enabled: !_busy && paramsValid,
            ),
            _fieldError(context, _error?.fieldErrors['password_confirmation']),
            _fieldError(context, _error?.fieldErrors['token']),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.resetPassword,
              loading: _busy,
              onPressed: (_busy || !paramsValid) ? null : () => _submit(l10n),
            ),
            if (_busy) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.loading,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: l10n.back,
              onPressed: _busy ? null : () => _goBack(context, '/auth'),
            ),
          ],
        ),
      ),
    );
  }
}

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _busy = false;
  ApiFailure? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          );
      if (!mounted) return;
      _currentController.clear();
      _newController.clear();
      _confirmController.clear();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.passwordChanged)));
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _error = failure);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = const ApiFailure(kind: FailureKind.unknown));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return _PasswordScaffold(
      title: l10n.changePassword,
      backLocation: '/settings',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _errorBanner(
              context,
              _error == null ? null : _messageForFailure(l10n, _error!),
            ),
            AppTextField(
              label: l10n.currentPassword,
              controller: _currentController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              validator: (value) => _validatePassword(value, l10n),
              enabled: !_busy,
            ),
            _fieldError(context, _error?.fieldErrors['current_password']),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.newPassword,
              controller: _newController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              validator: (value) => _validatePassword(value, l10n),
              enabled: !_busy,
            ),
            _fieldError(context, _error?.fieldErrors['password']),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.passwordMin, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.confirmPassword,
              controller: _confirmController,
              prefixIcon: Icons.lock_reset_outlined,
              obscureText: true,
              validator: (value) =>
                  _validateConfirm(value, _newController, l10n),
              enabled: !_busy,
            ),
            _fieldError(context, _error?.fieldErrors['password_confirmation']),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.changePassword,
              loading: _busy,
              onPressed: _busy ? null : () => _submit(l10n),
            ),
            if (_busy) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.loading,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: l10n.back,
              onPressed: _busy ? null : () => _goBack(context, '/settings'),
            ),
          ],
        ),
      ),
    );
  }
}
