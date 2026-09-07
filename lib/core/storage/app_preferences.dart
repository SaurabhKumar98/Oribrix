import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static late SharedPreferences _prefs;
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _fcmToken = 'fcm_token';
  static const String _userMobile = 'user_mobile';
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveFCMToken(String token) async {
    await _prefs.setString(_fcmToken, token);
  }

  static String? getFCMToken() {
    return _prefs.getString(_fcmToken);
  }

  static Future<void> saveAccessToken(String token) async {
    await _prefs.setString(_accessTokenKey, token);
  }

  static String? getAccessToken() {
    return _prefs.getString(_accessTokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _prefs.setString(_refreshTokenKey, token);
  }

  static String? getRefreshToken() {
    return _prefs.getString(_refreshTokenKey);
  }

  static Future<void> saveUserId(String userId) async {
    await _prefs.setString(_userIdKey, userId);
  }

  static String? getUserId() {
    return _prefs.getString(_userIdKey);
  }

  static Future<bool> isUserLoggedIn() async {
    final String? accessToken = await getAccessToken();

    return accessToken != null && accessToken.isNotEmpty;
  }

  static Future<void> saveUserMobile(String userMobile) async {
    await _prefs.setString(_userMobile, userMobile);
  }

  static String? getUserMobile() {
    return _prefs.getString(_userMobile);
  }

  static Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    await Future.wait([
      saveAccessToken(accessToken),
      saveRefreshToken(refreshToken),
      saveUserId(userId),
    ]);
  }

  static Future<void> clearSession() async {
    await Future.wait([
      _prefs.remove(_accessTokenKey),
      _prefs.remove(_refreshTokenKey),
      _prefs.remove(_userIdKey),
    ]);
  }
}
