import 'package:dio/dio.dart';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/network/network_error_handler.dart';

abstract class BaseRemoteDatasource {
  Never handleError(Object error) {
    if (error is AppException) {
      throw error;
    }

    final networkError = NetworkErrorHandler.handle(error);

    throw AppException(
      message: networkError.message,
      statusCode: networkError.statusCode,
    );
  }

  Map<String, dynamic> parseResponse(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const AppException(message: 'Invalid response format from server.');
    }

    return data;
  }

  Map<String, dynamic> validateResponse(Response response) {
    final data = parseResponse(response.data);

    final statusCode = response.statusCode;

    final success = data['success'];

    final message = data['message']?.toString() ?? 'Something went wrong';

    if (statusCode != 200 && statusCode != 201) {
      throw AppException(message: message, statusCode: statusCode);
    }

    if (success == false) {
      throw AppException(message: message, statusCode: statusCode);
    }

    return data;
  }
}
