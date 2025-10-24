#!/bin/bash

# Build script for APNsGodotPlugin
# Based on SwiftGodotIosPlugins production pattern

set -e  # Exit on error

# Configuration
CONFIGURATION="${1:-debug}"  # debug or release
PLATFORM="${2:-ios}"          # ios or macos (future)
SCHEME="APNsGodotPlugin"

# Paths
BUILD_PATH_IOS=".build/arm64-apple-ios"
BUILD_PATH_SIMULATOR=".build/x86_64-apple-ios-simulator"

echo "🔨 Building $SCHEME for $PLATFORM ($CONFIGURATION)..."

# Function to build for a specific destination
build_for_destination() {
    local destination=$1
    local config=$2
    local build_path=$3

    echo "📱 Building for destination: $destination"

    xcodebuild \
        -scheme "$SCHEME" \
        -destination "$destination" \
        -derivedDataPath "$build_path" \
        -clonedSourcePackagesDirPath ".build" \
        -configuration "$config" \
        -skipPackagePluginValidation \
        -skipMacroValidation \
        -quiet
}

# Build based on platform
case $PLATFORM in
    ios)
        if [ "$CONFIGURATION" = "debug" ]; then
            CONFIG="Debug"
            FRAMEWORK_SUFFIX=".debug"
        else
            CONFIG="Release"
            FRAMEWORK_SUFFIX=""
        fi

        # Build for iOS device (arm64)
        build_for_destination "generic/platform=iOS" "$CONFIG" "$BUILD_PATH_IOS"

        echo ""
        echo "✅ Build complete!"
        echo ""
        echo "📦 Framework location:"
        echo "   $BUILD_PATH_IOS/Build/Products/$CONFIG-iphoneos/${SCHEME}.framework"
        echo ""
        echo "📋 To copy to Godot project:"
        echo "   cp -r $BUILD_PATH_IOS/Build/Products/$CONFIG-iphoneos/${SCHEME}.framework \\"
        echo "         path/to/godot/project/ios/plugins/APNsPlugin/${SCHEME}${FRAMEWORK_SUFFIX}.framework"
        ;;

    simulator)
        # Build for iOS simulator (x86_64/arm64)
        if [ "$CONFIGURATION" = "debug" ]; then
            CONFIG="Debug"
        else
            CONFIG="Release"
        fi

        build_for_destination "generic/platform=iOS Simulator" "$CONFIG" "$BUILD_PATH_SIMULATOR"

        echo ""
        echo "✅ Build complete!"
        echo ""
        echo "📦 Framework location:"
        echo "   $BUILD_PATH_SIMULATOR/Build/Products/$CONFIG-iphonesimulator/${SCHEME}.framework"
        ;;

    *)
        echo "❌ Unknown platform: $PLATFORM"
        echo "Usage: ./build.sh [debug|release] [ios|simulator]"
        exit 1
        ;;
esac

echo ""
echo "💡 For release builds, use: ./build.sh release ios"
