import 'package:danna_app/core/models/model_helpers.dart';

class CommunityText {
  const CommunityText({required this.en, required this.ar});

  final String en;
  final String ar;

  String resolve(bool isArabic) => isArabic ? ar : en;

  bool get isEmpty => en.isEmpty && ar.isEmpty;
}

enum CommunityTopic { newbornCare, feeding, sleep, hospitals, tips }

CommunityTopic communityTopicFromJson(String value) => switch (value) {
  'newborn_care' => CommunityTopic.newbornCare,
  'feeding' => CommunityTopic.feeding,
  'sleep' => CommunityTopic.sleep,
  'hospitals' => CommunityTopic.hospitals,
  _ => CommunityTopic.tips,
};

String communityTopicCode(CommunityTopic topic) => switch (topic) {
  CommunityTopic.newbornCare => 'newborn_care',
  CommunityTopic.feeding => 'feeding',
  CommunityTopic.sleep => 'sleep',
  CommunityTopic.hospitals => 'hospitals',
  CommunityTopic.tips => 'tips',
};

class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.author,
    required this.body,
    this.isMine = false,
  });

  final int id;
  final CommunityText author;
  final CommunityText body;
  final bool isMine;

  factory CommunityComment.fromJson(Map<String, dynamic> json) {
    final author = jsonMap(json['author']);
    final name = jsonString(author['name']);
    return CommunityComment(
      id: jsonId(json['id']) ?? 0,
      author: CommunityText(en: name, ar: name),
      body: CommunityText(
        en: jsonString(json['body']),
        ar: jsonString(json['body']),
      ),
    );
  }
}

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.author,
    required this.topic,
    required this.body,
    required this.timeLabel,
    required this.likes,
    this.liked = false,
    this.comments = const <CommunityComment>[],
    this.isSample = false,
    this.isMine = false,
  });

  final int id;
  final CommunityText author;
  final CommunityTopic topic;
  final CommunityText body;
  final CommunityText timeLabel;
  final int likes;
  final bool liked;
  final List<CommunityComment> comments;
  final bool isSample;
  final bool isMine;

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    final author = jsonMap(json['author']);
    final name = jsonString(author['name']);
    final createdAt = jsonString(json['created_at']);
    return CommunityPost(
      id: jsonId(json['id']) ?? 0,
      author: CommunityText(en: name, ar: name),
      topic: communityTopicFromJson(jsonString(json['topic'])),
      body: CommunityText(
        en: jsonString(json['body']),
        ar: jsonString(json['body']),
      ),
      timeLabel: CommunityText(en: createdAt, ar: createdAt),
      likes: jsonInt(json['likes']),
      liked: json['liked'] == true,
      comments: jsonMapList(json['comments'])
          .map(CommunityComment.fromJson)
          .toList(growable: false),
    );
  }

  CommunityPost copyWith({
    int? likes,
    bool? liked,
    List<CommunityComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      author: author,
      topic: topic,
      body: body,
      timeLabel: timeLabel,
      likes: likes ?? this.likes,
      liked: liked ?? this.liked,
      comments: comments ?? this.comments,
      isSample: isSample,
      isMine: isMine,
    );
  }
}
