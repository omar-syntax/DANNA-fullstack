import 'package:danna_app/core/models/user.dart';
import 'package:danna_app/core/network/api_failure.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:danna_app/core/storage/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

class AuthState {
  const AuthState({
    this.initializing = true,
    this.authenticated = false,
    this.user,
    this.busy = false,
    this.failure,
  });

  final bool initializing;
  final bool authenticated;
  final AppUser? user;
  final bool busy;
  final ApiFailure? failure;

  AuthState copyWith({
    bool? initializing,
    bool? authenticated,
    AppUser? user,
    bool? busy,
    ApiFailure? failure,
    bool clearFailure = false,
    bool clearUser = false,
  }) {
    return AuthState(
      initializing: initializing ?? this.initializing,
      authenticated: authenticated ?? this.authenticated,
      user: clearUser ? null : (user ?? this.user),
      busy: busy ?? this.busy,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final api = ref.read(apiClientProvider);
    api.onUnauthorized = expire;
    ref.onDispose(() => api.onUnauthorized = null);
    return const AuthState(initializing: true);
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);
  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  Future<void> initialize() async {
    state = state.copyWith(initializing: true, clearFailure: true);
    try {
      await _tokens.load();
    } catch (_) {
      // Secure storage can be unavailable (e.g. in tests or locked-down
      // profiles). Treat that as a guest session rather than crashing.
      await _tokens.clear().catchError((_) {});
    }
    if (!_tokens.isAuthenticated) {
      state = state.copyWith(initializing: false, authenticated: false);
      return;
    }
    try {
      final user = await _repo.currentUser();
      state = state.copyWith(
        initializing: false,
        authenticated: true,
        user: user,
      );
    } catch (_) {
      await _tokens.clear();
      state = state.copyWith(
        initializing: false,
        authenticated: false,
        clearUser: true,
      );
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      final session = await _repo.login(email: email, password: password);
      await _tokens.save(session.token);
      state = state.copyWith(
        busy: false,
        initializing: false,
        authenticated: true,
        user: session.user,
      );
      return true;
    } on ApiFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String languageCode,
  }) async {
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      final session = await _repo.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        languageCode: languageCode,
      );
      await _tokens.save(session.token);
      state = state.copyWith(
        busy: false,
        initializing: false,
        authenticated: true,
        user: session.user,
      );
      return true;
    } on ApiFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      await _repo.logout();
    } catch (_) {
      // Local sign-out must always complete, even when offline.
    }
    await _tokens.clear();
    state = state.copyWith(
      busy: false,
      initializing: false,
      authenticated: false,
      clearUser: true,
    );
  }

  /// Called by the HTTP interceptor on any 401 response.
  void expire() {
    _tokens.clear();
    state = state.copyWith(
      initializing: false,
      authenticated: false,
      busy: false,
      clearUser: true,
    );
  }

  Future<void> refreshUser() async {
    if (!state.authenticated) return;
    try {
      final user = await _repo.currentUser();
      state = state.copyWith(user: user);
    } catch (_) {
      // Keep the cached user; the next request will surface real errors.
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> body) async {
    state = state.copyWith(busy: true, clearFailure: true);
    try {
      final user = await _repo.updateProfile(body);
      state = state.copyWith(busy: false, user: user);
      return true;
    } on ApiFailure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
      return false;
    }
  }

  void clearFailure() => state = state.copyWith(clearFailure: true);
}
