import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/storage/app_preferences.dart';

Future<bool> refreshToken() async {
  try {
    final refreshToken = AppPreferences.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    final refreshDio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    final response = await refreshDio.post(
      ApiConstants.refreshToken,
      data: {"refreshToken": refreshToken},
    );

    if (response.statusCode == 200) {
      final accessToken = response.data["data"]["accessToken"];
      final newRefreshToken = response.data["data"]["refreshToken"];

      await AppPreferences.saveAccessToken(accessToken);

      if (newRefreshToken != null) {
        await AppPreferences.saveRefreshToken(newRefreshToken);
      }

      return true;
    }
  } catch (_) {}

  return false;
}
