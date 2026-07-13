import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/constants/navigator_key.dart';
import 'package:housizy/core/network/network_error_handler.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/logger.dart';

class NetworkClient {
  final SessionManager sessionManager;

  late final Dio dio;

  bool _isHandlingSessionExpiry = false;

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
        onRequest: (options, handler) async {
          final token = AppPreferences.getAccessToken();

          AppLogger.debug("Access Token : $token");

          if (token != null && token.isNotEmpty) {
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
              '[$requestId] REQUEST => '
              '[${options.method}] '
              '${options.baseUrl}${options.path}',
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
              '[$requestId] RESPONSE => '
              '[${response.statusCode}] '
              '${response.requestOptions.path}',
            );

            AppLogger.debug('[$requestId] RESPONSE BODY => ${response.data}');
          }

          handler.next(response);
        },

        onError: (DioException error, handler) async {
          final requestId = error.requestOptions.extra['requestId'];

          final networkError = NetworkErrorHandler.handle(error);

          AppLogger.error('[$requestId] ${networkError.message}');

          if (kDebugMode) {
            AppLogger.debug(
              '[$requestId] ERROR BODY => ${error.response?.data}',
            );
          }

          if (error.response?.statusCode == 401 && !_isHandlingSessionExpiry) {
            _isHandlingSessionExpiry = true;

            AppLogger.debug("========== SESSION EXPIRED ==========");

            await AppPreferences.clearSession();

            await sessionManager.notifySessionExpired();

            navigatorKey.currentContext?.go(AppRoutes.login);

            // AppRouter.router.go(AppRoutes.login);

            _isHandlingSessionExpiry = false;
          }

          handler.reject(error);
        },
      ),
    );
  }
}
