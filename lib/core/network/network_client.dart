import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/token_refresh_service.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/logger.dart';

class NetworkClient {
  final SessionManager sessionManager;
  late final Dio dio;

  Completer<bool>? _refreshCompleter;

  static const _publicPaths = [
    'login',
    'send-otp',
    'verify-otp',
    'register',
    'signup',
    'refresh',
  ];

  NetworkClient(this.sessionManager) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        responseType: ResponseType.json,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AppPreferences.getAccessToken();

          if (token != null && token.trim().isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          final requestId = DateTime.now().millisecondsSinceEpoch;
          options.extra['requestId'] = requestId;

          if (kDebugMode) {
            final safeHeaders = Map<String, dynamic>.from(options.headers);
            if (safeHeaders.containsKey('Authorization')) {
              safeHeaders['Authorization'] = 'Bearer ***';
            }
            AppLogger.debug(
              '[$requestId] REQUEST => [${options.method}] ${options.baseUrl}${options.path}',
            );
            AppLogger.debug('[$requestId] HEADERS => $safeHeaders');
            AppLogger.debug('[$requestId] QUERY => ${options.queryParameters}');
            AppLogger.debug('[$requestId] BODY => ${options.data}');
          }

          handler.next(options);
        },

        onResponse: (response, handler) {
          if (kDebugMode) {
            final requestId = response.requestOptions.extra['requestId'];
            final responseData = response.data.toString();
            AppLogger.info(
              '[$requestId] RESPONSE => [${response.statusCode}] ${response.requestOptions.path}',
            );
            AppLogger.debug(
              '[$requestId] DATA => ${responseData.length > 2000 ? '${responseData.substring(0, 2000)}...' : responseData}',
            );
          }
          handler.next(response);
        },

        onError: (error, handler) async {
          final options = error.requestOptions;
          final requestId = options.extra['requestId'];

          if (kDebugMode) {
            AppLogger.error(
              '[$requestId] ERROR => [${options.method}] ${options.path} '
              '[${error.response?.statusCode ?? 'NO_STATUS'}] ${error.message}',
              error: error,
              stackTrace: error.stackTrace,
            );
          }

          final isUnauthorized = error.response?.statusCode == 401;
          final isPublic = _publicPaths.any(options.path.contains);
          final hasSession =
              (AppPreferences.getAccessToken() ?? '').isNotEmpty ||
              (AppPreferences.getRefreshToken() ?? '').isNotEmpty;
          if (!isUnauthorized || isPublic || !hasSession) {
            return handler.next(error);
          }

          if (options.extra['retried'] == true) {
            sessionManager.notifySessionExpired();
            return handler.next(error);
          }

          final sentAuth = options.headers['Authorization'];
          final currentToken = AppPreferences.getAccessToken();
          if (currentToken != null &&
              currentToken.isNotEmpty &&
              sentAuth != 'Bearer $currentToken') {
            return _retry(options, error, handler);
          }

          final refreshed = await _refreshOnce();
          if (refreshed) {
            return _retry(options, error, handler);
          }

          handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshOnce() async {
    final existing = _refreshCompleter;
    if (existing != null) return existing.future;

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      final result = await refreshToken();

      if (result == RefreshResult.invalid) {
        sessionManager.notifySessionExpired(); // root widget does the logout
      }
      completer.complete(result == RefreshResult.success);
    } catch (_) {
      completer.complete(false);
    } finally {
      _refreshCompleter = null;
    }

    return completer.future;
  }

  Future<void> _retry(
    RequestOptions options,
    DioException original,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      options.headers['Authorization'] =
          'Bearer ${AppPreferences.getAccessToken()}';
      options.extra['retried'] = true; // prevents an infinite loop

      final response = await dio.fetch(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(original);
    }
  }
}
