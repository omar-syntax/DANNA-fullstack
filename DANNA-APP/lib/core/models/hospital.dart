import 'model_helpers.dart';

/// A single photo of an incubator unit.
class UnitImage {
  final int id;
  final String url;
  final String altText;
  final int sortOrder;
  final bool isPrimary;

  const UnitImage({
    this.id = 0,
    this.url = '',
    this.altText = '',
    this.sortOrder = 0,
    this.isPrimary = false,
  });

  factory UnitImage.fromJson(Map<String, dynamic> json) => UnitImage(
    id: jsonId(json['id']) ?? 0,
    url: jsonString(json['url']),
    altText: jsonString(json['alt_text']),
    sortOrder: jsonInt(json['sort_order']),
    isPrimary: jsonBool(json['is_primary']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'url': url,
    'alt_text': altText,
    'sort_order': sortOrder,
    'is_primary': isPrimary,
  };
}

/// An incubator unit offered by a hospital.
class IncubatorUnit {
  final int id;
  final String name;
  final int totalCapacity;
  final int availableCapacity;
  final double price;
  final String priceText;
  final DateTime? availabilityUpdatedAt;
  final List<UnitImage> images;

  const IncubatorUnit({
    this.id = 0,
    this.name = '',
    this.totalCapacity = 0,
    this.availableCapacity = 0,
    this.price = 0.0,
    this.priceText = '',
    this.availabilityUpdatedAt,
    this.images = const <UnitImage>[],
  });

  factory IncubatorUnit.fromJson(Map<String, dynamic> json) {
    final rawPrice = jsonNullableString(json['price']);
    return IncubatorUnit(
      id: jsonId(json['id']) ?? 0,
      name: jsonString(json['name']),
      totalCapacity: jsonInt(json['total_capacity']),
      availableCapacity: jsonInt(json['available_capacity']),
      price: jsonNullableDouble(json['price']) ?? jsonDouble(rawPrice),
      priceText: rawPrice ?? '',
      availabilityUpdatedAt: jsonDate(json['availability_updated_at']),
      images: jsonMapList(json['images'])
          .map((item) => UnitImage.fromJson(item))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'total_capacity': totalCapacity,
    'available_capacity': availableCapacity,
    'price': priceText.isNotEmpty ? priceText : price.toStringAsFixed(2),
    'availability_updated_at': availabilityUpdatedAt?.toIso8601String(),
    'images': images.map((image) => image.toJson()).toList(growable: false),
  };
}

/// A non-incubator medical service offered by a hospital.
class MedicalService {
  final int id;
  final String name;
  final String category;
  final String shortDescription;
  final String operatingHours;

  const MedicalService({
    this.id = 0,
    this.name = '',
    this.category = '',
    this.shortDescription = '',
    this.operatingHours = '',
  });

  factory MedicalService.fromJson(Map<String, dynamic> json) => MedicalService(
    id: jsonId(json['id']) ?? 0,
    name: jsonString(json['name']),
    category: jsonString(json['category']),
    shortDescription: jsonString(json['short_description']),
    operatingHours: jsonString(json['operating_hours']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'category': category,
    'short_description': shortDescription,
    'operating_hours': operatingHours,
  };
}

/// A public review submitted for a hospital. The mobile API may omit these
/// fields; in that case the UI shows an honest empty state instead of
/// inventing ratings.
class HospitalReview {
  final int id;
  final String author;
  final double? rating;
  final String body;
  final DateTime? createdAt;

  const HospitalReview({
    this.id = 0,
    this.author = '',
    this.rating,
    this.body = '',
    this.createdAt,
  });

  factory HospitalReview.fromJson(Map<String, dynamic> json) => HospitalReview(
    id: jsonId(json['id']) ?? 0,
    author: jsonString(
      json['author_name'] ??
          json['author'] ??
          json['user_name'] ??
          json['name'],
    ),
    rating: jsonNullableDouble(json['rating'] ?? json['stars']),
    body: jsonString(
      json['body'] ?? json['comment'] ?? json['review'] ?? json['content'],
    ),
    createdAt: jsonDate(json['created_at'] ?? json['date']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'author': author,
    'rating': rating,
    'body': body,
    'created_at': createdAt?.toIso8601String(),
  };
}

/// A doctor attached to a hospital when the backend exposes one.
class HospitalDoctor {
  final int id;
  final String name;
  final String specialty;
  final String bio;
  final String photoUrl;

  const HospitalDoctor({
    this.id = 0,
    this.name = '',
    this.specialty = '',
    this.bio = '',
    this.photoUrl = '',
  });

