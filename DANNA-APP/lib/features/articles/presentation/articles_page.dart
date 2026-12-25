// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/premium_content_cards.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/article.dart';
import 'articles_providers.dart';

typedef ArticleUrlLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchArticleUrl(Uri uri) {
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

class ArticlesPage extends ConsumerWidget {
  const ArticlesPage({super.key, this.launchUrlFn = _launchArticleUrl});

  final ArticleUrlLauncher launchUrlFn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final articles = ref.watch(articlesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.articlesTitle)),
      body: articles.when(
        loading: () => LoadingView(message: l10n.articlesLoading),
        error: (_, _) => RefreshIndicator(
          onRefresh: () => ref.refresh(articlesProvider.future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.screenPadding,
            children: <Widget>[
              SizedBox(
                height: 420,
                child: ErrorView(
                  message: l10n.articlesError,
                  retryLabel: l10n.retry,
                  onRetry: () => ref.invalidate(articlesProvider),
                ),
              ),
            ],
          ),
        ),
        data: (page) => RefreshIndicator(
          onRefresh: () => ref.refresh(articlesProvider.future),
          child: _ArticleList(
            articles: page.items,
            locale: locale,
            l10n: l10n,
            launchUrlFn: launchUrlFn,
          ),
        ),
      ),
    );
  }
}

class _ArticleList extends StatelessWidget {
  const _ArticleList({
    required this.articles,
    required this.locale,
    required this.l10n,
    required this.launchUrlFn,
  });

  final List<Article> articles;
  final Locale locale;
  final AppLocalizations l10n;
  final ArticleUrlLauncher launchUrlFn;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.screenPadding,
        children: <Widget>[
          SizedBox(
            height: 420,
            child: EmptyView(
              icon: Icons.menu_book_rounded,
              title: l10n.articlesEmptyTitle,
              message: l10n.articlesEmptyBody,
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxxl,
      ),
      itemCount: articles.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final article = articles[index];
        return _ArticleListCard(
          article: article,
          locale: locale,
          l10n: l10n,
          launchUrlFn: launchUrlFn,
        );
      },
    );
  }
}

class _ArticleListCard extends StatelessWidget {
  const _ArticleListCard({
    required this.article,
    required this.locale,
    required this.l10n,
    required this.launchUrlFn,
  });

  final Article article;
  final Locale locale;
  final AppLocalizations l10n;
  final ArticleUrlLauncher launchUrlFn;

  String get _dateLabel {
    final date = article.publishedAt;
    if (date == null) return l10n.articlesPublished;
    return DateFormat.yMMMd(locale.toLanguageTag()).format(date.toLocal());
  }

  Future<void> _openWebsite(BuildContext context) async {
    final uri = _articleUri(article);
    if (uri == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.articlesOpenError)),
        );
      }
      return;
    }

    final opened = await launchUrlFn(uri);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.articlesOpenError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = article.doctor?.name ?? article.hospital?.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ArticleFeatureCard(
          title: article.title,
          source: source,
          updatedLabel: _dateLabel,
          onTap: () => _openWebsite(context),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => _openWebsite(context),
            icon: const Icon(Icons.open_in_new_rounded, size: 17),
            label: Text(l10n.articlesReadOnWebsite),
            style: TextButton.styleFrom(foregroundColor: AppColors.primaryDeep),
          ),
        ),
      ],
    );
  }
}

Uri? _articleUri(Article article) {
  final supplied = article.publicUrl?.trim();
  if (supplied != null && supplied.isNotEmpty) {
    final parsed = Uri.tryParse(supplied);
    if (parsed != null && (parsed.scheme == 'http' || parsed.scheme == 'https')) {
      return parsed;
    }
  }

  final slug = article.slug.trim();
  if (!RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(slug)) return null;
  return Uri.parse('https://danna-eg.tech/articles/$slug');
}
