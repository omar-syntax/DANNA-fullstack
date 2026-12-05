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
import '../data/demo_community.dart';
import 'community_post_view.dart';
import 'community_providers.dart';
import 'community_widgets.dart';

class CommunityPostPage extends ConsumerStatefulWidget {
  const CommunityPostPage({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<CommunityPostPage> createState() => _CommunityPostPageState();
}

class _CommunityPostPageState extends ConsumerState<CommunityPostPage> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _showShareDemo(AppLocalizations l10n) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.communityShareDemo)));
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    ref
        .read(communityProvider.notifier)
        .addComment(widget.postId, CommunityText(en: text, ar: text));
    _commentController.clear();
    _commentFocus.unfocus();
  }

  CommunityPost? _findPost(List<CommunityPost> posts) {
    for (final post in posts) {
      if (post.id == widget.postId) return post;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final notifier = ref.read(communityProvider.notifier);
    final post = _findPost(ref.watch(communityProvider));

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.communityPostTitle,
              subtitle: l10n.communityTitle,
              fallbackLocation: '/community',
            ),
            Expanded(
              child: post == null
                  ? EmptyView(
                      icon: Icons.forum_outlined,
                      title: l10n.communityPostNotFound,
                      message: l10n.communityPostNotFoundBody,
                      action: SecondaryButton(
                        label: l10n.communityBackToFeed,
                        onPressed: () => context.go('/community'),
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
                            CommunityPostView(
                              post: post,
                              isArabic: isArabic,
                              l10n: l10n,
                              expanded: true,
                              onLike: () => notifier.toggleLike(post.id),
                              onComment: _commentFocus.requestFocus,
                              onShare: () => _showShareDemo(l10n),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _CommentsHeader(
                              count: post.comments.length,
                              l10n: l10n,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (post.comments.isEmpty)
                              EmptyView(
                                icon: Icons.chat_bubble_outline_rounded,
                                title: l10n.communityNoComments,
                                message: l10n.communityNoCommentsBody,
                              )
                            else
                              for (final comment in post.comments) ...<Widget>[
                                _CommentCard(
                                  comment: comment,
                                  isArabic: isArabic,
                                  l10n: l10n,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                              ],
                            const SizedBox(height: AppSpacing.md),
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
            if (post != null)
              _CommentBar(
                controller: _commentController,
                focusNode: _commentFocus,
                hintText: l10n.communityAddCommentHint,
                sendTooltip: l10n.communitySend,
                onSend: _sendComment,
              ),
          ],
        ),
      ),
    );
  }
}

class _CommentsHeader extends StatelessWidget {
  const _CommentsHeader({required this.count, required this.l10n});

  final int count;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          l10n.communityCommentsTitle,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 3, 10, 3),
              child: Text(
                l10n.communityCommentsCount(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.comment,
    required this.isArabic,
    required this.l10n,
  });

  final CommunityComment comment;
  final bool isArabic;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final author = communityCommentAuthor(comment, isArabic, l10n);
    return PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CommunityAvatar(name: author, size: 36),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  comment.body.resolve(isArabic),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.gray700, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentBar extends StatelessWidget {
  const _CommentBar({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.sendTooltip,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String sendTooltip;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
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
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    decoration: InputDecoration(
                      hintText: hintText,
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Tooltip(
                  message: sendTooltip,
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: FilledButton(
                      onPressed: onSend,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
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
