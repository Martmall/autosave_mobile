import 'dart:io';
import 'package:dio/dio.dart';

import '../constants/env.dart';
import '../models/api_error.dart';
import 'token_storage.dart';

/// The single HTTP client the apps use to talk to the DriveHub backend.
///
/// Responsibilities:
///   - Injects the Authorization header from TokenStorage on every request.
///   - Maps Dio errors into our strongly-typed ApiError so UI can react
///     to specific codes ('kyc_required', 'rate_limited', etc.).
///   - Handles 401 by clearing the token and bubbling up an auth error —
///     the app's routing layer redirects to login.
///   - Logs every request in dev.
class ApiClient {
  ApiClient({required this.tokenStorage})
      : _dio = Dio(BaseOptions(
          baseUrl: Env.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        )) {
    _dio.interceptors.add(_authInterceptor());
    if (Env.isDev) {
      _dio.interceptors.add(_logInterceptor());
    }
  }

  final Dio _dio;
  final TokenStorage tokenStorage;

  Dio get dio => _dio;

  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.read();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (err, handler) async {
        if (err.response?.statusCode == 401) {
          await tokenStorage.clear();
        }
        handler.next(err);
      },
    );
  }

  Interceptor _logInterceptor() {
    return LogInterceptor(
      request: true,
      requestHeader: false,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
    );
  }

  /// Converts any Dio exception into an ApiError for consistent UI handling.
  ApiError toApiError(Object error) {
    if (error is DioException) {
      // Map by Dio error type.
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiError.timeout();

        case DioExceptionType.connectionError:
          return ApiError.network();

        case DioExceptionType.badResponse:
          final data = error.response?.data;
          if (data is Map<String, dynamic>) {
            return ApiError(
              message: (data['message'] as String?) ?? 'Request failed.',
              code: data['code'] as String?,
              context: data['context'] as Map<String, dynamic>?,
              httpStatus: error.response?.statusCode,
            );
          }
          return ApiError(
            message: 'HTTP ${error.response?.statusCode ?? '?'} error.',
            httpStatus: error.response?.statusCode,
          );

        case DioExceptionType.cancel:
          return const ApiError(message: 'Request cancelled.');

        case DioExceptionType.badCertificate:
        case DioExceptionType.unknown:
          if (error.error is SocketException) {
            return ApiError.network();
          }
          return ApiError.unknown();
      }
    }
    return ApiError.unknown();
  }
}
