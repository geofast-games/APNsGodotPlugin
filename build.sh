#!/bin/bash

# Build script for APNsGodotPlugin
# Based on SwiftGodot tutorial pattern

set -e  # Exit on error

echo "🔨 Building APNsGodotPlugin for iOS..."

# Configuration
BUILD_CONFIG="debug"  # Change to "release" for production builds
PLATFORM="iOS"

# Build for iOS device (arm64)
echo "📱 Building for iOS (arm64)..."
swift build \
    -c $BUILD_CONFIG \
    --triple arm64-apple-ios

echo "✅ Build complete!"
echo ""
echo "📦 Framework location:"
echo "   .build/arm64-apple-ios/$BUILD_CONFIG/"
echo ""
echo "💡 To build for release, change BUILD_CONFIG=\"release\" in this script"
