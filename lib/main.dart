import 'package:flutter/material.dart';
import 'package:housizy/app.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/storage/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.init();
  await setupServiceLocator();
  //  final bool isLoggedIn = await AppPreferences.isUserLoggedIn();
  runApp(const HousizyApp());
}
