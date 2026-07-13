import 'package:flutter/foundation.dart';
import 'package:housizy/core/storage/app_preferences.dart';

class SessionService {
  SessionService();

  Future<void> saveUserSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    try {
      await AppPreferences.saveSession(
        accessToken: accessToken,
        refreshToken: refreshToken,
        userId: userId,
      );
    } catch (e, stackTrace) {
      debugPrint(
        'SESSION SAVE ERROR => $e\n$stackTrace',
      );
      rethrow;
    }
  }

  Future<void> initializeUserSession() async {
    try {
      // await sl<ChatSocketCubit>().connect();
      // await NotificationService.instance.initialize();
    } catch (e, stackTrace) {
      debugPrint(
        'SESSION INITIALIZATION ERROR => $e\n$stackTrace',
      );
    }
  }

  Future<void> clearUserSession() async {
    try {
      // await sl<NotificationRepository>().removeFcmToken();
    } catch (e, stackTrace) {
      debugPrint(
        'FCM TOKEN REMOVE ERROR => $e\n$stackTrace',
      );
    }

    try {
      // sl<ChatSocketService>().disconnect();
    } catch (_) {}

    try {
      // sl<BookmarksCubit>().reset();
    } catch (_) {}

    try {
      // sl<MainNavigationCubit>().reset();
    } catch (_) {}

    try {
      // sl<RegistrationBloc>().clearRegistrationSelection();
    } catch (_) {}

    try {
      // sl<SessionManager>().resetHandlingFlag();
    } catch (_) {}

    try {
      await AppPreferences.clearSession();
    } catch (e, stackTrace) {
      debugPrint(
        'SESSION CLEAR ERROR => $e\n$stackTrace',
      );
      rethrow;
    }
  }
}
// await sl<SessionService>().initializeUserSession();  to initialize call like this 
// await sl<SessionService>().clearUserSession(); to clear data after logout call like this 