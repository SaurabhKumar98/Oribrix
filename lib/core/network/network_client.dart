import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/logger.dart';

class NetworkClient {
  final SessionManager sessionManager;

  late final Dio dio;

  bool _isHandlingSessionExpiry = false;

  NetworkClient(
    this.sessionManager,
  ) {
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

            AppLogger.debug(
              '[$requestId] HEADERS => $safeHeaders',
            );

            AppLogger.debug(
              '[$requestId] QUERY => ${options.queryParameters}',
            );

            AppLogger.debug(
              '[$requestId] BODY => ${options.data}',
            );
          }

          handler.next(options);
        },

        onResponse: (response, handler) {
          if (kDebugMode) {
            final requestId =
                response.requestOptions.extra['requestId'];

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
          final requestId =
              error.requestOptions.extra['requestId'];

          if (kDebugMode) {
            AppLogger.error(
              '[$requestId] ERROR => '
              '[${error.requestOptions.method}] '
              '${error.requestOptions.path} '
              '[${error.response?.statusCode ?? 'NO_STATUS'}] '
              '${error.message}',
              error: error,
              stackTrace: error.stackTrace,
            );
          }

          final statusCode = error.response?.statusCode;

          if (statusCode == 401 &&
              !_isHandlingSessionExpiry) {
            _isHandlingSessionExpiry = true;

            try {
              await AppPreferences.clearSession();
              await sessionManager.notifySessionExpired();
            } finally {
              _isHandlingSessionExpiry = false;
            }
          }

          handler.next(error);
        },
      ),
    );
  }
}