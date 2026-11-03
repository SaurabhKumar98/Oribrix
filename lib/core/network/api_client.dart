import 'package:dio/dio.dart';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/network/api_error_message.dart';
import 'package:housizy/core/network/network_error_handler.dart';

class ApiClient {
  final Dio dio;

  ApiClient(this.dio);

  Never _handleError(Object error) {
    if (error is DioException) {
      final response = error.response;
      final extracted = extractApiErrorMessage(response?.data);
      final networkException = NetworkErrorHandler.handle(error);

      // Prefer the server's own message when we can read one cleanly.
      final message = (extracted != null && extracted.trim().isNotEmpty)
          ? extracted.trim()
          : networkException.message;

      throw AppException(
        message: message,
        statusCode: response?.statusCode ?? networkException.statusCode,
      );
    }

    if (error is AppException) {
      throw error;
    }

    throw const AppException(
      message: 'Something went wrong. Please try again.',
    );
  }

  Map<String, dynamic> _validateResponse(dynamic responseData) {
    if (responseData is! Map<String, dynamic>) {
      // Nginx/proxy HTML (502 etc.) often arrives as a String body.
      final extracted = extractApiErrorMessage(responseData);
      throw AppException(
        message: extracted ?? 'Invalid response format from server.',
      );
    }

    return responseData;
  }

  Future<T> get<T>({
    required String url,
    Map<String, dynamic>? queryParameters,
    required T Function(Map<String, dynamic>) parser,
    Options? options,
  }) async {
    try {
      final response = await dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
      );
      return parser(_validateResponse(response.data));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<T> post<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(Map<String, dynamic>) parser,
    Options? options,
  }) async {
    try {
      final response = await dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return parser(_validateResponse(response.data));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<T> put<T>({
    required String url,
    dynamic data,
    required T Function(Map<String, dynamic>) parser,
    Options? options,
  }) async {
    try {
      final response = await dio.put(url, data: data, options: options);

      return parser(_validateResponse(response.data));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<T> patch<T>({
    required String url,
    dynamic data,
    required T Function(Map<String, dynamic>) parser,
    Options? options,
  }) async {
    try {
      final response = await dio.patch(url, data: data, options: options);

      return parser(_validateResponse(response.data));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<T> delete<T>({
    required String url,
    dynamic data,
    required T Function(Map<String, dynamic>) parser,
    Options? options,
  }) async {
    try {
      final response = await dio.delete(url, data: data, options: options);

      return parser(_validateResponse(response.data));
    } catch (e) {
      _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getMap({
    required String url,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
      );

      return _validateResponse(response.data);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<Map<String, dynamic>> postMap({
    required String url,
    dynamic data,
    Options? options,
  }) async {
    try {
      final response = await dio.post(url, data: data, options: options);

      return _validateResponse(response.data);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> postVoid({
    required String url,
    dynamic data,
    Options? options,
  }) async {
    try {
      await dio.post(url, data: data, options: options);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> putVoid({
    required String url,
    dynamic data,
    Options? options,
  }) async {
    try {
      await dio.put(url, data: data, options: options);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> patchVoid({
    required String url,
    dynamic data,
    Options? options,
  }) async {
    try {
      await dio.patch(url, data: data, options: options);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> deleteVoid({
    required String url,
    dynamic data,
    Options? options,
  }) async {
    try {
      await dio.delete(url, data: data, options: options);
    } catch (e) {
      _handleError(e);
    }
  }
}