  factory HospitalDoctor.fromJson(Map<String, dynamic> json) => HospitalDoctor(
    id: jsonId(json['id']) ?? 0,
    name: jsonString(json['name'] ?? json['full_name']),
    specialty: jsonString(
      json['specialty'] ?? json['specialisation'] ?? json['title'],
    ),
    bio: jsonString(json['bio'] ?? json['description']),
    photoUrl: jsonString(json['photo_url'] ?? json['avatar_url']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'specialty': specialty,
    'bio': bio,
    'photo_url': photoUrl,
  };
}

/// A piece of medical equipment supplied by a hospital.
class HospitalEquipment {
  final int id;
  final String name;
  final String category;
  final String status;

  const HospitalEquipment({
    this.id = 0,
    this.name = '',
    this.category = '',
    this.status = '',
  });

  factory HospitalEquipment.fromJson(Map<String, dynamic> json) {
    final rawStatus = jsonString(
      json['availability_status'] ??
          json['status'] ??
          json['operational_status'],
    );
    return HospitalEquipment(
      id: jsonId(json['id']) ?? 0,
      name: jsonString(json['name'] ?? json['title']),
      category: jsonString(json['category'] ?? json['type']),
      status: rawStatus.replaceAll('_', ' '),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'category': category,
    'status': status,
  };
}

enum HospitalAvailability { available, limited, unknown }

/// Lightweight hospital representation used by list and detail endpoints.
class HospitalSummary {
  final int id;
  final String name;
  final String city;
  final String governorate;
  final String address;
  final String shortDescription;
  final String overview;
  final String phone;
  final String contactEmail;
  final String logoUrl;
  final String websiteUrl;
  final String workingHours;
  final String locationUrl;
  final List<IncubatorUnit> incubatorUnits;
  final List<MedicalService> medicalServices;

  /// Optional hospital-level rollups sent by some backend versions.
  final int? reportedTotalCapacity;
  final int? reportedAvailableCapacity;
  final double? reportedLowestPrice;
  final double? latitude;
  final double? longitude;
  final double? rating;
  final int? reviewCount;
  final DateTime? reportedAvailabilityUpdatedAt;
  final List<HospitalReview> reviews;
  final List<HospitalDoctor> doctors;
  final List<HospitalEquipment> equipment;

  const HospitalSummary({
    this.id = 0,
    this.name = '',
    this.city = '',
    this.governorate = '',
    this.address = '',
    this.shortDescription = '',
    this.overview = '',
    this.phone = '',
    this.contactEmail = '',
    this.logoUrl = '',
    this.websiteUrl = '',
    this.workingHours = '',
    this.locationUrl = '',
    this.incubatorUnits = const <IncubatorUnit>[],
    this.medicalServices = const <MedicalService>[],
    this.reportedTotalCapacity,
    this.reportedAvailableCapacity,
    this.reportedLowestPrice,
    this.latitude,
    this.longitude,
    this.rating,
    this.reviewCount,
    this.reportedAvailabilityUpdatedAt,
    this.reviews = const <HospitalReview>[],
    this.doctors = const <HospitalDoctor>[],
    this.equipment = const <HospitalEquipment>[],
  });

