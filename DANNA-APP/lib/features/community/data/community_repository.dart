import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';

import 'demo_community.dart';

class CommunityRepository {
  CommunityRepository(this._api);

  final ApiClient _api;

  Future<Paginated<CommunityPost>> list() async {
    final response = await _api.get('/api/mobile/community/posts');
    return Paginated<CommunityPost>.fromJson(response, CommunityPost.fromJson);
  }

  Future<CommunityPost> createPost({
    required CommunityTopic topic,
    required String body,
  }) async {
    final response = await _api.post(
      '/api/mobile/community/posts',
      body: <String, dynamic>{
        'topic': communityTopicCode(topic),
        'body': body.trim(),
      },
    );
    return CommunityPost.fromJson(jsonMap(response)['data']);
  }

  Future<CommunityPost> comment(int postId, String body) async {
    final response = await _api.post(
      '/api/mobile/community/posts/$postId/comments',
      body: <String, dynamic>{'body': body.trim()},
    );
    return CommunityPost.fromJson(jsonMap(response)['data']);
  }

  Future<CommunityPost> toggleLike(int postId) async {
    final response = await _api.post('/api/mobile/community/posts/$postId/like');
    return CommunityPost.fromJson(jsonMap(response)['data']);
  }
}
