import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/network/network_error_handler.dart';


abstract class BaseRemoteDatasource {
  Never handleError(
    Object error,
  ) {
    final networkError =
        NetworkErrorHandler.handle(
      error,
    );

    throw AppException(
      message: networkError.message,
      statusCode:
          networkError.statusCode,
    );
  }

  Map<String, dynamic> parseResponse(
    dynamic data,
  ) {
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        message:
            'Invalid response format from server.',
      );
    }

    return data;
  }
}