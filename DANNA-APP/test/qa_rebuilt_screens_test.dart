// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/models/booking.dart';
import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/newborn.dart';
import 'package:danna_app/core/models/user.dart';
import 'package:danna_app/core/network/api_client.dart';
import 'package:danna_app/core/network/api_failure.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:danna_app/core/storage/token_storage.dart';
import 'package:danna_app/core/theme/app_theme.dart';
import 'package:danna_app/core/widgets/app_buttons.dart';
import 'package:danna_app/features/auth/presentation/auth_controller.dart';
import 'package:danna_app/features/bookings/data/bookings_repository.dart';
import 'package:danna_app/features/bookings/presentation/booking_form_page.dart';
import 'package:danna_app/features/bookings/presentation/bookings_providers.dart';
import 'package:danna_app/features/hospitals/presentation/hospital_detail_page.dart';
import 'package:danna_app/features/hospitals/presentation/hospitals_providers.dart';
import 'package:danna_app/features/hospitals/presentation/saved_hospitals_providers.dart';
import 'package:danna_app/features/nearby/presentation/location_providers.dart';
import 'package:danna_app/features/newborns/presentation/newborns_providers.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader('Cairo')
      ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Cairo-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Cairo-ExtraBold.ttf'));
    await loader.load();
  });

  const sizes = <Size>[
    Size(320, 3000),
    Size(390, 3000),
    Size(430, 3000),
    Size(800, 3000),
  ];

  for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
    testWidgets(
      'Hospital details lays out on phones and tablets (${locale.languageCode})',
      (tester) async {
        final l10n = await AppLocalizations.delegate.load(locale);
        if (locale.languageCode == 'ar') {
          expect(l10n.hospitalOverview, isNot('Overview'));
          expect(l10n.bookingSectionRequest, isNot('Request details'));
        }
        for (final size in sizes) {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                hospitalDetailProvider.overrideWith2(
                  (id) => _FakeHospitalDetail(id),
                ),
                savedHospitalsProvider.overrideWith(_FakeSaved.new),
                currentLocationProvider.overrideWith(_FakeLocation.new),
                isOnlineProvider.overrideWith(
                  (ref) => const Stream<bool>.empty(),
                ),
              ],
              child: MaterialApp(
                locale: locale,
                theme: AppTheme.light(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: HospitalDetailPage(
                  key: ValueKey<String>('${locale.languageCode}-$size'),
                  hospitalId: 1,
                ),
              ),
            ),
          );
          await tester.pump();

          expect(
            tester.takeException(),
            isNull,
            reason:
                'Hospital details overflowed at $size '
                '(${locale.languageCode})',
          );
          expect(find.text(l10n.hospitalOverview), findsOneWidget);
          expect(find.text(l10n.hospitalUnits), findsOneWidget);
        }
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'Booking request lays out on phones and tablets (${locale.languageCode})',
      (tester) async {
        final l10n = await AppLocalizations.delegate.load(locale);
        for (final size in sizes) {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          final router = GoRouter(
            initialLocation: '/booking/new?hospitalId=1&unitId=1',
            routes: <RouteBase>[
              GoRoute(
                path: '/booking/new',
                builder: (_, _) => const BookingFormPage(),
              ),
            ],
          );
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                hospitalDetailProvider.overrideWith2(
                  (id) => _FakeHospitalDetail(id),
                ),
                authProvider.overrideWith(_FakeAuth.new),
                newbornsProvider.overrideWith(
                  (ref) async => <Newborn>[
                    const Newborn(id: 1, fullName: 'نور محمد عبد الرحمن'),
                  ],
                ),
                isOnlineProvider.overrideWith(
                  (ref) => const Stream<bool>.empty(),
                ),
              ],
              child: MaterialApp.router(
                locale: locale,
                theme: AppTheme.light(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: router,
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));

          expect(
            tester.takeException(),
            isNull,
            reason:
                'Booking request overflowed at $size '
                '(${locale.languageCode})',
          );
          expect(find.byType(BookingFormPage), findsOneWidget);
          expect(find.text(l10n.bookingSectionRequest), findsOneWidget);
          expect(find.text(l10n.bookingSectionGuardian), findsOneWidget);
          expect(find.text(l10n.bookingSubmit), findsOneWidget);
        }
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );
  }

  testWidgets('Hospital details scrolls to reviews on a small phone', (
    tester,
  ) async {
    for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      final l10n = await AppLocalizations.delegate.load(locale);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hospitalDetailProvider.overrideWith2(
              (id) => _FakeHospitalDetail(id),
            ),
            savedHospitalsProvider.overrideWith(_FakeSaved.new),
            currentLocationProvider.overrideWith(_FakeLocation.new),
            isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
          ],
          child: MaterialApp(
            locale: locale,
            theme: AppTheme.light(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HospitalDetailPage(
              key: ValueKey<String>('scroll-${locale.languageCode}'),
              hospitalId: 1,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text(_hospital.reviews.first.body),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();

      expect(
        find.text(_hospital.reviews.first.body).hitTestable(),
        findsOneWidget,
      );
      expect(find.text(l10n.hospitalBookingRequest), findsWidgets);
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Hospital details handles empty API data', (tester) async {
    for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 4000);
      final l10n = await AppLocalizations.delegate.load(locale);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hospitalDetailProvider.overrideWith2(
              (id) => _FakeHospitalDetail(
                id,
                hospital: const HospitalSummary(id: 1),
              ),
            ),
            savedHospitalsProvider.overrideWith(_FakeSaved.new),
            currentLocationProvider.overrideWith(_FakeLocation.new),
            isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
          ],
          child: MaterialApp(
            locale: locale,
            theme: AppTheme.light(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HospitalDetailPage(
              key: ValueKey<String>('empty-${locale.languageCode}'),
              hospitalId: 1,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.hospitalNoDescription), findsOneWidget);
      expect(find.text(l10n.hospitalNoUnits), findsOneWidget);
      expect(find.text(l10n.hospitalNoEquipment), findsOneWidget);
      expect(find.text(l10n.hospitalNoDoctors), findsOneWidget);
      expect(find.text(l10n.hospitalNoReviews), findsOneWidget);
      expect(find.text(l10n.noData), findsOneWidget);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Hospital details saved, contact and booking actions work', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final locale = const Locale('en');
    final l10n = await AppLocalizations.delegate.load(locale);
    final router = GoRouter(
      initialLocation: '/hospital/1',
      routes: <RouteBase>[
        GoRoute(
          path: '/hospital/:id',
          builder: (_, state) => HospitalDetailPage(
            hospitalId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/booking/new',
          builder: (_, state) => Scaffold(
            body: Text(
              'booking-${state.uri.queryParameters['hospitalId']}-'
              '${state.uri.queryParameters['unitId']}',
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hospitalDetailProvider.overrideWith2((id) => _FakeHospitalDetail(id)),
          savedHospitalsProvider.overrideWith(_FakeSavedToggle.new),
          currentLocationProvider.overrideWith(_FakeLocation.new),
          isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
        ],
        child: MaterialApp.router(
          locale: locale,
          theme: AppTheme.light(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(
      find.widgetWithText(SecondaryButton, l10n.hospitalContact),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.hospitalCall), findsWidgets);
    expect(find.text(l10n.email), findsWidgets);
    expect(find.text(l10n.hospitalWebsite), findsWidgets);
    expect(find.text(l10n.hospitalDirections), findsWidgets);

    await tester.tapAt(const Offset(400, 8));
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(PrimaryButton, l10n.hospitalBookingRequest).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('booking-1-1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Booking request validates quantity against capacity', (
    tester,
  ) async {
    final locale = const Locale('en');
    final l10n = await AppLocalizations.delegate.load(locale);
    final repository = _FakeBookingsRepository();
    await _pumpBookingForm(tester, locale: locale, repository: repository);

    await tester.enterText(find.byType(TextFormField).first, '99');
    await tester.tap(find.text(l10n.bookingSubmit));
    await tester.pump();

    expect(repository.bodies, isEmpty);
    expect(find.text(l10n.bookingCapacityError), findsOneWidget);
    expect(find.byType(BookingFormPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Booking request submits and navigates with the right payload', (
    tester,
  ) async {
    final locale = const Locale('en');
    final l10n = await AppLocalizations.delegate.load(locale);
    final repository = _FakeBookingsRepository();
    await _pumpBookingForm(tester, locale: locale, repository: repository);

    await tester.enterText(find.byType(TextFormField).first, '2');
    await tester.tap(find.text(l10n.bookingSubmit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.bodies, hasLength(1));
    final body = repository.bodies.single;
    expect(body['hospital_id'], 1);
    expect(body['incubator_unit_id'], 1);
    expect(body['newborn_id'], 1);
    expect(body['requested_quantity'], 2);
    expect(body['guardian_name'], 'مريم أحمد');
    expect(body['guardian_phone'], '01000000000');
    expect(find.text('bookings-target'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Booking request shows a conflict message without navigating', (
    tester,
  ) async {
    final locale = const Locale('en');
    final l10n = await AppLocalizations.delegate.load(locale);
    final repository = _FakeBookingsRepository(
      error: const ApiFailure(kind: FailureKind.conflict, statusCode: 409),
    );
    await _pumpBookingForm(tester, locale: locale, repository: repository);

    await tester.tap(find.text(l10n.bookingSubmit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.bodies, hasLength(1));
    expect(find.text(l10n.bookingCapacityError), findsWidgets);
    expect(find.byType(BookingFormPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpBookingForm(
  WidgetTester tester, {
  required Locale locale,
  required BookingsRepository repository,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1200);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/booking/new?hospitalId=1&unitId=1',
    routes: <RouteBase>[
      GoRoute(path: '/booking/new', builder: (_, _) => const BookingFormPage()),
      GoRoute(
        path: '/bookings',
        builder: (_, _) => const Scaffold(body: Text('bookings-target')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hospitalDetailProvider.overrideWith2((id) => _FakeHospitalDetail(id)),
        authProvider.overrideWith(_FakeAuth.new),
        newbornsProvider.overrideWith(
          (ref) async => <Newborn>[
            const Newborn(id: 1, fullName: 'نور محمد عبد الرحمن'),
          ],
        ),
        bookingsRepositoryProvider.overrideWithValue(repository),
        isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
      ],
      child: MaterialApp.router(
        locale: locale,
        theme: AppTheme.light(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
}

class _FakeBookingsRepository extends BookingsRepository {
  _FakeBookingsRepository({this.error})
    : super(ApiClient(dio: Dio(), tokens: TokenStorage()));

  final Object? error;
  final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];

  @override
  Future<Booking> create(Map<String, dynamic> body) async {
    bodies.add(Map<String, dynamic>.of(body));
    final failure = error;
    if (failure != null) throw failure;
    return const Booking(id: 1, bookingReference: 'D-1');
  }
}

class _FakeHospitalDetail extends HospitalDetailNotifier {
  _FakeHospitalDetail(super.hospitalId, {this.hospital});

  final HospitalSummary? hospital;

  @override
  AsyncValue<HospitalSummary> build() => AsyncValue.data(hospital ?? _hospital);
}

class _FakeSaved extends SavedHospitalsNotifier {
  @override
  List<HospitalSummary> build() => const <HospitalSummary>[];
}

class _FakeSavedToggle extends SavedHospitalsNotifier {
  @override
  List<HospitalSummary> build() => const <HospitalSummary>[];

  @override
  Future<void> toggle(HospitalSummary hospital) async {
    final exists = state.any((item) => item.id == hospital.id);
    state = exists
        ? state.where((item) => item.id != hospital.id).toList(growable: false)
        : <HospitalSummary>[hospital, ...state];
  }
}

class _FakeLocation extends CurrentLocationNotifier {
  @override
  LocationState build() => const LocationState();
}

class _FakeAuth extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    initializing: false,
    authenticated: true,
    user: AppUser(id: 1, name: 'مريم أحمد', phone: '01000000000'),
  );
}

final HospitalSummary _hospital = HospitalSummary(
  id: 1,
  name: 'مستشفى الأطفال التخصصي الحديث للحضانات وحديثي الولادة',
  city: 'القاهرة',
  governorate: 'القاهرة',
  address: '١٢ شارع التسعين الشمالي، التجمع الخامس، بجوار مركز الأطفال',
  shortDescription: 'رعاية متكاملة لحديثي الولادة والحضانات على مدار الساعة مع فريق طبي متخصص.',
  overview:
      'يقدم المستشفى رعاية متكاملة لحديثي الولادة، ويضم وحدة حضانات مجهزة '
      'بأحدث الأجهزة وفريقًا من الاستشاريين وأطباء الأطفال. الحالة المتاحة '
      'معلومة مُبلَّغ عنها من المستشفى ويتم تأكيدها بعد المراجعة.',
  phone: '01000000000',
  contactEmail: 'contact@children-hospital.example',
  websiteUrl: 'https://children-hospital.example',
  workingHours: '٢٤ ساعة طوال أيام الأسبوع',
  locationUrl: 'https://maps.example.com',
  incubatorUnits: <IncubatorUnit>[
    const IncubatorUnit(
      id: 1,
      name: 'وحدة الحضانات الحديثة للحالات المستقرة',
      totalCapacity: 12,
      availableCapacity: 8,
      price: 1500,
      availabilityUpdatedAt: null,
    ),
    const IncubatorUnit(
      id: 2,
      name: 'وحدة العناية المركزة لحديثي الولادة',
      totalCapacity: 6,
      availableCapacity: 2,
      price: 3200,
      availabilityUpdatedAt: null,
    ),
  ],
  medicalServices: const <MedicalService>[
    MedicalService(
      id: 1,
      name: 'استشارات طب الأطفال وحديثي الولادة',
      category: 'العيادات الخارجية',
      shortDescription: 'متابعة دورية للحالات بعد الخروج من الحضانات.',
    ),
  ],
  reportedTotalCapacity: 18,
  reportedAvailableCapacity: 10,
  latitude: 30.1,
  longitude: 31.4,
  rating: 4.7,
  reviewCount: 128,
  doctors: const <HospitalDoctor>[
    HospitalDoctor(
      id: 1,
      name: 'د. سارة عبد الرحمن',
      specialty: 'استشاري طب حديثي الولادة',
      bio: 'خبرة واسعة في رعاية الحالات المبكرة ومتابعة الحضانات.',
    ),
  ],
  equipment: const <HospitalEquipment>[
    HospitalEquipment(
      id: 1,
      name: 'حضانات حديثة مزودة بأجهزة مراقبة مستمرة للتنفس',
      status: 'available',
    ),
  ],
  reviews: <HospitalReview>[
    HospitalReview(
      id: 1,
      author: 'أم لطفل حديث الولادة',
      rating: 5,
      body: 'فريق طبي متعاون وشرح واضح لكل خطوة في الرعاية.',
      createdAt: DateTime(2026, 1, 1),
    ),
  ],
  reportedAvailabilityUpdatedAt: DateTime(2026, 1, 1, 10, 30),
);
