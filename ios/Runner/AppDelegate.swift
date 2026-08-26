import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    // TODO: add google maps api key
    GMSServices.provideAPIKey("AIzaSyBephDXspO86J4POffI0-bA2qr5I9u3tMI")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