  factory HospitalSummary.fromJson(
    Map<String, dynamic> json,
  ) => HospitalSummary(
    id: jsonId(json['id']) ?? 0,
    name: jsonString(json['name']),
    city: jsonString(json['city']),
    governorate: jsonString(json['governorate']),
    address: jsonString(json['address']),
    shortDescription: jsonString(json['short_description']),
    overview: jsonString(json['overview']),
    phone: jsonString(json['phone']),
    contactEmail: jsonString(json['contact_email']),
    logoUrl: jsonString(json['logo_url']),
    websiteUrl: jsonString(json['website_url']),
    workingHours: jsonString(json['working_hours']),
    locationUrl: jsonString(json['location_url']),
    incubatorUnits: jsonMapList(json['incubator_units'])
        .map((item) => IncubatorUnit.fromJson(item))
        .toList(growable: false),
    medicalServices: jsonMapList(json['medical_services'])
        .map((item) => MedicalService.fromJson(item))
        .toList(growable: false),
    reportedTotalCapacity: jsonNullableInt(json['total_capacity']),
    reportedAvailableCapacity: jsonNullableInt(json['available_capacity']),
    reportedLowestPrice: jsonNullableDouble(json['lowest_price']),
    latitude: jsonNullableDouble(json['latitude']),
    longitude: jsonNullableDouble(json['longitude']),
    rating: jsonNullableDouble(json['rating'] ?? json['average_rating']),
    reviewCount: jsonNullableInt(
      json['review_count'] ?? json['reviews_count'] ?? json['total_reviews'],
    ),
    reportedAvailabilityUpdatedAt: jsonDate(json['availability_updated_at']),
    reviews: jsonMapList(json['reviews'])
        .map(HospitalReview.fromJson)
        .toList(growable: false),
    doctors: jsonMapList(json['doctors'])
        .map(HospitalDoctor.fromJson)
        .toList(growable: false),
    equipment: jsonMapList(json['equipment'] ?? json['equipments'])
        .map(HospitalEquipment.fromJson)
        .toList(growable: false),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'city': city,
    'governorate': governorate,
    'address': address,
    'short_description': shortDescription,
    'overview': overview,
    'phone': phone,
    'contact_email': contactEmail,
    'logo_url': logoUrl,
    'website_url': websiteUrl,
    'working_hours': workingHours,
    'location_url': locationUrl,
    'incubator_units': incubatorUnits
        .map((unit) => unit.toJson())
        .toList(growable: false),
    'medical_services': medicalServices
        .map((service) => service.toJson())
        .toList(growable: false),
    if (reportedTotalCapacity != null) 'total_capacity': reportedTotalCapacity,
    if (reportedAvailableCapacity != null)
      'available_capacity': reportedAvailableCapacity,
    if (reportedLowestPrice != null) 'lowest_price': reportedLowestPrice,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (rating != null) 'rating': rating,
    if (reviewCount != null) 'review_count': reviewCount,
    if (reportedAvailabilityUpdatedAt != null)
      'availability_updated_at': reportedAvailabilityUpdatedAt
          ?.toIso8601String(),
    'reviews': reviews.map((review) => review.toJson()).toList(growable: false),
    'doctors': doctors.map((doctor) => doctor.toJson()).toList(growable: false),
    'equipment': equipment.map((item) => item.toJson()).toList(growable: false),
  };

  int get totalCapacity {
    final reported = reportedTotalCapacity;
    if (reported != null && reported > 0) return reported;
    return incubatorUnits.fold<int>(0, (sum, unit) => sum + unit.totalCapacity);
  }

  int get availableCapacity {
    final reported = reportedAvailableCapacity;
    if (reported != null && reported > 0) return reported;
    return incubatorUnits.fold<int>(
      0,
      (sum, unit) => sum + unit.availableCapacity,
    );
  }

  double? get lowestPrice {
    final reported = reportedLowestPrice;
    if (reported != null && reported > 0) return reported;

    double? cheapest;
    for (final unit in incubatorUnits) {
      final price = unit.price;
      if (price <= 0) continue;
      if (cheapest == null || price < cheapest) cheapest = price;
    }
    return cheapest;
  }

  bool get hasAvailability => availableCapacity > 0;

  HospitalAvailability get availability {
    if (hasAvailability) return HospitalAvailability.available;
    if (totalCapacity > 0 || reportedAvailableCapacity != null) {
      return HospitalAvailability.limited;
    }
    return HospitalAvailability.unknown;
  }

  bool get hasCoordinates {
    final lat = latitude;
    final lng = longitude;
    if (lat == null || lng == null) return false;
    if (lat == 0 && lng == 0) return false;
    return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
  }

  DateTime? get latestAvailabilityUpdatedAt {
    final reported = reportedAvailabilityUpdatedAt;
    if (reported != null) return reported;
    DateTime? newest;
    for (final unit in incubatorUnits) {
      final updated = unit.availabilityUpdatedAt;
      if (updated == null) continue;
      if (newest == null || updated.isAfter(newest)) newest = updated;
    }
    return newest;
  }

  /// Human-readable location assembled without stray commas.
  String get locationLabel {
    final parts = <String>[
      if (city.trim().isNotEmpty) city.trim(),
      if (governorate.trim().isNotEmpty) governorate.trim(),
    ];
    return parts.join(', ');
  }

  /// Image used on cards and the detail cover. Logos are the only
  /// hospital-level image exposed by the mobile API today.
  String? get displayImageUrl {
    if (logoUrl.trim().isNotEmpty) return logoUrl;
    return primaryImageUrl;
  }

  String? get primaryImageUrl {
    for (final unit in incubatorUnits) {
      for (final image in unit.images) {
        if (image.isPrimary && image.url.isNotEmpty) return image.url;
      }
    }
    for (final unit in incubatorUnits) {
      for (final image in unit.images) {
        if (image.url.isNotEmpty) return image.url;
      }
    }
    return null;
  }
}
