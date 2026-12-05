import 'dart:convert';

class DemoText {
  const DemoText({required this.en, required this.ar});

  final String en;
  final String ar;

  String resolve(bool isArabic) => isArabic ? ar : en;
}

enum DoctorSpecialty { neonatology, pediatrics, preterm }

enum DoctorAvailability { today, tomorrow, unavailable }

class DemoDoctor {
  const DemoDoctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.experienceYears,
    required this.availability,
    required this.bio,
    required this.qualifications,
    required this.phone,
    required this.email,
  });

  final int id;
  final DemoText name;
  final DoctorSpecialty specialty;
  final DemoText hospital;
  final int experienceYears;
  final DoctorAvailability availability;
  final DemoText bio;
  final List<DemoText> qualifications;
  final String phone;
  final String email;

  factory DemoDoctor.fromJson(Map<String, dynamic> json) {
    final rawSpecialty = (json['specialty'] ?? '').toString().toLowerCase();
    final specialty =
        rawSpecialty.contains('preterm') || rawSpecialty.contains('premature')
        ? DoctorSpecialty.preterm
        : rawSpecialty.contains('pediatric')
        ? DoctorSpecialty.pediatrics
        : DoctorSpecialty.neonatology;
    final hospital = json['hospital'] is Map
        ? Map<String, dynamic>.from(json['hospital'] as Map)
        : const <String, dynamic>{};
    final name = (json['name'] ?? '').toString();
    final biography = (json['biography'] ?? '').toString();
    final hospitalName = (hospital['name'] ?? '').toString();

    return DemoDoctor(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: DemoText(en: name, ar: name),
      specialty: specialty,
      hospital: DemoText(en: hospitalName, ar: hospitalName),
      experienceYears: 0,
      availability: DoctorAvailability.unavailable,
      bio: DemoText(en: biography, ar: biography),
      qualifications: parseQualifications(json['qualifications']),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }
}

/// Parses the many shapes a backend qualification payload can take.
///
/// Accepted inputs (including nested combinations of them):
/// - `[{"en": "...", "ar": "..."}, ...]`
/// - `["MD, Pediatrics", "Fellowship in Neonatology"]`
/// - a JSON string that encodes either of the lists above
/// - a single plain string split on newlines, semicolons or bullets
/// - `null`
///
/// Each result preserves both languages so the UI can localise accurately.
List<DemoText> parseQualifications(dynamic raw) {
  final result = <DemoText>[];
  final seen = <String>{};

  void add(DemoText text) {
    final en = text.en.trim();
    final ar = text.ar.trim();
    if (en.isEmpty && ar.isEmpty) return;

    final key = '$en\u0000$ar';
    if (!seen.add(key)) return;

    result.add(DemoText(en: en.isNotEmpty ? en : ar, ar: ar.isNotEmpty ? ar : en));
  }

  void visit(dynamic value) {
    if (value == null) return;

    if (value is Map) {
      final map = <String, dynamic>{};
      value.forEach((dynamic key, dynamic item) {
        map[key.toString()] = item;
      });

      if (map.containsKey('en') || map.containsKey('ar')) {
        add(
          DemoText(
            en: _asText(map['en']),
            ar: _asText(map['ar']),
          ),
        );
      } else {
        map.values.forEach(visit);
      }
      return;
    }

    if (value is List) {
      for (final item in value) {
        visit(item);
      }
      return;
    }

    final text = value.toString().trim();
    if (text.isEmpty) return;

    if (text.startsWith('[') || text.startsWith('{')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is List || decoded is Map) {
          visit(decoded);
          return;
        }
      } on FormatException {
        // Not valid JSON after all; treat as plain text below.
      }
    }

    for (final part in text.split(RegExp(r'\r\n|\r|\n|;|•'))) {
      final item = part.trim();
      if (item.isNotEmpty) {
        add(DemoText(en: item, ar: item));
      }
    }
  }

  visit(raw);
  return List<DemoText>.unmodifiable(result);
}

String _asText(dynamic value) {
  if (value is String) return value;
  if (value is num) return value.toString();
  return '';
}
