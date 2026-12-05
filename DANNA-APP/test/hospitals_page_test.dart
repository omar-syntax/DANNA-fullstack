// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/theme/app_theme.dart';
import 'package:danna_app/core/utils/geo.dart';
import 'package:danna_app/features/hospitals/presentation/hospitals_page.dart';
import 'package:danna_app/features/hospitals/presentation/hospitals_providers.dart';
import 'package:danna_app/features/nearby/data/location_service.dart';
import 'package:danna_app/features/nearby/presentation/location_providers.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  const location = UserLocation(
    latitude: 30.0444,
    longitude: 31.2357,
    label: 'Cairo, Egypt',
  );

  Future<void> pumpHospitals(
    WidgetTester tester, {
    required Locale locale,
    required Size size,
    AsyncValue<Paginated<HospitalSummary>>? hospitals,
    LocationState? locationState,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allHospitalsProvider.overrideWith(
            () => _FixedAllHospitalsNotifier(
              hospitals ?? AsyncValue<Paginated<HospitalSummary>>.data(_page()),
            ),
          ),
          currentLocationProvider.overrideWith(
            () => _FixedLocationNotifier(
              locationState ??
                  const LocationState(
                    status: LocationStatus.ready,
                    location: location,
                  ),
            ),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          theme: AppTheme.light(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HospitalsPage(),
        ),
      ),
    );
    await tester.pump();
  }

  for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
    testWidgets('Hospitals list reuses API data and lays out on all widths '
        '(${locale.languageCode})', (tester) async {
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final width in const <double>[320, 390, 430, 800]) {
        await pumpHospitals(tester, locale: locale, size: Size(width, 1200));

        expect(find.text(l10n.hospitalsTitle), findsOneWidget);
        expect(find.text('Cairo NICU'), findsOneWidget);
        expect(find.text('Alexandria Care'), findsOneWidget);
        expect(find.text('Cairo, Egypt'), findsOneWidget);
        expect(find.text(l10n.changeLocation), findsOneWidget);
        expect(find.text(l10n.homeHospitalsCount(2)), findsOneWidget);
        expect(
          find.text(
            '${l10n.availabilityAvailable} ${l10n.availabilityReportedSuffix}',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            '${l10n.availabilityLimited} ${l10n.availabilityReportedSuffix}',
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.hospitalsSortedByDistance), findsOneWidget);

        final distance = Geo.formatKm(
          Geo.distanceKm(location.latitude, location.longitude, 30.05, 31.25),
        );
        expect(find.text(distance), findsOneWidget);

        expect(
          tester.takeException(),
          isNull,
          reason: 'Hospitals overflowed at ${width}px (${locale.languageCode})',
        );
      }
    });
  }

  testWidgets('search filters API hospitals and shows an empty state', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await pumpHospitals(
      tester,
      locale: const Locale('en'),
      size: const Size(390, 1200),
    );

    expect(find.text('Cairo NICU'), findsOneWidget);
    expect(find.text('Alexandria Care'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Alex');
    await tester.pump();

    expect(find.text('Cairo NICU'), findsNothing);
    expect(find.text('Alexandria Care'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'not-a-hospital');
    await tester.pump();

    expect(find.text(l10n.hospitalsSearchNoResults), findsOneWidget);
    expect(find.text(l10n.hospitalsClearSearch), findsOneWidget);

    await tester.tap(find.text(l10n.hospitalsClearSearch));
    await tester.pump();

    expect(find.text('Cairo NICU'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('location card opens the real map picker in select mode', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const HospitalsPage()),
        GoRoute(
          path: '/nearby',
          builder: (_, state) => Scaffold(
            body: Text('nearby-select-${state.uri.queryParameters['select']}'),
          ),
        ),
        GoRoute(
          path: '/hospital/:id',
          builder: (_, state) =>
              Scaffold(body: Text('hospital-${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allHospitalsProvider.overrideWith(
            () => _FixedAllHospitalsNotifier(
              AsyncValue<Paginated<HospitalSummary>>.data(_page()),
            ),
          ),
          currentLocationProvider.overrideWith(
            () => _FixedLocationNotifier(
              const LocationState(
                status: LocationStatus.ready,
                location: location,
              ),
            ),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.changeLocation));
    await tester.pumpAndSettle();
    expect(find.text('nearby-select-1'), findsOneWidget);
  });

  testWidgets('hospital card opens the existing detail route', (tester) async {
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const HospitalsPage()),
        GoRoute(
          path: '/hospital/:id',
          builder: (_, state) =>
              Scaffold(body: Text('hospital-${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/nearby',
          builder: (_, _) => const Scaffold(body: Text('nearby')),
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allHospitalsProvider.overrideWith(
            () => _FixedAllHospitalsNotifier(
              AsyncValue<Paginated<HospitalSummary>>.data(_page()),
            ),
          ),
          currentLocationProvider.overrideWith(
            () => _FixedLocationNotifier(
              const LocationState(
                status: LocationStatus.ready,
                location: location,
              ),
            ),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cairo NICU'));
    await tester.pumpAndSettle();
    expect(find.text('hospital-1'), findsOneWidget);
  });

  testWidgets('selected map coordinates return to the hospitals results', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allHospitalsProvider.overrideWith(
            () => _FixedAllHospitalsNotifier(
              AsyncValue<Paginated<HospitalSummary>>.data(_page()),
            ),
          ),
          locationServiceProvider.overrideWithValue(
            const _FakeLocationService(),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HospitalsPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(l10n.hospitalsSetLocation), findsOneWidget);
    expect(find.text(l10n.hospitalsSortedByDistance), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HospitalsPage)),
    );
    final selected = await container
        .read(currentLocationProvider.notifier)
        .useCoordinates(
          latitude: 30.0444,
          longitude: 31.2357,
          languageCode: 'en',
        );
    await tester.pump();

    expect(selected, isTrue);
    final state = container.read(currentLocationProvider);
    expect(state.hasLocation, isTrue);
    expect(state.location?.isManual, isTrue);
    expect(state.location?.latitude, 30.0444);
    expect(find.text('Selected area'), findsOneWidget);
    expect(find.text(l10n.hospitalsSortedByDistance), findsOneWidget);
    expect(
      find.text(Geo.formatKm(Geo.distanceKm(30.0444, 31.2357, 30.05, 31.25))),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('error state exposes retry without inventing hospitals', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await pumpHospitals(
      tester,
      locale: const Locale('en'),
      size: const Size(390, 1200),
      hospitals: AsyncValue<Paginated<HospitalSummary>>.error(
        Exception('offline'),
        StackTrace.empty,
      ),
    );

    expect(find.text(l10n.retry), findsOneWidget);
    expect(find.text('Cairo NICU'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Paginated<HospitalSummary> _page() {
  return Paginated<HospitalSummary>(
    items: <HospitalSummary>[
      HospitalSummary.fromJson(<String, dynamic>{
        'id': 1,
        'name': 'Cairo NICU',
        'city': 'Cairo',
        'address': 'Nasr City',
        'latitude': 30.05,
        'longitude': 31.25,
        'rating': 4.5,
        'review_count': 12,
        'incubator_units': <dynamic>[
          <String, dynamic>{
            'id': 7,
            'name': 'NICU',
            'total_capacity': 8,
            'available_capacity': 2,
          },
        ],
      }),
      HospitalSummary.fromJson(<String, dynamic>{
        'id': 2,
        'name': 'Alexandria Care',
        'city': 'Alexandria',
        'address': 'Sidi Gaber',
        'latitude': 31.2,
        'longitude': 29.9,
        'incubator_units': <dynamic>[
          <String, dynamic>{
            'id': 8,
            'name': 'NICU',
            'total_capacity': 5,
            'available_capacity': 0,
          },
        ],
      }),
    ],
    currentPage: 1,
    perPage: 50,
    total: 2,
    lastPage: 1,
  );
}

class _FixedAllHospitalsNotifier extends AllHospitalsNotifier {
  _FixedAllHospitalsNotifier(this.value);

  final AsyncValue<Paginated<HospitalSummary>> value;

  @override
  AsyncValue<Paginated<HospitalSummary>> build() => value;

  @override
  Future<void> refresh() async {}
}

class _FixedLocationNotifier extends CurrentLocationNotifier {
  _FixedLocationNotifier(this.value);

  final LocationState value;

  @override
  LocationState build() => value;

  @override
  Future<bool> locate({bool requestPermission = true}) async =>
      value.hasLocation;
}

class _FakeLocationService extends LocationService {
  const _FakeLocationService();

  @override
  Future<UserLocation> fromCoordinates(
    double latitude,
    double longitude, {
    String languageCode = 'en',
  }) async => UserLocation(
    latitude: latitude,
    longitude: longitude,
    label: 'Selected area',
    isManual: true,
  );
}
