// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/patient_profile.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/danna_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import 'profile_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final connectivity = ref.watch(isOnlineProvider);
    final patientProfile = auth.authenticated
        ? ref.watch(patientProfileProvider)
        : null;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          MediaQuery.paddingOf(context).top + AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.floatingNavSpace(context),
        ),
        children: <Widget>[
          if (connectivity.value == false) ...<Widget>[
            OfflineBanner(message: l10n.offlineMessage),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (!auth.authenticated)
            _GuestHeader(
              title: l10n.profileGuestTitle,
              body: l10n.profileGuestBody,
              actionLabel: l10n.signIn,
              onSignIn: () =>
                  context.go('/auth?from=${Uri.encodeComponent('/profile')}'),
            )
          else
            _ProfileHeader(
              name: user?.name.trim() ?? '',
              fallback: l10n.appName,
            ),
          if (auth.authenticated) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(label: l10n.profileQuickActions),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - AppSpacing.md) / 2;
                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: <Widget>[
                    _QuickAction(
                      width: itemWidth,
                      icon: Icons.event_note_rounded,
                      label: l10n.navBookings,
                      onTap: () => context.push('/bookings'),
                    ),
                    _QuickAction(
                      width: itemWidth,
                      icon: Icons.chat_bubble_outline_rounded,
                      label: l10n.navMessages,
                      onTap: () => context.push('/messages'),
                    ),
                    _QuickAction(
                      width: itemWidth,
                      icon: Icons.child_care_rounded,
                      label: l10n.profileBabies,
                      onTap: () => context.push('/newborns'),
                    ),
                    _QuickAction(
                      width: itemWidth,
                      icon: Icons.notifications_none_rounded,
                      label: l10n.profileNotifications,
                      onTap: () => context.push('/notifications'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(label: l10n.profileAccount),
            const SizedBox(height: AppSpacing.sm),
            _InfoCard(
              rows: <_InfoRow>[
                _InfoRow(
                  Icons.person_outline_rounded,
                  l10n.fullName,
                  user?.name,
                ),
                _InfoRow(
                  Icons.alternate_email_rounded,
                  l10n.email,
                  user?.email,
                ),
                _InfoRow(Icons.phone_outlined, l10n.phone, user?.phone),
              ],
              empty: l10n.noData,
            ),
            const SizedBox(height: AppSpacing.lg),
            patientProfile == null
                ? const SizedBox.shrink()
                : patientProfile.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    ),
                    error: (Object error, StackTrace _) => ErrorView(
                      message: _localizedError(error, l10n),
                      onRetry: () => ref.invalidate(patientProfileProvider),
                      retryLabel: l10n.retry,
                    ),
                    data: (profile) => _PatientCard(profile: profile),
                  ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(label: l10n.profilePreferences),
            const SizedBox(height: AppSpacing.sm),
            _LinkCard(
              children: <Widget>[
                _LinkTile(
                  icon: Icons.badge_outlined,
                  label: l10n.profileEditDetails,
                  onTap: () => context.push('/patient-profile'),
                ),
                _LinkTile(
                  icon: Icons.settings_outlined,
                  label: l10n.settings,
                  onTap: () => context.push('/settings'),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _SectionLabel(label: l10n.profileLegal),
          const SizedBox(height: AppSpacing.sm),
          _LinkCard(
            children: <Widget>[
              _LinkTile(
                icon: Icons.info_outline_rounded,
                label: l10n.profileAbout,
                onTap: () => _showAbout(context, l10n),
              ),
              _LinkTile(
                icon: Icons.privacy_tip_outlined,
                label: l10n.privacyPolicy,
                onTap: () => context.push('/legal/privacy'),
              ),
              _LinkTile(
                icon: Icons.description_outlined,
                label: l10n.termsOfService,
                onTap: () => context.push('/legal/terms'),
              ),
            ],
          ),
          if (auth.authenticated) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            _LinkCard(
              children: <Widget>[
                _LinkTile(
                  icon: Icons.logout_rounded,
                  label: l10n.profileSignOut,
                  destructive: true,
                  onTap: () => _confirmSignOut(context, ref, l10n),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Text(
              l10n.profileVersion('1.0.0'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.gray400),
            ),
          ),
        ],
      ),
    );
  }
}

void _showAbout(BuildContext context, AppLocalizations l10n) {
  showAboutDialog(
    context: context,
    applicationName: l10n.appName,
    applicationVersion: '1.0.0',
    applicationIcon: const DannaMark(size: 48),
    children: <Widget>[
      const SizedBox(height: AppSpacing.md),
      Text(l10n.profileAboutBody),
    ],
  );
}

Future<void> _confirmSignOut(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.logoutConfirm),
      content: Text(l10n.logoutConfirmBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await ref.read(authProvider.notifier).signOut();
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

class _GuestHeader extends StatelessWidget {
  const _GuestHeader({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onSignIn,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          _ProfileAvatar(
            initials: Localizations.localeOf(context).languageCode == 'ar'
                ? 'د'
                : 'D',
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
            ),
            icon: const Icon(Icons.login_rounded, size: 18),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.name, required this.fallback});

  final String name;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = name.isEmpty ? fallback : name;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          _ProfileAvatar(initials: displayName.substring(0, 1)),
          const SizedBox(height: AppSpacing.md),
          Text(
            displayName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryMint.withValues(alpha: 0.25),
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.tealGradient,
        ),
        child: Text(
          initials,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w800),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.width,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 19, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String? value;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows, required this.empty});

  final List<_InfoRow> rows;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: AppSpacing.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(rows[i].icon, size: 19, color: AppColors.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(rows[i].label, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 2),
                      Text(
                        (rows[i].value == null || rows[i].value!.trim().isEmpty)
                            ? empty
                            : rows[i].value!.trim(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.profile});

  final PatientProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoCard(
      empty: l10n.noData,
      rows: <_InfoRow>[
        _InfoRow(Icons.home_outlined, l10n.address, profile.address),
        _InfoRow(Icons.location_city_outlined, l10n.city, profile.city),
        _InfoRow(Icons.map_outlined, l10n.governorate, profile.governorate),
        _InfoRow(
          Icons.contact_emergency_outlined,
          l10n.profileEmergencyName,
          profile.emergencyContactName,
        ),
        _InfoRow(
          Icons.call_outlined,
          l10n.profileEmergencyPhone,
          profile.emergencyContactPhone,
        ),
      ],
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppDecorations.card(),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            children[i],
            if (i != children.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = destructive ? AppColors.danger : AppColors.navy;
    final iconColor = destructive ? AppColors.danger : AppColors.primary;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return ListTile(
      minTileHeight: 52,
      leading: Icon(icon, color: iconColor, size: 21),
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: destructive
          ? null
          : Icon(
              rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.gray400,
            ),
      onTap: onTap,
    );
  }
}
