// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_doctors.dart';
import 'doctor_providers.dart';
import 'doctor_widgets.dart';

class DoctorDetailPage extends ConsumerWidget {
  const DoctorDetailPage({super.key, required this.doctorId});

  final int doctorId;

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
      );
    }
  }

  void _call(BuildContext context, DemoDoctor doctor) {
    final phone = doctor.phone.replaceAll(RegExp(r'\s+'), '');
    unawaited(_launch(context, Uri.parse('tel:$phone')));
  }

  void _email(BuildContext context, DemoDoctor doctor) {
    unawaited(_launch(context, Uri.parse('mailto:${doctor.email}')));
  }

  Future<void> _openContactSheet(
    BuildContext context,
    DemoDoctor doctor,
    AppLocalizations l10n,
  ) async {
    await showAppBottomSheet<void>(
      context,
      title: l10n.doctorContactSheetTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _ContactIcon(icon: Icons.call_outlined),
            title: Text(l10n.doctorCall),
            subtitle: Text(doctor.phone),
            trailing: const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: AppColors.gray400,
            ),
            onTap: () {
              Navigator.of(context).pop();
              _call(context, doctor);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _ContactIcon(icon: Icons.mail_outline_rounded),
            title: Text(l10n.doctorEmail),
            subtitle: Text(
              doctor.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: AppColors.gray400,
            ),
            onTap: () {
              Navigator.of(context).pop();
              _email(context, doctor);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final doctor = ref.watch(doctorDetailProvider(doctorId)).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.doctorDetails,
              fallbackLocation: '/doctors',
            ),
            Expanded(
              child: doctor == null
                  ? EmptyView(
                      icon: Icons.person_off_outlined,
                      title: l10n.doctorNotFound,
                      message: l10n.doctorNotFoundBody,
                      action: SecondaryButton(
                        label: l10n.doctorsTitle,
                        onPressed: () => context.go('/doctors'),
                      ),
                    )
                  : Center(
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
                            _DoctorHeader(
                              doctor: doctor,
                              isArabic: isArabic,
                              l10n: l10n,
                            ),
                            _InfoCard(
                              icon: Icons.info_outline_rounded,
                              title: l10n.doctorAbout,
                              child: Text(
                                doctor.bio.resolve(isArabic),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.gray700,
                                      height: 1.55,
                                    ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _InfoCard(
                              icon: Icons.school_outlined,
                              title: l10n.doctorQualifications,
                              child: Column(
                                children: <Widget>[
                                  for (
                                    var i = 0;
                                    i < doctor.qualifications.length;
                                    i++
                                  ) ...<Widget>[
                                    if (i > 0)
                                      const SizedBox(height: AppSpacing.sm),
                                    _QualificationRow(
                                      text: doctor.qualifications[i].resolve(
                                        isArabic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _InfoCard(
                              icon: Icons.local_hospital_outlined,
                              title: l10n.doctorWorkplace,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Icon(
                                    Icons.location_city_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          doctor.hospital.resolve(isArabic),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                color: AppColors.navy,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          l10n.doctorExperienceYears(
                                            doctor.experienceYears,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppColors.onSurfaceMuted,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _InfoCard(
                              icon: Icons.contact_phone_outlined,
                              title: l10n.doctorContact,
                              child: Column(
                                children: <Widget>[
                                  _ContactRow(
                                    icon: Icons.call_outlined,
                                    label: l10n.doctorCall,
                                    value: doctor.phone,
                                    onTap: () => _call(context, doctor),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  _ContactRow(
                                    icon: Icons.mail_outline_rounded,
                                    label: l10n.doctorEmail,
                                    value: doctor.email,
                                    onTap: () => _email(context, doctor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (doctor != null)
              _DoctorBottomBar(
                onContact: () => _openContactSheet(context, doctor, l10n),
                onFindHospital: () => context.go('/explore'),
                l10n: l10n,
              ),
          ],
        ),
      ),
    );
  }
}

class _DoctorHeader extends StatelessWidget {
  const _DoctorHeader({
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.deepGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x24102F50),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DoctorInitialAvatar(
                name: doctor.name.resolve(isArabic),
                size: 72,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            doctor.name.resolve(isArabic),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: AppColors.primaryMint,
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
                        color: Colors.white.withValues(alpha: 0.82),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor.hospital.resolve(isArabic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              DoctorAvailabilityPill(availability: doctor.availability),
              _HeaderChip(
                icon: Icons.workspace_premium_outlined,
                label: l10n.doctorExperienceYears(doctor.experienceYears),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _QualificationRow extends StatelessWidget {
  const _QualificationRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Icon(
          Icons.check_circle_outline_rounded,
          size: 17,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.gray700, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: <Widget>[
              _ContactIcon(icon: icon),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.onSurfaceMuted),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.open_in_new_rounded,
                size: 15,
                color: AppColors.gray400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactIcon extends StatelessWidget {
  const _ContactIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 18, color: AppColors.primary),
    );
  }
}

class _DoctorBottomBar extends StatelessWidget {
  const _DoctorBottomBar({
    required this.onContact,
    required this.onFindHospital,
    required this.l10n,
  });

  final VoidCallback onContact;
  final VoidCallback onFindHospital;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Side-by-side actions only fit comfortably on wide layouts; on
        // phones the labels are longer in Arabic and English alike.
        final narrow = constraints.maxWidth < 480;
        final contact = SecondaryButton(
          label: l10n.doctorContact,
          icon: narrow ? null : Icons.chat_bubble_outline_rounded,
          onPressed: onContact,
        );
        final find = PrimaryButton(
          label: l10n.doctorFindHospital,
          icon: narrow ? null : Icons.search_rounded,
          onPressed: onFindHospital,
        );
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
          child: SafeArea(
            top: false,
            minimum: EdgeInsets.fromLTRB(
              narrow ? AppSpacing.md : AppSpacing.lg,
              AppSpacing.md,
              narrow ? AppSpacing.md : AppSpacing.lg,
              AppSpacing.md,
            ),
            child: narrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      contact,
                      const SizedBox(height: AppSpacing.sm),
                      find,
                    ],
                  )
                : Row(
                    children: <Widget>[
                      Expanded(child: contact),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: find),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
