// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/theme/app_theme.dart';
import 'package:danna_app/features/articles/data/article.dart';
import 'package:danna_app/features/articles/presentation/articles_page.dart';
import 'package:danna_app/features/articles/presentation/articles_providers.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const articleJson = <String, dynamic>{
    'title': 'Feeding after discharge',
    'slug': 'feeding-after-discharge',
    'excerpt': 'Practical guidance.',
    'body': 'Offer feeds regularly.',
    'doctor': <String, dynamic>{
      'id': 7,
      'name': 'Dr. Lina Hassan',
      'specialty': 'Neonatology',
    },
    'hospital': <String, dynamic>{'id': 3, 'name': 'DANNA Hospital'},
    'published_at': '2026-01-10T12:00:00Z',
    'public_url': 'https://danna-eg.tech/articles/feeding-after-discharge',
  };

  test('Article parses the public API contract', () {
    final article = Article.fromJson(articleJson);

    expect(article.title, 'Feeding after discharge');
    expect(article.slug, 'feeding-after-discharge');
    expect(article.doctor?.name, 'Dr. Lina Hassan');
    expect(article.hospital?.name, 'DANNA Hospital');
    expect(article.publishedAt, isNotNull);
    expect(article.publicUrl, contains('/articles/feeding-after-discharge'));
  });

  test('Paginated mapping handles the backend public list envelope', () {
    final page = Paginated<Article>.fromJson(
      <String, dynamic>{
        'current_page': 1,
        'last_page': 1,
        'total': 1,
        'data': <Map<String, dynamic>>[articleJson],
      },
      Article.fromJson,
    );

    expect(page.items.single.slug, 'feeding-after-discharge');
    expect(page.total, 1);
  });

  testWidgets('articles page renders loaded state', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final article = Article.fromJson(articleJson);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          articlesProvider.overrideWith(
            (_) => Future.value(Paginated<Article>(items: <Article>[article])),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ArticlesPage(launchUrlFn: (_) async => true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(article.title), findsOneWidget);
    expect(find.text(l10n.articlesReadOnWebsite), findsOneWidget);
  });

  testWidgets('articles page renders empty state', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          articlesProvider.overrideWith((_) async => const Paginated<Article>()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ArticlesPage(launchUrlFn: (_) async => true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.articlesEmptyTitle), findsOneWidget);
  });

  testWidgets('articles page renders error state', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          articlesProvider.overrideWith((_) async => throw Exception('offline')),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ArticlesPage(launchUrlFn: (_) async => true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.articlesError), findsOneWidget);
  });
  testWidgets('article action launches the canonical website URL', (tester) async {
    Uri? launched;
    final article = Article.fromJson(articleJson);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          articlesProvider.overrideWith(
            (_) => Future.value(Paginated<Article>(items: <Article>[article])),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ArticlesPage(
            launchUrlFn: (uri) async {
              launched = uri;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read on website'));

    expect(launched?.toString(), article.publicUrl);
  });
}
