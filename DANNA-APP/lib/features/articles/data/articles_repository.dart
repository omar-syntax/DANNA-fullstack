import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';

import 'article.dart';

class ArticlesRepository {
  ArticlesRepository(this._api);

  final ApiClient _api;

  Future<Paginated<Article>> list({int page = 1}) async {
    final response = await _api.get(
      '/api/public/articles',
      query: <String, dynamic>{
        'page': page,
        'per_page': 12,
      },
    );
    return Paginated<Article>.fromJson(response, Article.fromJson);
  }
}
