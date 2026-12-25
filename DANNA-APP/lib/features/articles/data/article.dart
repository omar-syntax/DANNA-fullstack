import 'package:danna_app/core/models/model_helpers.dart';

class ArticleSourceDoctor {
  const ArticleSourceDoctor({
    required this.id,
    required this.name,
    this.specialty,
  });

  final int id;
  final String name;
  final String? specialty;

  factory ArticleSourceDoctor.fromJson(Map<String, dynamic> json) =>
      ArticleSourceDoctor(
        id: jsonInt(json['id']),
        name: jsonString(json['name']),
        specialty: jsonNullableString(json['specialty']),
      );
}

class ArticleSourceHospital {
  const ArticleSourceHospital({
    required this.id,
    required this.name,
    this.city,
  });

  final int id;
  final String name;
  final String? city;

  factory ArticleSourceHospital.fromJson(Map<String, dynamic> json) =>
      ArticleSourceHospital(
        id: jsonInt(json['id']),
        name: jsonString(json['name']),
        city: jsonNullableString(json['city']),
      );
}

class Article {
  const Article({
    required this.title,
    required this.slug,
    required this.body,
    this.excerpt,
    this.doctor,
    this.hospital,
    this.publishedAt,
    this.publicUrl,
  });

  final String title;
  final String slug;
  final String body;
  final String? excerpt;
  final ArticleSourceDoctor? doctor;
  final ArticleSourceHospital? hospital;
  final DateTime? publishedAt;
  final String? publicUrl;

  String? get sourceName => doctor?.name ?? hospital?.name;

  factory Article.fromJson(Map<String, dynamic> json) {
    final doctorJson = jsonMap(json['doctor']);
    final hospitalJson = jsonMap(json['hospital']);

    return Article(
      title: jsonString(json['title']),
      slug: jsonString(json['slug']),
      excerpt: jsonNullableString(json['excerpt']),
      body: jsonString(json['body']),
      doctor: doctorJson.isEmpty
          ? null
          : ArticleSourceDoctor.fromJson(doctorJson),
      hospital: hospitalJson.isEmpty
          ? null
          : ArticleSourceHospital.fromJson(hospitalJson),
      publishedAt: jsonDate(json['published_at']),
      publicUrl: jsonNullableString(json['public_url']),
    );
  }
}
