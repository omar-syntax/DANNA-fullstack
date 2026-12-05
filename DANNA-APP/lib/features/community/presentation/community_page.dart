// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_community.dart';
import 'community_post_view.dart';
import 'community_providers.dart';
import 'community_widgets.dart';

class CommunityPage extends ConsumerStatefulWidget {
  const CommunityPage({super.key});

  @override
  ConsumerState<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends ConsumerState<CommunityPage> {
  CommunityTopic? _topic;

  void _openComposer([CommunityTopic? topic]) {
    final selected = topic ?? _topic;
    final query = selected == null ? '' : '?topic=${selected.name}';
    context.push('/community/new$query');
  }

  void _showShareDemo(AppLocalizations l10n) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.communityShareDemo)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final posts = ref.watch(communityProvider);
    final filtered = _topic == null
        ? posts
        : posts.where((post) => post.topic == _topic).toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.floatingNavSpace(context),
              ),
              children: <Widget>[
                _CommunityHeader(),
                const SizedBox(height: AppSpacing.md),
                _ComposerPrompt(onTap: () => _openComposer()),
                const SizedBox(height: AppSpacing.md),
                _TopicChips(
                  selected: _topic,
                  onSelected: (value) => setState(() => _topic = value),
                  l10n: l10n,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (filtered.isEmpty)
                  EmptyView(
                    icon: Icons.forum_outlined,
                    title: l10n.communityNoPosts,
                    message: l10n.communityNoPostsBody,
                    action: PrimaryButton(
                      label: l10n.communityStartPost,
                      icon: Icons.edit_outlined,
                      onPressed: () => _openComposer(),
                    ),
                  )
                else
                  for (final post in filtered) ...<Widget>[
                    CommunityPostView(
                      post: post,
                      isArabic: isArabic,
                      l10n: l10n,
                      onTap: () => context.push('/community/post/${post.id}'),
                      onLike: () => ref
                          .read(communityProvider.notifier)
                          .toggleLike(post.id),
                      onComment: () =>
                          context.push('/community/post/${post.id}'),
                      onShare: () => _showShareDemo(l10n),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.communityDisclaimer,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.onSurfaceMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CommunityHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.communityTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ComposerPrompt extends StatelessWidget {
  const _ComposerPrompt({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PremiumPressable(
      borderRadius: AppSpacing.radiusLg,
      onTap: onTap,
      child: PremiumSurface(
        radius: AppSpacing.radiusLg,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            CommunityAvatar(name: l10n.communityYou, size: 40),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.communityWritePost,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.onSurfaceMuted),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.primaryDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicChips extends StatelessWidget {
  const _TopicChips({
    required this.selected,
    required this.onSelected,
    required this.l10n,
  });

  final CommunityTopic? selected;
  final ValueChanged<CommunityTopic?> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final options = <(CommunityTopic?, String)>[
      (null, l10n.communityAllTopics),
      (CommunityTopic.newbornCare, l10n.communityTopicNewbornCare),
      (CommunityTopic.feeding, l10n.communityTopicFeeding),
      (CommunityTopic.sleep, l10n.communityTopicSleep),
      (CommunityTopic.hospitals, l10n.communityTopicHospitals),
      (CommunityTopic.tips, l10n.communityTopicTips),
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
