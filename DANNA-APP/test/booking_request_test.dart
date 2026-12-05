import 'package:danna_app/core/models/booking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('booking create request includes the hospital required by the API', () {
    final body = const BookingCreateRequest(
      incubatorUnitId: 7,
      hospitalId: 3,
      newbornId: 4,
      requestedQuantity: 1,
      guardianName: 'Parent',
      guardianPhone: '01000000000',
    ).toJson();

    expect(body['hospital_id'], 3);
    expect(body['incubator_unit_id'], 7);
    expect(body['newborn_id'], 4);
  });
}
