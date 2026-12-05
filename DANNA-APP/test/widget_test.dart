// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';

void main() {
  test('paginator handles Laravel flat and nested envelopes', () {
    final hospital = {
      'id': 3,
      'name': 'EL NASS',
      'incubator_units': [
        {'id': 1, 'name': 'NICU', 'total_capacity': 8, 'available_capacity': 2},
      ],
    };

    final flat = Paginated<HospitalSummary>.fromJson({
      'current_page': 1,
      'per_page': 15,
      'total': 1,
      'last_page': 1,
      'data': [hospital],
    }, HospitalSummary.fromJson);
    final nested = Paginated<HospitalSummary>.fromJson({
      'data': {
        'current_page': 1,
        'per_page': 15,
        'total': 1,
        'last_page': 1,
        'data': [hospital],
      },
    }, HospitalSummary.fromJson);

    expect(flat.items.single.name, 'EL NASS');
    expect(nested.items.single.availableCapacity, 2);
    expect(flat.hasMore, isFalse);
  });

  test('hospital rollups are derived from incubator units', () {
    final hospital = HospitalSummary.fromJson({
      'name': 'EL NASS',
      'incubator_units': [
        {'price': '1500.00', 'total_capacity': 8, 'available_capacity': 2},
        {'price': '1200.00', 'total_capacity': 4, 'available_capacity': 0},
      ],
    });
    expect(hospital.totalCapacity, 12);
    expect(hospital.availableCapacity, 2);
    expect(hospital.lowestPrice, 1200);
    expect(hospital.hasAvailability, isTrue);
  });

  testWidgets('localizations resolve both supported locales', (tester) async {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Text(AppLocalizations.of(context).navSearch),
          ),
        ),
      );
      expect(find.byType(Text), findsOneWidget);
      expect(
        AppLocalizations.of(tester.element(find.byType(Text))).navSearch,
        isNotEmpty,
      );
      final localizations = AppLocalizations.of(
        tester.element(find.byType(Text)),
      );
      if (locale.languageCode == 'ar') {
        expect(localizations.appName, 'ضنى');
        expect(localizations.profileAbout, 'عن ضنى');
      }
    }
  });
}
