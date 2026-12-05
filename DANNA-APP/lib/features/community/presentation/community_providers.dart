import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/community_repository.dart';
import '../data/demo_community.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(ref.watch(apiClientProvider));
});

class CommunityNotifier extends Notifier<List<CommunityPost>> {
  CommunityRepository get _repository => ref.read(communityRepositoryProvider);

  @override
  List<CommunityPost> build() {
    Future.microtask(_load);
    return const <CommunityPost>[];
  }

  Future<void> _load() async {
    try {
      final page = await _repository.list();
      state = page.items;
    } on Object {
      // The page remains usable and exposes retry through a fresh provider.
    }
  }

  CommunityPost? postById(int id) {
    for (final post in state) {
      if (post.id == id) return post;
    }
    return null;
  }

  Future<void> toggleLike(int postId) async {
    final post = await _repository.toggleLike(postId);
    _replace(post);
  }

  Future<void> addPost({
    required CommunityTopic topic,
    required CommunityText body,
  }) async {
    final post = await _repository.createPost(topic: topic, body: body.en);
    state = <CommunityPost>[post, ...state];
  }

  Future<void> addComment(int postId, CommunityText body) async {
    final post = await _repository.comment(postId, body.en);
    _replace(post);
  }

  void _replace(CommunityPost updated) {
    state = <CommunityPost>[
      for (final post in state) post.id == updated.id ? updated : post,
    ];
  }
}

final communityProvider =
    NotifierProvider<CommunityNotifier, List<CommunityPost>>(
      CommunityNotifier.new,
    );
