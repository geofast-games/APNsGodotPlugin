import UIKit
import UserNotifications

/// AppDelegate Extension for APNs Integration
///
/// This file provides the glue code needed to integrate APNsPlugin with your
/// Godot iOS app's AppDelegate.
///
/// INTEGRATION INSTRUCTIONS:
/// Add these methods to your Godot app's AppDelegate (in Xcode after export)

/*

 // MARK: - APNs Integration (Add to your AppDelegate)

 // 1. Add this property to store the plugin reference
 var apnsPlugin: APNsPlugin?

 // 2. Call this in application(_:didFinishLaunchingWithOptions:)
 func setupAPNsPlugin() {
     // The plugin will be accessible from GDScript as a singleton
     // Store reference to handle delegate callbacks
     // apnsPlugin = APNsPlugin() // Plugin is instantiated by Godot
 }

 // 3. Add this method to receive device token
 func application(
     _ application: UIApplication,
     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
 ) {
     // Convert token to hex string
     let tokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
     print("[AppDelegate] APNs token received: \(tokenString.prefix(20))...")

     // Find and notify the plugin
     // Note: In production, you'll need to get the plugin instance from Godot
     // This is just示example code showing the pattern

     // Store in UserDefaults so plugin can access it
     UserDefaults.standard.set(tokenString, forKey: "apns_device_token")
     UserDefaults.standard.synchronize()

     // If you have plugin reference:
     // apnsPlugin?.storeDeviceToken(tokenString)
 }

 // 4. Add this method to handle registration failure
 func application(
     _ application: UIApplication,
     didFailToRegisterForRemoteNotificationsWithError error: Error
 ) {
     print("[AppDelegate] Failed to register for remote notifications: \(error.localizedDescription)")

     // If you have plugin reference:
     // apnsPlugin?.handleTokenError(error)
 }

 // 5. Add this method to handle notifications when app is in foreground
 func userNotificationCenter(
     _ center: UNUserNotificationCenter,
     willPresent notification: UNNotification,
     withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
 ) {
     let userInfo = notification.request.content.userInfo
     print("[AppDelegate] Received notification in foreground: \(userInfo)")

     // If you have plugin reference:
     // apnsPlugin?.handleNotificationReceived(userInfo)

     // Show notification even when app is in foreground
     completionHandler([.banner, .sound, .badge])
 }

 // 6. Add this method to handle notification taps
 func userNotificationCenter(
     _ center: UNUserNotificationCenter,
     didReceive response: UNNotificationResponse,
     withCompletionHandler completionHandler: @escaping () -> Void
 ) {
     let userInfo = response.notification.request.content.userInfo
     print("[AppDelegate] User tapped notification: \(userInfo)")

     // If you have plugin reference:
     // apnsPlugin?.handleNotificationReceived(userInfo)

     completionHandler()
 }

 */

/// Helper class for AppDelegate integration
/// This provides static methods that can be called from Objective-C AppDelegate
public class APNsAppDelegateHelper: NSObject {

    /// Convert APNs device token Data to hex string
    public static func tokenToString(_ deviceToken: Data) -> String {
        return deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
    }

    /// Store token in UserDefaults (accessible by plugin)
    public static func storeToken(_ tokenString: String) {
        UserDefaults.standard.set(tokenString, forKey: "apns_device_token")
        UserDefaults.standard.synchronize()
        print("[APNsHelper] Stored token in UserDefaults")
    }

    /// Retrieve token from UserDefaults
    public static func getStoredToken() -> String? {
        return UserDefaults.standard.string(forKey: "apns_device_token")
    }
}
