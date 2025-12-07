# Fix: Duplicate PushNotification Extension Error

## Problem
When running XCUITests, you get:
```
Underlying Error: An app extension with identifier xxx.PushNotification 
is already installed as part of the bundle with identifier xxx
```

## Root Cause
This error occurs when:
- Previous build artifacts contain cached extension data
- The simulator has an old version of your app installed
- Derived data is corrupted

## Solution

### Option 1: Automated Script (Recommended)
Run the cleanup script from your terminal:

```bash
cd /path/to/workspace
chmod +x fix_duplicate_extension_error.sh
./fix_duplicate_extension_error.sh
```

### Option 2: Manual Steps

#### Step 1: Clean Build in Xcode
1. Open `number1.xcodeproj` in Xcode
2. Press `⇧⌘K` (Shift + Command + K)
3. Or: Menu → Product → Clean Build Folder

#### Step 2: Delete Derived Data
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/number1-*
```

Or in Xcode:
1. Go to Xcode → Settings → Locations
2. Click the arrow next to Derived Data path
3. Delete all `number1-*` folders

#### Step 3: Reset Simulator
```bash
# Stop all simulators
killall Simulator
xcrun simctl shutdown all

# Erase all simulators (removes all apps)
xcrun simctl erase all
```

Or manually:
1. Open Simulator app
2. Menu → Device → Erase All Content and Settings

#### Step 4: Rebuild and Test
1. In Xcode, select your test scheme
2. Choose a simulator (e.g., iPhone 15)
3. Press `⌘U` to run tests
4. Or: Menu → Product → Test

### Option 3: Quick Fix (If in a hurry)
```bash
# Just delete the app from simulator
xcrun simctl uninstall booted com.akr.akr1.number1

# Then rebuild in Xcode
```

## Prevention

To avoid this issue in the future:

1. **Regular cleaning**: Periodically clean your build folder
2. **Use different simulators**: Test on multiple simulator configurations
3. **Reset simulator**: If you change bundle identifiers or add/remove extensions

## Verification

After applying the fix, verify:
1. ✅ No build errors
2. ✅ XCUITests launch successfully
3. ✅ No "duplicate extension" errors

## Still Having Issues?

If the error persists:

### Check for duplicate targets
```bash
grep -r "PRODUCT_BUNDLE_IDENTIFIER" number1.xcodeproj/project.pbxproj
```

Expected output (should show 3 unique identifiers):
- `com.akr.akr1.number1` (main app)
- `com.akr.akr1.number1Tests` (unit tests)
- `com.akr.akr1.number1UITests` (UI tests)

### Restart Xcode
Sometimes Xcode itself needs a restart:
```bash
killall Xcode
open number1.xcodeproj
```

### Restart your Mac
If all else fails, a full restart can clear stubborn cached data.

## Additional Resources

- [Apple Developer: Testing Your Apps](https://developer.apple.com/documentation/xctest)
- [Simulator Command Line Tools](https://developer.apple.com/library/archive/documentation/IDEs/Conceptual/iOS_Simulator_Guide/InteractingwiththeiOSSimulator/InteractingwiththeiOSSimulator.html)
