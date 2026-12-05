import 'model_helpers.dart';

/// Backend booking status codes.
enum BookingStatus {
  pendingReview('pending_review'),
  additionalInformationRequired('additional_information_required'),
  accepted('accepted'),
  rejected('rejected'),
  cancelled('cancelled'),
  confirmed('confirmed'),
  completed('completed'),
  unknown('unknown');

  const BookingStatus(this.code);

  final String code;

  factory BookingStatus.fromCode(String? code) {
    final normalized = (code ?? '')
        .trim()
        .replaceAll('-', '_')
        .replaceAll(' ', '_')
        .toLowerCase();
    return switch (normalized) {
      'pending_review' => BookingStatus.pendingReview,
      'pending' => BookingStatus.pendingReview,
      'additional_information_required' =>
        BookingStatus.additionalInformationRequired,
      'accepted' => BookingStatus.accepted,
      'approved' => BookingStatus.accepted,
      'rejected' => BookingStatus.rejected,
      'cancelled' => BookingStatus.cancelled,
      'canceled' => BookingStatus.cancelled,
      'confirmed' => BookingStatus.confirmed,
      'completed' => BookingStatus.completed,
      _ => BookingStatus.unknown,
    };
  }

  /// True while the booking can still move through the workflow.
  bool get isOpen =>
      this == pendingReview ||
      this == additionalInformationRequired ||
      this == accepted ||
      this == confirmed;

  /// True when no further action is expected (unknown codes are treated this
  /// way so that UI actions stay disabled for unrecognised statuses).
  bool get isTerminal => !isOpen;
}

/// Compact nested objects returned alongside a booking (hospital, unit,
/// newborn).
class BookingParty {
  final int id;
  final String name;
  final String? city;
  final String? bookingReference;
  final DateTime? dateOfBirth;

  const BookingParty({
    this.id = 0,
    this.name = '',
    this.city,
    this.bookingReference,
    this.dateOfBirth,
  });

  factory BookingParty.fromJson(Map<String, dynamic> json) => BookingParty(
    id: jsonId(json['id']) ?? 0,
    name: jsonString(
      json.containsKey('name') ? json['name'] : json['full_name'],
    ),
    city: jsonNullableString(json['city']),
    bookingReference: jsonNullableString(json['booking_reference']),
    dateOfBirth: jsonDate(json['date_of_birth']),
  );
}

/// One entry of a booking's status history.
class BookingStatusEntry {
  final int id;
  final BookingStatus? fromStatus;
  final BookingStatus toStatus;
  final int? actorId;
  final String? reason;
  final DateTime? createdAt;

  const BookingStatusEntry({
    this.id = 0,
    this.fromStatus,
    this.toStatus = BookingStatus.unknown,
    this.actorId,
    this.reason,
    this.createdAt,
  });

  factory BookingStatusEntry.fromJson(Map<String, dynamic> json) {
    final from = jsonNullableString(json['from_status']);
    return BookingStatusEntry(
      id: jsonId(json['id']) ?? 0,
      fromStatus: from == null ? null : BookingStatus.fromCode(from),
      toStatus: BookingStatus.fromCode(jsonNullableString(json['to_status'])),
      actorId: jsonNullableInt(json['actor_id']),
      reason: jsonNullableString(json['reason']),
      createdAt: jsonDate(json['created_at']),
    );
  }
}

/// An uploaded document attached to a booking.
class BookingDocument {
  final int id;
  final String documentType;
  final String fileName;
  final String mimeType;
  final int fileSize;
  final DateTime? createdAt;

  const BookingDocument({
    this.id = 0,
    this.documentType = '',
    this.fileName = '',
    this.mimeType = '',
    this.fileSize = 0,
    this.createdAt,
  });

  factory BookingDocument.fromJson(Map<String, dynamic> json) =>
      BookingDocument(
        id: jsonId(json['id']) ?? 0,
        documentType: jsonString(json['document_type']),
        fileName: jsonString(json['file_name']),
        mimeType: jsonString(json['mime_type']),
        fileSize: jsonInt(json['file_size']),
        createdAt: jsonDate(json['created_at']),
      );
}

/// An incubator booking as returned by the mobile bookings endpoints.
class Booking {
  final int id;
  final String bookingReference;
  final int userId;
  final int newbornId;
  final int hospitalId;
  final int incubatorUnitId;
  final BookingStatus status;
  final DateTime? requestedStartDate;
  final DateTime? requestedEndDate;
  final int requestedQuantity;
  final double estimatedPrice;
  final String estimatedPriceText;
  final double? finalPrice;
  final String? finalPriceText;
  final String currency;
  final String guardianName;
  final String guardianPhone;
  final String guardianRelationship;
  final String medicalInformation;
  final String requiredCareDetails;
  final String currentLocation;
  final String? rejectionReason;
  final String? additionalInformationRequest;
  final DateTime? cancelledAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final BookingParty? hospital;
  final BookingParty? incubatorUnit;
  final BookingParty? newborn;
  final List<BookingStatusEntry> statusHistory;
  final List<BookingDocument> documents;

