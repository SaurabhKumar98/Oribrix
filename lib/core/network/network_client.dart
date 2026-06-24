import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/logger.dart';

import 'network_error_handler.dart';

class NetworkClient {
  final SessionManager sessionManager;
  late final Dio dio;
  bool _isHandlingSessionExpiry = false;

  NetworkClient(this.sessionManager) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        responseType: ResponseType.json,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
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

            AppLogger.info(
              '[$requestId] RESPONSE => [${response.statusCode}] ${response.requestOptions.path}',
            );
          }

          handler.next(response);
        },

        onError: (error, handler) async {
          final networkError = NetworkErrorHandler.handle(error);

          final requestId = error.requestOptions.extra['requestId'];

          AppLogger.error(
            '[$requestId] ${networkError.message}',
            error: error,
            stackTrace: error.stackTrace,
          );

          final statusCode = error.response?.statusCode;

          if (statusCode == 401 && !_isHandlingSessionExpiry) {
            _isHandlingSessionExpiry = true;

            await AppPreferences.clearSession();

            await sessionManager.notifySessionExpired();
          }

          handler.next(error);
        },
      ),
    );
  }
}
