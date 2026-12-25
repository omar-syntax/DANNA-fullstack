import 'package:danna_app/core/providers/core_providers.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/article.dart';
import '../data/articles_repository.dart';

final articlesRepositoryProvider = Provider<ArticlesRepository>((ref) {
  return ArticlesRepository(ref.watch(apiClientProvider));
});

final articlesProvider = FutureProvider<Paginated<Article>>((ref) {
  return ref.watch(articlesRepositoryProvider).list();
});
