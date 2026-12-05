import 'package:dio/dio.dart';

/// A stable, UI-friendly representation of any transport or API failure.
enum FailureKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  server,
  cancelled,
  unknown,
}

class ApiFailure implements Exception {
  const ApiFailure({
    required this.kind,
    this.statusCode,
    this.serverMessage,
    this.fieldErrors = const <String, String>{},
  });

  final FailureKind kind;
  final int? statusCode;
  final String? serverMessage;
  final Map<String, String> fieldErrors;

  bool get isAuthFailure =>
      kind == FailureKind.unauthorized || kind == FailureKind.forbidden;

  factory ApiFailure.fromDio(DioException error) {
    if (error.type == DioExceptionType.cancel) {
      return const ApiFailure(kind: FailureKind.cancelled);
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiFailure(kind: FailureKind.timeout);
    }

    final response = error.response;
    if (response == null) {
      return const ApiFailure(kind: FailureKind.network);
    }

    final message = response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : <String, dynamic>{};
    final serverMessage = message['message'] is String
        ? message['message'] as String
        : null;
    final fieldErrors = <String, String>{};
    final rawErrors = message['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          fieldErrors[key.toString()] = value.first.toString();
        } else if (value != null) {
          fieldErrors[key.toString()] = value.toString();
        }
      });
    }

    final status = response.statusCode ?? 0;
    final kind = switch (status) {
      401 => FailureKind.unauthorized,
      403 => FailureKind.forbidden,
      404 => FailureKind.notFound,
      409 => FailureKind.conflict,
      422 => FailureKind.validation,
      429 => FailureKind.rateLimited,
      >= 500 => FailureKind.server,
      _ => FailureKind.unknown,
    };

    return ApiFailure(
      kind: kind,
      statusCode: status,
      serverMessage: serverMessage,
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() => 'ApiFailure($kind, $statusCode, $serverMessage)';
}
