import 'booking.dart';
import 'model_helpers.dart';

/// Role of the author of a chat message.
enum SenderRole {
  patient('patient'),
  hospital('hospital'),
  system('system');

  const SenderRole(this.code);

  final String code;

  factory SenderRole.fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'patient' || 'user' => SenderRole.patient,
      'hospital' || 'staff' || 'admin' => SenderRole.hospital,
      'system' => SenderRole.system,
      _ => SenderRole.patient,
    };
  }
}

/// A conversation about a booking.
class MessageThread {
  final int id;
  final int bookingId;
  final int hospitalId;
  final int patientId;
  final String subject;
  final String status;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final DateTime? createdAt;
  final BookingParty? hospital;
  final BookingParty? booking;

  const MessageThread({
    this.id = 0,
    this.bookingId = 0,
    this.hospitalId = 0,
    this.patientId = 0,
    this.subject = '',
    this.status = 'open',
    this.lastMessageAt,
    this.unreadCount = 0,
    this.createdAt,
    this.hospital,
    this.booking,
  });

  factory MessageThread.fromJson(Map<String, dynamic> json) {
    BookingParty? party(dynamic value) {
      if (value is! Map || value.isEmpty) return null;
      return BookingParty.fromJson(jsonMap(value));
    }

    return MessageThread(
      id: jsonId(json['id']) ?? 0,
      bookingId: jsonId(json['booking_id']) ?? 0,
      hospitalId: jsonId(json['hospital_id']) ?? 0,
      patientId: jsonId(json['patient_id']) ?? 0,
      subject: jsonString(json['subject']),
      status: jsonString(json['status'], 'open'),
      lastMessageAt: jsonDate(json['last_message_at']),
      unreadCount: jsonInt(json['unread_count']),
      createdAt: jsonDate(json['created_at']),
      hospital: party(json['hospital']),
      booking: party(json['booking']),
    );
  }

  bool get hasUnread => unreadCount > 0;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'booking_id': bookingId,
    'hospital_id': hospitalId,
    'patient_id': patientId,
    'subject': subject,
    'status': status,
    'last_message_at': lastMessageAt?.toIso8601String(),
    'unread_count': unreadCount < 0 ? 0 : unreadCount,
    'created_at': createdAt?.toIso8601String(),
    'hospital': hospital == null
        ? null
        : <String, dynamic>{'id': hospital!.id, 'name': hospital!.name},
    'booking': booking == null
        ? null
        : <String, dynamic>{
            'id': booking!.id,
            'booking_reference': booking!.bookingReference ?? '',
          },
  };
}

/// A single message inside a [MessageThread].
class ChatMessage {
  final int id;
  final int threadId;
  final int senderId;
  final SenderRole senderRole;
  final String body;
  final bool isRead;
  final DateTime? createdAt;

  const ChatMessage({
    this.id = 0,
    this.threadId = 0,
    this.senderId = 0,
    this.senderRole = SenderRole.patient,
    this.body = '',
    this.isRead = false,
    this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: jsonId(json['id']) ?? 0,
    threadId: jsonId(json['thread_id']) ?? 0,
    senderId: jsonId(json['sender_id']) ?? 0,
    senderRole: SenderRole.fromCode(jsonNullableString(json['sender_role'])),
    body: jsonString(json['body']),
    isRead: jsonBool(json['is_read']),
    createdAt: jsonDate(json['created_at']),
  );

  bool get hasUnread => !isRead;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'thread_id': threadId,
    'sender_id': senderId,
    'sender_role': senderRole.code,
    'body': body,
    'is_read': isRead,
    'created_at': createdAt?.toIso8601String(),
  };
}
