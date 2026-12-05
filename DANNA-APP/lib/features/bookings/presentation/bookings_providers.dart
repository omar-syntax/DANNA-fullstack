import 'package:danna_app/core/models/booking.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_failure.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bookings_repository.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(ref.watch(apiClientProvider));
});

final bookingsProvider = FutureProvider<Paginated<Booking>>((ref) {
  return ref.watch(bookingsRepositoryProvider).list();
});

final bookingDetailProvider = FutureProvider.family<Booking, int>((ref, id) {
  return ref.watch(bookingsRepositoryProvider).detail(id);
});

/// Shared localized message for any failure raised by a booking request.
String bookingErrorMessage(Object? error, AppLocalizations l10n) {
  if (error is! ApiFailure) return l10n.errorGeneric;
  if (error.fieldErrors.isNotEmpty) return l10n.errorValidation;

  return switch (error.kind) {
    FailureKind.network => l10n.offlineMessage,
    FailureKind.timeout => l10n.errorTimeout,
    FailureKind.unauthorized => l10n.errorUnauthorized,
    FailureKind.forbidden => l10n.errorForbidden,
    FailureKind.notFound => l10n.errorNotFound,
    FailureKind.conflict => l10n.errorConflict,
    FailureKind.validation => l10n.errorValidation,
    FailureKind.rateLimited => l10n.errorTooManyRequests,
    FailureKind.server => l10n.errorServer,
    FailureKind.cancelled => l10n.errorGeneric,
    FailureKind.unknown => l10n.errorGeneric,
  };
}
