import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static const String _info = 'APP_INFO';
  static const String _warning = 'APP_WARNING';
  static const String _error = 'APP_ERROR';
  static const String _debug = 'APP_DEBUG';

  static void info(String message) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: _info,
    );
  }

  static void warning(String message) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: _warning,
    );
  }

  static void debug(String message) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: _debug,
    );
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: _error,
      error: error,
      stackTrace: stackTrace,
    );
  }
}