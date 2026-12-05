import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'api_failure.dart';

/// Single HTTP entry point for the whole app.
///
/// Responsibilities: base URL/headers, Bearer token injection, bounded retry
/// with backoff, global 401 sign-out notification and typed error mapping.
class ApiClient {
  ApiClient({required this._dio, required TokenStorage tokens})
    : _authInterceptor = _AuthInterceptor(tokens) {
    _dio.options
      ..baseUrl = ApiConstants.baseUrl
      ..connectTimeout = ApiConstants.connectTimeout
      ..sendTimeout = ApiConstants.sendTimeout
      ..receiveTimeout = ApiConstants.receiveTimeout
      ..headers['Accept'] = 'application/json';

    _dio.interceptors.add(_authInterceptor);
    _dio.interceptors.add(_RetryInterceptor(_dio));
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: false, responseBody: false, error: true),
      );
    }
  }

  final Dio _dio;
  final _AuthInterceptor _authInterceptor;

  /// Wired by the auth provider so a 401 anywhere signs the user out once.
  void Function()? get onUnauthorized => _authInterceptor.onUnauthorized;
  set onUnauthorized(void Function()? value) =>
      _authInterceptor.onUnauthorized = value;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) => _send('GET', path, query: query, cancelToken: cancelToken);

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) => _send('POST', path, body: body, cancelToken: cancelToken);

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) => _send('PATCH', path, body: body, cancelToken: cancelToken);

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) => _send('DELETE', path, body: body, cancelToken: cancelToken);

  Future<dynamic> upload(
    String path, {
    required Map<String, dynamic> fields,
    required String filePath,
    required String fieldName,
    CancelToken? cancelToken,
  }) async {
    final fileName = filePath.split(Platform.pathSeparator).last;
    final form = FormData.fromMap(<String, dynamic>{
      ...fields,
      fieldName: await MultipartFile.fromFile(filePath, filename: fileName),
    });
    return _send('POST', path, body: form, cancelToken: cancelToken);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    CancelToken? cancelToken,
  }) async {
    try {
      final isRead = method == 'GET';
      final response = await _dio.request<dynamic>(
        path,
        queryParameters: query,
        data: body,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          connectTimeout: isRead
              ? ApiConstants.connectTimeout
              : ApiConstants.mutationConnectTimeout,
          sendTimeout: isRead
              ? ApiConstants.sendTimeout
              : ApiConstants.mutationSendTimeout,
          receiveTimeout: isRead
              ? ApiConstants.receiveTimeout
              : ApiConstants.mutationReceiveTimeout,
        ),
      );
      return response.data;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    } on ApiFailure {
      rethrow;
    } catch (_) {
      throw const ApiFailure(kind: FailureKind.unknown);
    }
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._tokens);

  final TokenStorage _tokens;
  void Function()? onUnauthorized;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokens.token;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    if (error.response?.statusCode == 401) {
      _tokens.clear();
      onUnauthorized?.call();
    }
    handler.next(error);
  }
}

class _RetryInterceptor extends Interceptor {
  _RetryInterceptor(this._dio);

  final Dio _dio;

  @override
  Future<void> onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final options = error.requestOptions;
    final attempts = options.extra['retryCount'] as int? ?? 0;
    if (options.method != 'GET' ||
        attempts >= ApiConstants.maxRetries ||
        !_isRetriable(error)) {
      return handler.next(error);
    }

    options.extra['retryCount'] = attempts + 1;
    await Future<void>.delayed(Duration(milliseconds: 350 * (attempts + 1)));
    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static bool _isRetriable(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return true;
    }
    final status = error.response?.statusCode ?? 0;
    return status >= 500;
  }
}
