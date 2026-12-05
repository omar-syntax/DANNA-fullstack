import 'dart:ui' show Locale;

import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('ar');

  Future<void> initialize() async {
    final code = ref.read(appPreferencesProvider).localeCode;
    state = code == 'en' ? const Locale('en') : const Locale('ar');
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref.read(appPreferencesProvider).setLocaleCode(locale.languageCode);
  }

  Future<void> toggle() => setLocale(
    state.languageCode == 'ar' ? const Locale('en') : const Locale('ar'),
  );
}

final onboardingCompleteProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> initialize() async {
    state = ref.read(appPreferencesProvider).onboardingComplete;
  }

  Future<void> complete() async {
    await ref.read(appPreferencesProvider).completeOnboarding();
    state = true;
  }
}
