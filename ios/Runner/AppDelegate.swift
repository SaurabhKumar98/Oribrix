import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Required before any GoogleMap view. Without this, iOS kills the app
    // the moment Track Order builds the map.
    GMSServices.provideAPIKey("AIzaSyBNUuegACgk4lU5iqEQFj_zaPdYGYAm26k")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}