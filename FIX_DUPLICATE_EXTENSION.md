# Fix: Duplicate PushNotification Extension Error

## Problem
When launching XCUITests, you get the error:
```
Underlying Error: An app extension with identifier xxx.PushNotification is already installed as part of the bundle with identifier xxx
```

## Root Cause
This error typically occurs when:
1. Your app has **Push Notifications** capability enabled in Xcode
2. Xcode automatically creates a notification service extension
3. The extension is being embedded/loaded twice during test execution

## Solution Steps

### Step 1: Clean Build Folder
Run the provided clean script:
```bash
./clean_build.sh
```

Or manually in Xcode:
- Product → Clean Build Folder (Shift + Cmd + K)
- Or delete `~/Library/Developer/Xcode/DerivedData` folder

### Step 2: Check Push Notifications Capability
1. Open your project in Xcode
2. Select the **number1** target
3. Go to **Signing & Capabilities** tab
4. Look for **Push Notifications** capability

### Step 3: Fix Options

#### Option A: If Push Notifications is NOT needed
1. Click the **-** button next to Push Notifications capability to remove it
2. Clean build folder again
3. Rebuild and run tests

#### Option B: If Push Notifications IS needed
1. Check if there are duplicate extension targets:
   - In Project Navigator, look for any `PushNotification` or `NotificationService` extension targets
   - If duplicates exist, remove the extra ones
2. Check Build Phases:
   - Select the **number1** app target
   - Go to **Build Phases** tab
   - Look for **Embed App Extensions** phase
   - If the extension appears twice, remove the duplicate
3. Clean build folder and rebuild

### Step 4: Verify Fix
1. Clean build folder
2. Build the project (Cmd + B)
3. Run XCUITests (Cmd + U)

## Additional Notes

- The build settings have been updated to prevent extension embedding issues in test targets
- If the issue persists, try removing and re-adding the Push Notifications capability
- Ensure your bundle identifiers are correct and don't conflict

## Build Settings Changed
- Added `ALWAYS_EMBED_SWIFT_STANDARD_LIBRARIES = NO` to UITests target (Debug & Release)
- This prevents unnecessary library embeddings that can cause conflicts
