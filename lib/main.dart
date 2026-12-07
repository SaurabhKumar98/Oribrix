import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:housizy/app.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_router.dart';
import 'package:housizy/core/services/notifications/firebase_messaging_service.dart';
import 'package:housizy/core/services/notifications/notification_navigation.dart';
import 'package:housizy/core/services/notifications/notification_service.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:flutter/foundation.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  await _configureAndroidMaps();
  await AppPreferences.init();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(
    FirebaseMessagingService.backgroundHandler,
  );
  await NotificationService.instance.initialize();
  await FirebaseMessagingService.instance.initialize();
  await setupServiceLocator();
  NotificationNavigation.instance.initialize(router: AppRouter.router);
  await FirebaseMessagingService.instance.handleInitialMessage();
  await NotificationService.instance.handleAppLaunchDetails();
  runApp(const HousizyApp());
}


Future<void> _configureAndroidMaps() async {
  if (defaultTargetPlatform != TargetPlatform.android) return;

  final GoogleMapsFlutterPlatform current = GoogleMapsFlutterPlatform.instance;
  final GoogleMapsFlutterAndroid maps = current is GoogleMapsFlutterAndroid
      ? current
      : GoogleMapsFlutterAndroid();
  GoogleMapsFlutterPlatform.instance = maps;
  maps.useAndroidViewSurface = true;
  try {
    final AndroidMapRenderer renderer = await maps.initializeWithRenderer(
      AndroidMapRenderer.latest,
    );
    debugPrint('🗺️ [MAPS] renderer=$renderer');
  } on PlatformException catch (error) {
    debugPrint('🗺️ [MAPS] renderer init skipped: ${error.message}');
  }
  try {
    await maps.warmup();
  } catch (error) {
    debugPrint('🗺️ [MAPS] warmup skipped: $error');
  }
}