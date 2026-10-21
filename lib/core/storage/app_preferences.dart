import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static late SharedPreferences _prefs;
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _fcmToken = 'fcm_token';
  static const String _userMobile = 'user_mobile';

  // Location
  static const String _selectedAddressIdKey = 'selected_address_id';
  static const String _selectedFullAddressKey = 'selected_full_address';
  static const String _selectedStageKey = 'selected_stage';
  static const String _selectedAreaKey = 'selected_area';
  static const String _selectedLatitudeKey = 'selected_latitude';
  static const String _selectedLongitudeKey = 'selected_longitude';

  static const String _cartProductImagesKey = 'cart_product_images';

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

  static Future<void> saveLocation({
    required String addressId,
    required String fullAddress,
    required String stage,
    required String area,
    required double latitude,
    required double longitude,
  }) async {
    await Future.wait([
      _prefs.setString(_selectedAddressIdKey, addressId),
      _prefs.setString(_selectedFullAddressKey, fullAddress),
      _prefs.setString(_selectedStageKey, stage),
      _prefs.setString(_selectedAreaKey, area),
      _prefs.setDouble(_selectedLatitudeKey, latitude),
      _prefs.setDouble(_selectedLongitudeKey, longitude),
    ]);
  }

  static String? getSelectedAddressId() {
    return _prefs.getString(_selectedAddressIdKey);
  }

  static String? getSelectedFullAddress() {
    return _prefs.getString(_selectedFullAddressKey);
  }

  static String? getSelectedStage() {
    return _prefs.getString(_selectedStageKey);
  }

  static String? getSelectedArea() {
    return _prefs.getString(_selectedAreaKey);
  }

  static double? getSelectedLatitude() {
    return _prefs.getDouble(_selectedLatitudeKey);
  }

  static double? getSelectedLongitude() {
    return _prefs.getDouble(_selectedLongitudeKey);
  }

  static bool hasSelectedLocation() {
    return getSelectedFullAddress()?.isNotEmpty == true &&
        getSelectedLatitude() != null &&
        getSelectedLongitude() != null;
  }

  static bool isUsingCurrentLocation() {
    return getSelectedAddressId() == 'current_location';
  }

  static bool isUsingSavedAddress() {
    final addressId = getSelectedAddressId();

    return addressId != null &&
        addressId.isNotEmpty &&
        addressId != 'current_location';
  }

  static Future<void> clearLocation() async {
    await Future.wait([
      _prefs.remove(_selectedAddressIdKey),
      _prefs.remove(_selectedFullAddressKey),
      _prefs.remove(_selectedStageKey),
      _prefs.remove(_selectedAreaKey),
      _prefs.remove(_selectedLatitudeKey),
      _prefs.remove(_selectedLongitudeKey),
    ]);
  }

  static Future<void> saveCartProductImages(List<String> images) async {
    final uniqueImages = images
        .where((image) => image.trim().isNotEmpty)
        .toSet()
        .take(3)
        .toList();

    await _prefs.setStringList(_cartProductImagesKey, uniqueImages);
  }

  static List<String> getCartProductImages() {
    return _prefs.getStringList(_cartProductImagesKey) ?? [];
  }

  static Future<void> clearCartProductImages() async {
    await _prefs.remove(_cartProductImagesKey);
  }

  static Future<void> clearSession() async {
    await Future.wait([
      _prefs.remove(_accessTokenKey),
      _prefs.remove(_refreshTokenKey),
      _prefs.remove(_userIdKey),
    ]);
  }
  static Future<void> clearAllUserData() async {
  await Future.wait([
    clearSession(),
    clearLocation(),
    clearCartProductImages(),
    _prefs.remove(_userMobile),
  ]);
}
}
