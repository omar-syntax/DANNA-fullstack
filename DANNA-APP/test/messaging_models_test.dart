import 'package:danna_app/core/models/booking.dart';
import 'package:danna_app/core/models/message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('thread payload from the mobile API is parsed with its relations', () {
    final thread = MessageThread.fromJson(<String, dynamic>{
      'id': 7,
      'booking_id': 12,
      'hospital_id': 3,
      'patient_id': 9,
      'subject': 'Question about incubator',
      'status': 'open',
      'last_message_at': '2026-11-18T01:54:33.000000Z',
      'unread_count': 2,
      'created_at': '2026-11-18T01:52:29.000000Z',
      'hospital': <String, dynamic>{'id': 3, 'name': 'EL NASS'},
      'booking': <String, dynamic>{
        'id': 12,
        'booking_reference': 'NC-D25EDWPJWP',
      },
    });

    expect(thread.id, 7);
    expect(thread.bookingId, 12);
    expect(thread.hospital?.name, 'EL NASS');
    expect(thread.booking?.bookingReference, 'NC-D25EDWPJWP');
    expect(thread.hasUnread, isTrue);
    expect(thread.lastMessageAt, isNotNull);
  });

  test('message sender roles are normalized and read state is preserved', () {
    final patient = ChatMessage.fromJson(<String, dynamic>{
      'id': 1,
      'thread_id': 7,
      'sender_id': 9,
      'sender_role': 'patient',
      'body': 'Hello',
      'is_read': false,
    });
    final hospital = ChatMessage.fromJson(<String, dynamic>{
      'id': 2,
      'thread_id': 7,
      'sender_id': 21,
      'sender_role': 'staff',
      'body': 'We will review',
      'is_read': true,
    });

    expect(patient.senderRole, SenderRole.patient);
    expect(patient.hasUnread, isTrue);
    expect(hospital.senderRole, SenderRole.hospital);
    expect(hospital.hasUnread, isFalse);
  });

  test('booking status codes tolerate legacy aliases', () {
    expect(BookingStatus.fromCode('pending').code, 'pending_review');
    expect(BookingStatus.fromCode('approved').code, 'accepted');
    expect(BookingStatus.fromCode('canceled').code, 'cancelled');
    expect(BookingStatus.fromCode('nothing').code, 'unknown');
    expect(BookingStatus.fromCode('accepted').isOpen, isTrue);
    expect(BookingStatus.fromCode('completed').isTerminal, isTrue);
  });
}
