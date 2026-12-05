import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/connectivity_service.dart';
import '../storage/app_preferences.dart';
import '../storage/token_storage.dart';

/// Overridden in `main()` with the pre-initialised instance.
final appPreferencesProvider = Provider<AppPreferences>((ref) {
  throw UnimplementedError(
    'appPreferencesProvider must be overridden in main()',
  );
});

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final dioProvider = Provider<Dio>((ref) => Dio());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    dio: ref.watch(dioProvider),
    tokens: ref.watch(tokenStorageProvider),
  );
  ref.onDispose(() => client.onUnauthorized = null);
  return client;
});

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

final isOnlineProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).isOnline;
});
