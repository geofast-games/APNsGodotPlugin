import SwiftGodot
import UserNotifications
import UIKit

/// APNsPlugin - iOS Push Notification plugin for Godot using SwiftGodot
/// Provides APNs (Apple Push Notification service) integration with GDScript
@Godot
class APNsPlugin: Object {

    // MARK: - Signals (Async Communication to GDScript)

    /// Emitted when APNs device token is received
    /// GDScript receives as "apns_token_received" (snake_case)
    @Signal
    var apnsTokenReceived: SignalWithArguments<String>

    /// Emitted when notification permission status changes
    /// GDScript receives as "permission_status_changed" (snake_case)
    @Signal
    var permissionStatusChanged: SignalWithArguments<Bool>

    /// Emitted when a notification is received while app is open
    /// GDScript receives as "notification_received" (snake_case)
    @Signal
    var notificationReceived: SignalWithArguments<String>

    // MARK: - Properties

    nonisolated(unsafe) private var cachedToken: String = ""
    private let userDefaultsTokenKey = "apns_device_token"

    // MARK: - Initialization

    /// Standard initialization (called when instantiated from GDScript)
    required init() {
        super.init()
        print("[APNsPlugin] Initializing iOS push notification plugin")

        // Load cached token from UserDefaults if available
        if let savedToken = UserDefaults.standard.string(forKey: userDefaultsTokenKey) {
            cachedToken = savedToken
            print("[APNsPlugin] Loaded cached token: \(savedToken.prefix(20))...")
        }

        // Set up notification center delegate (if app delegate allows)
        setupNotificationDelegate()
    }

    /// Native handle initialization (required for GDExtension lifecycle)
    required init(nativeHandle: UnsafeRawPointer) {
        super.init(nativeHandle: nativeHandle)
        print("[APNsPlugin] Initializing from native handle")

        // Load cached token from UserDefaults if available
        if let savedToken = UserDefaults.standard.string(forKey: userDefaultsTokenKey) {
            cachedToken = savedToken
            print("[APNsPlugin] Loaded cached token: \(savedToken.prefix(20))...")
        }

        // Set up notification center delegate (if app delegate allows)
        setupNotificationDelegate()
    }

    // MARK: - Callable Methods (GDScript → Swift)
    // Note: Using snake_case for GDScript convention compatibility

    /// Request notification permissions from the user
    /// Returns true if request was initiated successfully
    @Callable
    func request_notification_permission() -> Bool {
        print("[APNsPlugin] Requesting notification permissions...")

        let center = UNUserNotificationCenter.current()
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]

        center.requestAuthorization(options: options) { [weak self] granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("[APNsPlugin] Permission request error: \(error.localizedDescription)")
                    self?.permissionStatusChanged.emit(false)
                    return
                }

                print("[APNsPlugin] Permission granted: \(granted)")
                self?.permissionStatusChanged.emit(granted)

                if granted {
                    // Register for remote notifications
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }

        return true
    }

    /// Check current notification permission status
    /// Calls back asynchronously via permissionStatusChanged signal
    @Callable
    func check_permission_status() {
        print("[APNsPlugin] Checking permission status...")

        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                let isAuthorized = settings.authorizationStatus == .authorized
                print("[APNsPlugin] Permission status: \(settings.authorizationStatus.rawValue)")
                self?.permissionStatusChanged.emit(isAuthorized)
            }
        }
    }

    /// Register for remote notifications
    /// Triggers iOS to request APNs token from Apple servers
    @Callable
    func register_for_remote_notifications() {
        print("[APNsPlugin] Registering for remote notifications...")
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }

    /// Get cached APNs device token (synchronous)
    /// Returns empty string if no token available yet
    @Callable
    func get_device_token() -> String {
        print("[APNsPlugin] Getting cached device token: \(cachedToken.isEmpty ? "empty" : "available")")
        return cachedToken
    }

    /// Check if a device token is available
    @Callable
    func has_device_token() -> Bool {
        return !cachedToken.isEmpty
    }

    // MARK: - Token Management (Called from AppDelegate)

    /// Store APNs device token (called from AppDelegate when token received)
    /// This method should be called from your app's AppDelegate
    func storeDeviceToken(_ token: String) {
        print("[APNsPlugin] Storing device token: \(token.prefix(20))...")

        cachedToken = token

        // Persist to UserDefaults
        UserDefaults.standard.set(token, forKey: userDefaultsTokenKey)
        UserDefaults.standard.synchronize()

        // Emit signal to GDScript
        apnsTokenReceived.emit(token)
    }

    /// Handle token registration failure (called from AppDelegate)
    func handleTokenError(_ error: Error) {
        print("[APNsPlugin] Token registration failed: \(error.localizedDescription)")
        // Emit empty token to signal failure
        apnsTokenReceived.emit("")
    }

    // MARK: - Notification Handling

    private func setupNotificationDelegate() {
        // Note: Full delegate setup requires app delegate integration
        // This is a placeholder for when the plugin is integrated into a Godot app
        print("[APNsPlugin] Notification delegate setup (requires AppDelegate integration)")
    }

    /// Handle notification received while app is in foreground
    func handleNotificationReceived(_ userInfo: [AnyHashable: Any]) {
        print("[APNsPlugin] Notification received: \(userInfo)")

        // Convert notification payload to JSON string
        if let jsonData = try? JSONSerialization.data(withJSONObject: userInfo, options: []),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            notificationReceived.emit(jsonString)
        } else {
            notificationReceived.emit("{}")
        }
    }
}

// MARK: - Plugin Registration

/// Initialize the plugin using modern SwiftGodot macro
/// Entry symbol: "apnsplugin" (must match .gdextension configuration)
#initSwiftExtension(
    cdecl: "apnsplugin",
    types: [APNsPlugin.self]
)
