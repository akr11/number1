#!/bin/bash

# Fix for: "An app extension with identifier xxx.PushNotification is already 
# installed as part of the bundle with identifier xxx"

set -e

echo "🧹 Fixing duplicate extension error..."
echo ""

# Navigate to project directory
cd "$(dirname "$0")"

# Step 1: Clean Xcode build
echo "1️⃣  Cleaning Xcode build..."
xcodebuild clean -project number1.xcodeproj -scheme number1 -alltargets

# Step 2: Remove derived data
echo ""
echo "2️⃣  Removing derived data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/number1-*
rm -rf ~/Library/Developer/Xcode/DerivedData/*number1*

# Step 3: Kill simulator processes
echo ""
echo "3️⃣  Stopping all simulators..."
killall "Simulator" 2>/dev/null || true
xcrun simctl shutdown all 2>/dev/null || true

# Step 4: Erase all simulators (this removes all installed apps)
echo ""
echo "4️⃣  Erasing all simulators (removes all apps)..."
xcrun simctl erase all

# Step 5: Clean build folder
echo ""
echo "5️⃣  Cleaning build folder..."
rm -rf build/
rm -rf .build/

# Step 6: Clean package cache
echo ""
echo "6️⃣  Cleaning Swift package cache..."
rm -rf .swiftpm/
rm -rf ~/Library/Caches/org.swift.swiftpm/

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "Next steps:"
echo "  1. Open number1.xcodeproj in Xcode"
echo "  2. Product → Clean Build Folder (⇧⌘K)"
echo "  3. Select your simulator/device"
echo "  4. Build and run your tests"
echo ""
