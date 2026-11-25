# IDE Cache Issue Fix

## Error Message:
```
The method '_AddressSearchField' isn't defined for the type 'BusinessAddressStepView'.
```

## Root Cause:
This is an **IDE language server cache issue**, NOT a code error.

## Verification That Code Is Correct:
```bash
cd /Users/macbook/Documents/GitHub/quickliapp/quickli-vendor
flutter analyze lib/app/modules/auth/views/business_address_step_view.dart
# Result: ✅ No errors found
```

The widget exists at line 414 and is used correctly at line 80.

---

## Solution Options:

### Option 1: Quick Restart (30 seconds)
```bash
# Stop your running app
# Then run:
flutter clean
flutter pub get
flutter run
```

### Option 2: IDE Restart

**VS Code:**
1. Press `Cmd+Shift+P` (Mac) or `Ctrl+Shift+P` (Windows/Linux)
2. Type "Developer: Reload Window"
3. Press Enter

**Android Studio / IntelliJ:**
1. `File` → `Invalidate Caches`
2. Check "Clear file system cache and Local History"
3. Click "Invalidate and Restart"

### Option 3: Full Clean (Most Thorough)
```bash
cd /Users/macbook/Documents/GitHub/quickliapp/quickli-vendor

# Remove all build artifacts
flutter clean
rm -rf .dart_tool/
rm -rf build/
rm -rf ios/Pods/
rm -rf .flutter-plugins
rm -rf .flutter-plugins-dependencies

# Reinstall dependencies
flutter pub get
cd ios && pod install && cd ..

# Run the app
flutter run
```

---

## Why This Happens:

The IDE's Dart Language Server maintains an in-memory index of your code. After large refactors or package changes, this index can become stale. The Dart analyzer (command-line) and compiler work fine, but the IDE shows false errors.

## Prevention:

After making major changes:
1. Use hot restart (not just hot reload)
2. Close and reopen files if errors persist
3. Restart IDE if the issue continues

---

## Verification:

After applying any fix, you should see:
- ✅ No red squiggles in `business_address_step_view.dart`
- ✅ Autocomplete works for `_AddressSearchField`
- ✅ App compiles and runs without errors

The address search page will work perfectly once the IDE cache is cleared!
