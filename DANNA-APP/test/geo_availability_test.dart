import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/utils/geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Geo', () {
    test('Haversine distance is close to the known Cairo-Alexandria gap', () {
      final distance = Geo.distanceKm(30.0444, 31.2357, 31.2001, 29.9187);
      expect(distance, greaterThan(160));
      expect(distance, lessThan(200));
    });

    test('distance formatting switches between metres and kilometres', () {
      expect(Geo.formatKm(0.42), '420 m');
      expect(Geo.formatKm(2.34), '2.3 km');
      expect(Geo.formatKm(12.6), '13 km');
      expect(Geo.formatKm(double.nan), isEmpty);
    });
  });

  group('Hospital availability', () {
    test('available beds are derived from incubator units', () {
      final hospital = HospitalSummary.fromJson({
        'incubator_units': [
          {'total_capacity': 8, 'available_capacity': 3},
        ],
      });
      expect(hospital.availability, HospitalAvailability.available);
      expect(hospital.hasAvailability, isTrue);
    });

    test('reported capacity with zero available is limited, not invented', () {
      final hospital = HospitalSummary.fromJson({
        'incubator_units': [
          {'total_capacity': 8, 'available_capacity': 0},
        ],
      });
      expect(hospital.availability, HospitalAvailability.limited);
      expect(hospital.hasAvailability, isFalse);
    });

    test('missing capacity stays unknown', () {
      final hospital = HospitalSummary.fromJson({'name': 'No capacity'});
      expect(hospital.availability, HospitalAvailability.unknown);
    });

    test('coordinates are only trusted when valid and non-zero', () {
      expect(
        HospitalSummary.fromJson({'latitude': 30.1, 'longitude': 31.2})
            .hasCoordinates,
        isTrue,
      );
      expect(
        HospitalSummary.fromJson({'latitude': 0, 'longitude': 0})
            .hasCoordinates,
        isFalse,
      );
      expect(
        HospitalSummary.fromJson({'latitude': 130, 'longitude': 31.2})
            .hasCoordinates,
        isFalse,
      );
      expect(HospitalSummary.fromJson({}).hasCoordinates, isFalse);
    });

    test('latest availability timestamp wins across units', () {
      final hospital = HospitalSummary.fromJson({
        'incubator_units': [
          {'availability_updated_at': '2026-01-01T10:00:00Z'},
          {'availability_updated_at': '2026-02-02T10:00:00Z'},
        ],
      });
      expect(
        hospital.latestAvailabilityUpdatedAt,
        DateTime.parse('2026-02-02T10:00:00Z'),
      );
    });
  });

  group('Hospital optional fields', () {
    test(
      'rating, reviews, doctors and equipment survive a JSON round trip',
      () {
        final hospital = HospitalSummary.fromJson({
          'id': 7,
          'name': 'Danna Hospital',
          'logo_url': 'https://example.com/logo.png',
          'rating': 4.5,
          'review_count': 2,
          'reviews': [
            {'author_name': 'Mona', 'rating': 5, 'body': 'Kind team'},
          ],
          'doctors': [
            {'name': 'Dr. Ali', 'specialty': 'Neonatology'},
          ],
          'equipment': [
            {'name': 'Ventilator', 'availability_status': 'available'},
          ],
        });

        final restored = HospitalSummary.fromJson(hospital.toJson());

        expect(restored.displayImageUrl, 'https://example.com/logo.png');
        expect(restored.rating, 4.5);
        expect(restored.reviewCount, 2);
        expect(restored.reviews.single.author, 'Mona');
        expect(restored.doctors.single.name, 'Dr. Ali');
        expect(restored.equipment.single.status, 'available');
      },
    );

    test('no rating is exposed when the backend omits it', () {
      final hospital = HospitalSummary.fromJson({'id': 1, 'name': 'A'});
      expect(hospital.rating, isNull);
      expect(hospital.reviewCount, isNull);
      expect(hospital.reviews, isEmpty);
    });
  });
}
