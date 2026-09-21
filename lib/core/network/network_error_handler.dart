import 'dart:io';
import 'package:dio/dio.dart';
import 'package:housizy/core/network/network_exception.dart';

class NetworkErrorHandler {
  static NetworkException handle(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return const NetworkException(
            message: 'Connection timeout. Please try again.',
          );

        case DioExceptionType.sendTimeout:
          return const NetworkException(
            message: 'Request timeout. Please try again.',
          );

        case DioExceptionType.receiveTimeout:
          return const NetworkException(
            message: 'Server is taking too long to respond.',
          );

        case DioExceptionType.connectionError:
          return const NetworkException(message: 'No internet connection.');

        case DioExceptionType.cancel:
          return const NetworkException(message: 'Request cancelled.');

        case DioExceptionType.badCertificate:
          return const NetworkException(message: 'Security certificate error.');

        case DioExceptionType.badResponse:
          return _handleBadResponse(error.response);

        case DioExceptionType.unknown:
          if (error.error is SocketException) {
            return const NetworkException(message: 'No internet connection.');
          }

          return const NetworkException(message: 'Unexpected error occurred.');
      }
    }

    return const NetworkException(message: 'Something went wrong.');
  }

  static NetworkException _handleBadResponse(Response? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String message = 'Something went wrong.';

    if (data is Map<String, dynamic>) {
      final serverMessage = data['message'];

      if (serverMessage != null && serverMessage.toString().trim().isNotEmpty) {
        message = serverMessage.toString();
      }
    }

    switch (statusCode) {
      case 400:
        return NetworkException(message: message, statusCode: statusCode);

      case 401:
        return NetworkException(
          message: message.isNotEmpty ? message : 'Session expired.',
          statusCode: statusCode,
        );

      case 403:
        return NetworkException(
          message: message.isNotEmpty
              ? message
              : 'You do not have permission to perform this action.',
          statusCode: statusCode,
        );

      case 404:
        return NetworkException(
          message: message.isNotEmpty
              ? message
              : 'Requested resource not found.',
          statusCode: statusCode,
        );

      case 422:
        return NetworkException(message: message, statusCode: statusCode);

      case 429:
        return NetworkException(
          message: message.isNotEmpty
              ? message
              : 'Too many requests. Please try again later.',
          statusCode: statusCode,
        );

      case 500:
      case 502:
      case 503:
      case 504:
        return NetworkException(
          message: message.isNotEmpty
              ? message
              : 'Server error. Please try again later.',
          statusCode: statusCode,
        );

      default:
        return NetworkException(message: message, statusCode: statusCode);
    }
  }

  static String getUserFriendlyError(String error) {
    final message = error.toLowerCase();

    if (message.contains('404')) {
      return 'Not Found .Please try again.';
    }

    if (message.contains('401') || message.contains('403')) {
      return 'Your session has expired. Please login again.';
    }

    if (message.contains('400')) {
      return 'Unable to process this request. Please try again.';
    }

    if (message.contains('500') ||
        message.contains('502') ||
        message.contains('503') ||
        message.contains('504')) {
      return 'Something went wrong. Please try again later.';
    }

    if (message.contains('timeout') ||
        message.contains('connection') ||
        message.contains('network')) {
      return 'Please check your internet connection and try again.';
    }

    return 'Something went wrong';
  }
}
