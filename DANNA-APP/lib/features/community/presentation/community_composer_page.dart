// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_community.dart';
import 'community_providers.dart';
import 'community_widgets.dart';

class CommunityComposerPage extends ConsumerStatefulWidget {
  const CommunityComposerPage({super.key, this.initialTopic});

  final CommunityTopic? initialTopic;

  @override
  ConsumerState<CommunityComposerPage> createState() =>
      _CommunityComposerPageState();
}

class _CommunityComposerPageState extends ConsumerState<CommunityComposerPage> {
  final TextEditingController _controller = TextEditingController();
  late CommunityTopic _topic =
      widget.initialTopic ?? CommunityTopic.newbornCare;
  bool _showError = false;
  bool _publishing = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _publishing) {
      if (text.isEmpty) setState(() => _showError = true);
      return;
    }

    setState(() => _publishing = true);
    try {
      await ref
          .read(communityProvider.notifier)
          .addPost(
            topic: _topic,
            body: CommunityText(en: text, ar: text),
          );

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).communityPostPublished),
          ),
        );

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/community');
      }
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              localizedApiError(error, AppLocalizations.of(context)),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.communityComposerTitle,
              subtitle: l10n.communityTitle,
              fallbackLocation: '/community',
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
                      _TopicPicker(
                        selected: _topic,
                        onSelected: (topic) => setState(() => _topic = topic),
                        l10n: l10n,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PremiumSurface(
                        radius: AppSpacing.radiusLg,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: TextField(
                          controller: _controller,
                          autofocus: true,
                          minLines: 6,
                          maxLines: 14,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) {
                            if (_showError) setState(() => _showError = false);
                          },
                          decoration: InputDecoration(
                            hintText: l10n.communityComposerHint,
                            border: InputBorder.none,
                            isDense: true,
                            hintStyle: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.onSurfaceMuted),
                          ),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.gray700,
                                height: 1.55,
                              ),
                        ),
                      ),
                      if (_showError) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.communityComposerEmptyError,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Container(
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
                minimum: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: PrimaryButton(
                      label: l10n.communityPublish,
                      icon: Icons.send_rounded,
                      loading: _publishing,
                      onPressed: _publishing ? null : _publish,
                    ),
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

class _TopicPicker extends StatelessWidget {
  const _TopicPicker({
    required this.selected,
    required this.onSelected,
    required this.l10n,
  });

  final CommunityTopic selected;
  final ValueChanged<CommunityTopic> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.communityComposerTopic,
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final topic in CommunityTopic.values)
              ChoiceChip(
                label: Text(communityTopicLabel(l10n, topic)),
                selected: selected == topic,
                showCheckmark: false,
                selectedColor: AppColors.primarySoft,
                side: BorderSide(
                  color: selected == topic
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : AppColors.border,
                ),
                labelStyle: theme.textTheme.labelMedium?.copyWith(
                  color: selected == topic
                      ? AppColors.primaryDeep
                      : AppColors.onSurfaceMuted,
                  fontWeight: selected == topic
                      ? FontWeight.w700
                      : FontWeight.w600,
                ),
                onSelected: (_) => onSelected(topic),
              ),
          ],
        ),
      ],
    );
  }
}
