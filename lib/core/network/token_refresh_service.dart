import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/storage/app_preferences.dart';

enum RefreshResult { success, invalid, failed }

Future<RefreshResult> refreshToken() async {
  final token = AppPreferences.getRefreshToken();
  if (token == null || token.isEmpty) return RefreshResult.invalid;

  try {
    final refreshDio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    final response = await refreshDio.post(
      ApiConstants.refreshToken,
      data: {'refreshToken': token},
    );

    final data = response.data?['data'];
    final accessToken = data?['accessToken'] as String?;

    if (response.statusCode == 200 && accessToken != null) {
      await AppPreferences.saveAccessToken(accessToken);
      final newRefresh = data['refreshToken'] as String?;
      if (newRefresh != null) await AppPreferences.saveRefreshToken(newRefresh);
      return RefreshResult.success;
    }
    return RefreshResult.invalid;
  } on DioException catch (e) {
    final code = e.response?.statusCode;
    // Server rejected the refresh token -> real logout
    if (code == 400 || code == 401 || code == 403) return RefreshResult.invalid;
    // No internet / timeout / 5xx -> do NOT logout
    return RefreshResult.failed;
  } catch (_) {
    return RefreshResult.failed;
  }
}