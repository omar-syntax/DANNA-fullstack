import 'dart:async';

import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:danna_app/core/storage/app_preferences.dart';
import 'package:danna_app/core/storage/token_storage.dart';
import 'package:danna_app/features/hospitals/data/hospital_cache.dart';
import 'package:danna_app/features/hospitals/data/hospitals_repository.dart';
import 'package:danna_app/features/hospitals/presentation/hospitals_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hospital page cache round-trips nested hospital data', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final cache = HospitalPageCache(prefs);

    await cache.write('test-page', _page('Cached Hospital'));

    final cached = cache.read('test-page');
    expect(cached, isNotNull);
    expect(cached!.isFresh, isTrue);
    expect(cached.page.items.single.name, 'Cached Hospital');
    expect(cached.page.items.single.availableCapacity, 2);
    expect(
      cached.page.items.single.incubatorUnits.single.images.single.url,
      'https://example.com/unit.jpg',
    );

    await cache.writeDetail(1, cached.page.items.single);
    final detail = cache.readDetail(1);
    expect(detail, isNotNull);
    expect(detail!.hospital.name, 'Cached Hospital');
    expect(detail.hospital.lowestPrice, 1500);
  });

  test(
    'home shows cached data immediately and refreshes without a loading gap',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      await HospitalPageCache(prefs)
          .write('home:all:6', _page('Cached Hospital'));

      final repository = _FakeHospitalsRepository();
      final container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
          hospitalsRepositoryProvider.overrideWithValue(repository),
          isOnlineProvider.overrideWith((ref) => Stream<bool>.empty()),
        ],
      );
      addTearDown(container.dispose);

      final initial = container.read(homeHospitalsProvider);
      expect(initial.isLoading, isFalse);
      expect(initial.value?.items.single.name, 'Cached Hospital');

      // A manual refresh starts the network call without clearing cached cards.
      final refreshFuture = container
          .read(homeHospitalsProvider.notifier)
          .refresh();
      expect(repository.searchCalls, 1);
      expect(container.read(homeHospitalsProvider).isLoading, isFalse);
      expect(
        container.read(homeHospitalsProvider).value?.items.single.name,
        'Cached Hospital',
      );

      repository.complete(_page('Fresh Hospital'));
      await refreshFuture;

      final refreshed = container.read(homeHospitalsProvider);
      expect(refreshed.isLoading, isFalse);
      expect(refreshed.value?.items.single.name, 'Fresh Hospital');
    },
  );
}

Paginated<HospitalSummary> _page(String name) {
  return Paginated<HospitalSummary>(
    items: [
      HospitalSummary.fromJson(<String, dynamic>{
        'id': 1,
        'name': name,
        'city': 'Cairo',
        'incubator_units': <dynamic>[
          <String, dynamic>{
            'id': 7,
            'name': 'NICU',
            'total_capacity': 8,
            'available_capacity': 2,
            'price': '1500.00',
            'images': <dynamic>[
              <String, dynamic>{
                'id': 9,
                'url': 'https://example.com/unit.jpg',
                'is_primary': true,
              },
            ],
          },
        ],
      }),
    ],
    currentPage: 1,
    perPage: 15,
    total: 1,
    lastPage: 1,
  );
}

class _FakeHospitalsRepository extends HospitalsRepository {
  _FakeHospitalsRepository()
    : super(ApiClient(dio: Dio(), tokens: TokenStorage()));

  final Completer<Paginated<HospitalSummary>> _completer =
      Completer<Paginated<HospitalSummary>>();
  int searchCalls = 0;

  void complete(Paginated<HospitalSummary> page) => _completer.complete(page);

  @override
  Future<Paginated<HospitalSummary>> search({
    String search = '',
    String? city,
    String? governorate,
    bool availableOnly = false,
    String sort = 'name',
    int page = 1,
    int perPage = 15,
  }) {
    searchCalls++;
    return _completer.future;
  }

  @override
  Future<HospitalSummary> detail(int id) =>
      throw UnimplementedError('detail is not used in this test');
}
