import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:housizy/app.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/services/notifications/firebase_messaging_service.dart';
import 'package:housizy/core/services/notifications/notification_service.dart';
import 'package:housizy/core/storage/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.init();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(
    FirebaseMessagingService.backgroundHandler,
  );
  await FirebaseMessagingService.instance.initialize();
  await NotificationService.instance.initialize();
  await setupServiceLocator();
  //  final bool isLoggedIn = await AppPreferences.isUserLoggedIn();
  runApp(const HousizyApp());
}