  const Booking({
    this.id = 0,
    this.bookingReference = '',
    this.userId = 0,
    this.newbornId = 0,
    this.hospitalId = 0,
    this.incubatorUnitId = 0,
    this.status = BookingStatus.unknown,
    this.requestedStartDate,
    this.requestedEndDate,
    this.requestedQuantity = 1,
    this.estimatedPrice = 0.0,
    this.estimatedPriceText = '',
    this.finalPrice,
    this.finalPriceText,
    this.currency = 'SAR',
    this.guardianName = '',
    this.guardianPhone = '',
    this.guardianRelationship = '',
    this.medicalInformation = '',
    this.requiredCareDetails = '',
    this.currentLocation = '',
    this.rejectionReason,
    this.additionalInformationRequest,
    this.cancelledAt,
    this.confirmedAt,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
    this.hospital,
    this.incubatorUnit,
    this.newborn,
    this.statusHistory = const <BookingStatusEntry>[],
    this.documents = const <BookingDocument>[],
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final estimatedRaw = jsonNullableString(json['estimated_price']);
    final finalRaw = jsonNullableString(json['final_price']);

    BookingParty? party(dynamic value) {
      if (value is! Map || value.isEmpty) return null;
      return BookingParty.fromJson(jsonMap(value));
    }

    return Booking(
      id: jsonId(json['id']) ?? 0,
      bookingReference: jsonString(json['booking_reference']),
      userId: jsonId(json['user_id']) ?? 0,
      newbornId: jsonId(json['newborn_id']) ?? 0,
      hospitalId: jsonId(json['hospital_id']) ?? 0,
      incubatorUnitId: jsonId(json['incubator_unit_id']) ?? 0,
      status: BookingStatus.fromCode(jsonNullableString(json['status'])),
      requestedStartDate: jsonDate(json['requested_start_date']),
      requestedEndDate: jsonDate(json['requested_end_date']),
      requestedQuantity: jsonInt(json['requested_quantity'], 1),
      estimatedPrice:
          jsonNullableDouble(json['estimated_price']) ??
          jsonDouble(estimatedRaw),
      estimatedPriceText: estimatedRaw ?? '',
      finalPrice: jsonNullableDouble(json['final_price']),
      finalPriceText: finalRaw,
      currency: jsonString(json['currency'], 'SAR'),
      guardianName: jsonString(json['guardian_name']),
      guardianPhone: jsonString(json['guardian_phone']),
      guardianRelationship: jsonString(json['guardian_relationship']),
      medicalInformation: jsonString(json['medical_information']),
      requiredCareDetails: jsonString(json['required_care_details']),
      currentLocation: jsonString(json['current_location']),
      rejectionReason: jsonNullableString(json['rejection_reason']),
      additionalInformationRequest: jsonNullableString(
        json['additional_information_request'],
      ),
      cancelledAt: jsonDate(json['cancelled_at']),
      confirmedAt: jsonDate(json['confirmed_at']),
      completedAt: jsonDate(json['completed_at']),
      createdAt: jsonDate(json['created_at']),
      updatedAt: jsonDate(json['updated_at']),
      hospital: party(json['hospital']),
      incubatorUnit: party(json['incubator_unit']),
      newborn: party(json['newborn']),
      statusHistory: jsonMapList(json['status_history'])
          .map((item) => BookingStatusEntry.fromJson(item))
          .toList(growable: false),
      documents: jsonMapList(json['documents'])
          .map((item) => BookingDocument.fromJson(item))
          .toList(growable: false),
    );
  }

  /// The reason shown to the user when a booking needs attention.
  String get reasonText =>
      rejectionReason ?? additionalInformationRequest ?? '';
}

/// Payload used when submitting a new booking from the mobile app.
class BookingCreateRequest {
  final int incubatorUnitId;
  final int? hospitalId;
  final int? newbornId;
  final DateTime? requestedStartDate;
  final DateTime? requestedEndDate;
  final int requestedQuantity;
  final String guardianName;
  final String guardianPhone;
  final String guardianRelationship;
  final String medicalInformation;
  final String requiredCareDetails;
  final String currentLocation;
  final String additionalInformation;

  const BookingCreateRequest({
    required this.incubatorUnitId,
    this.hospitalId,
    this.newbornId,
    this.requestedStartDate,
    this.requestedEndDate,
    this.requestedQuantity = 1,
    this.guardianName = '',
    this.guardianPhone = '',
    this.guardianRelationship = '',
    this.medicalInformation = '',
    this.requiredCareDetails = '',
    this.currentLocation = '',
    this.additionalInformation = '',
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'incubator_unit_id': incubatorUnitId,
      'requested_start_date': formatDateOnly(requestedStartDate),
      'requested_end_date': formatDateOnly(requestedEndDate),
      'requested_quantity': requestedQuantity < 1 ? 1 : requestedQuantity,
      'guardian_name': guardianName,
      'guardian_phone': guardianPhone,
      'guardian_relationship': guardianRelationship,
      'medical_information': medicalInformation,
      'required_care_details': requiredCareDetails,
      'current_location': currentLocation,
      'additional_information': additionalInformation,
    };
    final hospital = hospitalId;
    if (hospital != null) data['hospital_id'] = hospital;
    final newborn = newbornId;
    if (newborn != null) data['newborn_id'] = newborn;
    return data;
  }
}
