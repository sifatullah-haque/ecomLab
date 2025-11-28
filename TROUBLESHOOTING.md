# Firestore Connection Error - Complete Fix Guide

## The Error: "Unable to establish connection on channel"

This is a **platform channel error** - meaning Flutter can't communicate with the native Android/iOS code.

## 🔥 CRITICAL FIXES (Try These First!)

### 1. **COMPLETELY UNINSTALL AND REINSTALL THE APP**

This is the #1 fix for this error:

```bash
# Stop the app completely
# Then uninstall it from your device/emulator
adb uninstall com.example.clothing

# Or manually uninstall from device

# Then rebuild and install fresh
cd /Volumes/Work/ecomProject/clothing
flutter clean
flutter pub get
flutter run
```

**DO NOT use hot reload or hot restart - you MUST do a full reinstall!**

### 2. **Verify Firestore is ACTUALLY Enabled**

1. Go to Firebase Console: https://console.firebase.google.com/
2. Select project: **ecomproject-e3e70**
3. Click **"Firestore Database"** in left sidebar
4. You should see the Firestore interface (not a "Create database" button)
5. If you see "Create database", click it and enable it

### 3. **Verify Internet Connection**

- Make sure your device/emulator has internet
- Test by opening a browser on the device
- For emulator: Make sure it's not in airplane mode

### 4. **Check Android Permissions**

Verify `android/app/src/main/AndroidManifest.xml` has:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

### 5. **Verify google-services.json is Correct**

Check that `android/app/google-services.json` exists and has your project ID:
- Project ID should be: `ecomproject-e3e70`

### 6. **Try Test Mode Rules Temporarily**

In Firebase Console > Firestore > Rules, use this temporarily:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

This allows any authenticated user to read/write. **ONLY FOR TESTING!**

### 7. **Check Firebase Project Status**

1. Go to Firebase Console
2. Check if there are any warnings or errors
3. Make sure billing is not required (Firestore free tier should work)

### 8. **Rebuild from Scratch**

```bash
cd /Volumes/Work/ecomProject/clothing

# Clean everything
flutter clean
rm -rf build/
rm -rf .dart_tool/

# Reinstall dependencies
flutter pub get

# Rebuild
flutter run
```

### 9. **Check Logs for More Details**

Look for these in your console:
- "Firebase initialized successfully" - should appear
- "Firestore settings initialized" - should appear
- Any other Firebase-related errors

### 10. **Verify You're Logged In**

The app requires authentication. Make sure:
1. You're logged in via the login page
2. Firebase Auth is working (try logging out and back in)

## Still Not Working?

### Check These:

1. **Firebase Project ID Match**: 
   - Check `firebase_options.dart` - projectId should be `ecomproject-e3e70`
   - Check `google-services.json` - project_id should match

2. **Android Build Configuration**:
   - `android/app/build.gradle.kts` should have `google-services` plugin
   - `android/build.gradle.kts` should have `google-services` plugin in plugins block

3. **Try a Different Device/Emulator**:
   - Sometimes the issue is device-specific
   - Try on a physical device if using emulator (or vice versa)

4. **Check Firebase Console for Errors**:
   - Go to Firebase Console > Project Settings
   - Check for any warnings or errors

## Nuclear Option: Reconfigure Firebase

If nothing works, reconfigure Firebase:

```bash
cd /Volumes/Work/ecomProject/clothing
export PATH="$PATH:$HOME/.pub-cache/bin"
flutterfire configure --project=ecomproject-e3e70 --yes
```

Then rebuild completely.

## Most Common Cause

**90% of the time, this is fixed by:**
1. Completely uninstalling the app
2. Running `flutter clean`
3. Rebuilding and installing fresh

The app MUST be completely removed and reinstalled - hot reload won't fix this!

