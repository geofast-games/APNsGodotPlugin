# APNsGodotPlugin

iOS Push Notification plugin for Godot 4.x using SwiftGodot and Apple Push Notification service (APNs).

## Features

- ✅ Native APNs integration (no Firebase FCM needed)
- ✅ SwiftGodot-based (modern GDExtension architecture)
- ✅ Async signal-based communication with GDScript
- ✅ Token caching via UserDefaults
- ✅ Permission request handling
- ✅ Notification received callbacks

## Requirements

- iOS 17.0+
- Xcode 16.4+
- Godot 4.x
- Swift 6.1+
- Physical iOS device (push notifications don't work on simulator)

## Architecture

```
┌─────────────────┐
│   GDScript      │
│  (SimpleFCM.gd) │
└────────┬────────┘
         │ Signals & Callables
         ↓
┌─────────────────┐
│  APNsPlugin.swift│
│  (@Godot class) │
└────────┬────────┘
         │
         ↓
┌─────────────────────────┐
│ UserNotifications       │
│ (iOS Native Framework)  │
└─────────────────────────┘
```

## Signals (Swift → GDScript)

| Swift Signal | GDScript Signal | Payload | Description |
|-------------|-----------------|---------|-------------|
| `apnsTokenReceived` | `apns_token_received` | `String` | APNs device token received |
| `permissionStatusChanged` | `permission_status_changed` | `Bool` | Permission granted/denied |
| `notificationReceived` | `notification_received` | `String` | Notification JSON payload |

## Callable Methods (GDScript → Swift)

| Method | Returns | Description |
|--------|---------|-------------|
| `request_notification_permission()` | `bool` | Request push notification permissions |
| `check_permission_status()` | `void` | Check current permission (async via signal) |
| `register_for_remote_notifications()` | `void` | Register for APNs |
| `get_device_token()` | `String` | Get cached device token (sync) |
| `has_device_token()` | `bool` | Check if token is available |

## Usage in GDScript

```gdscript
extends Node

var apns_plugin: APNsPlugin

func _ready():
    # Create plugin instance
    apns_plugin = APNsPlugin.new()

    # Connect to signals (note: snake_case conversion)
    apns_plugin.apns_token_received.connect(_on_token_received)
    apns_plugin.permission_status_changed.connect(_on_permission_changed)
    apns_plugin.notification_received.connect(_on_notification_received)

    # Request permissions
    apns_plugin.request_notification_permission()

func _on_token_received(token: String):
    print("APNs Token: ", token)
    # Store in Nakama or your backend
    store_token_in_backend(token, "iOS")

func _on_permission_changed(granted: bool):
    print("Permission granted: ", granted)
    if granted:
        apns_plugin.register_for_remote_notifications()

func _on_notification_received(json_payload: String):
    print("Notification: ", json_payload)
    var data = JSON.parse_string(json_payload)
    # Handle notification data

func store_token_in_backend(token: String, platform: String):
    # Your backend integration here
    pass
```

## Building

```bash
# Build for iOS device (debug)
./build.sh debug ios

# Build for release
./build.sh release ios

# Frameworks will be at:
# Debug:   .build/arm64-apple-ios/Build/Products/Debug-iphoneos/APNsGodotPlugin.framework
# Release: .build/arm64-apple-ios/Build/Products/Release-iphoneos/APNsGodotPlugin.framework
```

**Note:** This uses `xcodebuild` for proper cross-compilation. The `swift build` command has known issues with iOS cross-compilation.

## Integration with Godot Project

See [Integration Guide](INTEGRATION.md) for step-by-step instructions on:
1. Copying frameworks to Godot project
2. Creating .gdextension configuration
3. Updating export settings
4. AppDelegate integration

## Implementation Status

- ✅ Day 1: Swift Package setup complete
- ✅ Day 2: APNsPlugin implementation complete
- ✅ Day 3: Godot integration complete
- ✅ Refactor: Aligned with SwiftGodotIosPlugins production pattern
  - Modern `#initSwiftExtension` macro
  - Dual initializer pattern
  - xcodebuild-based compilation
  - Separate debug/release frameworks
  - Pinned SwiftGodot dependency
- ⏳ Day 4: Device testing (pending)
- ⏳ Day 5: Backend integration (pending)

## License

Created for Geofast: Battle of Nations
