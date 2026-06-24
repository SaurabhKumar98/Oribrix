import 'dart:io';
import 'package:dio/dio.dart';
import 'network_exception.dart';
class NetworkErrorHandler {
  static NetworkException handle(
    Object error,
  ) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return const NetworkException(
            message:
                'Connection timeout. Please try again.',
          );

        case DioExceptionType.sendTimeout:
          return const NetworkException(
            message:
                'Request timeout. Please try again.',
          );

        case DioExceptionType.receiveTimeout:
          return const NetworkException(
            message:
                'Server is taking too long to respond.',
          );

        case DioExceptionType.connectionError:
          return const NetworkException(
            message:
                'No internet connection.',
          );

        case DioExceptionType.cancel:
          return const NetworkException(
            message:
                'Request cancelled.',
          );

        case DioExceptionType.badCertificate:
          return const NetworkException(
            message:
                'Security certificate error.',
          );

        case DioExceptionType.badResponse:
          return _handleBadResponse(
            error.response,
          );

        case DioExceptionType.unknown:
          if (error.error
              is SocketException) {
            return const NetworkException(
              message:
                  'No internet connection.',
            );
          }

          return const NetworkException(
            message:
                'Unexpected error occurred.',
          );
      }
    }

    return const NetworkException(
      message:
          'Something went wrong.',
    );
  }

  static NetworkException
      _handleBadResponse(
    Response? response,
  ) {
    final statusCode =
        response?.statusCode;

    final data =
        response?.data;

    String message =
        'Something went wrong.';

    if (data
        is Map<String, dynamic>) {
      final serverMessage =
          data['message'];

      if (serverMessage != null &&
          serverMessage
              .toString()
              .trim()
              .isNotEmpty) {
        message =
            serverMessage.toString();
      }
    }

    return NetworkException(
      message: message,
      statusCode: statusCode,
      data: data,
    );
  }
}