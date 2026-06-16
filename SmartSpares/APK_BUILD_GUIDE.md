# SmartSpares Hub - Building Android APK

This guide provides step-by-step instructions to build a production-ready Android APK for SmartSpares Hub.

## Prerequisites

1. **Flutter SDK**: Ensure Flutter is installed and in your PATH
2. **Android Studio**: Install Android Studio and Android SDK
3. **Java Development Kit (JDK)**: Ensure JDK is installed (comes with Android Studio)
4. **Gradle**: Bundled with Android Studio

## Pre-Build Steps

### 1. Update Build Configuration

Navigate to `android/app/build.gradle` and ensure you have:

```gradle
android {
    compileSdkVersion 33

    defaultConfig {
        applicationId "com.smartspares.hub"
        minSdkVersion 21
        targetSdkVersion 33
        versionCode 1
        versionName "1.0.0"
    }
}
```

### 2. Update AndroidManifest.xml

Ensure `android/app/src/main/AndroidManifest.xml` has:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.smartspares.hub">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <application>
        <!-- Activities configured by Flutter -->
    </application>
</manifest>
```

### 3. Configure Network Security

Create `android/app/src/main/res/xml/network_security_config.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="true">localhost</domain>
        <domain includeSubdomains="true">127.0.0.1</domain>
    </domain-config>
    <domain-config cleartextTrafficPermitted="false">
        <domain includeSubdomains="true">example.com</domain>
    </domain-config>
</network-security-config>
```

Then reference it in `AndroidManifest.xml`:

```xml
<application
    android:networkSecurityConfig="@xml/network_security_config">
</application>
```

## Building the APK

### Option 1: Debug APK (for testing)

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Option 2: Release APK (for production/distribution)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Option 3: App Bundle (for Google Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Post-Build Steps

### 1. Signing the APK (for production)

First, create a keystore:

```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties`:

```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=upload
storeFile=../key.jks
```

### 2. Installing on Device/Emulator

```bash
flutter install --release
```

Or directly with adb:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Running on Android Device

### Prerequisites:
1. Connect Android device via USB
2. Enable Developer Mode (tap Build Number 7 times in Settings)
3. Enable USB Debugging

### Run:
```bash
flutter run -d <device_id>
```

Or use the APK directly:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Critical Configuration for Backend Connection

When building for production devices, update the base URL in `lib/providers/inventory_provider.dart`:

```dart
// For local network:
static const String baseUrl = 'http://192.168.x.x:3000/api';

// For cloud backend:
static const String baseUrl = 'https://your-api-domain.com/api';
```

## Troubleshooting

### "Flutter command not found"
Ensure Flutter is in your PATH and the Flutter SDK is installed.

### "Android SDK not found"
Set `ANDROID_HOME` environment variable:
```bash
export ANDROID_HOME=~/Android/Sdk
```

### Build fails with "compileSdkVersion not set"
Update `android/app/build.gradle` with a valid `compileSdkVersion` (e.g., 33 or 34).

### APK too large
Build split APKs by architecture:
```bash
flutter build apk --target-platform android-arm64 --release
```

### App crashes on backend connection
- Verify backend is running on the configured IP/port
- Check network connectivity from the device
- Ensure cleartext traffic is permitted in `network_security_config.xml`

## Size Optimization

To reduce APK size:

```bash
flutter build apk --split-per-abi --release
```

This creates separate APKs for:
- `app-armeabi-v7a-release.apk` (~30-40 MB)
- `app-arm64-v8a-release.apk` (~35-45 MB)

## Distribution

### Google Play Store
1. Sign the APK (see "Signing the APK" section)
2. Create Google Play Developer Account
3. Upload the App Bundle (`.aab` format)
4. Submit for review

### Direct Distribution
Share the signed APK via QR code or direct download link.

## Additional Resources

- [Flutter Build Documentation](https://flutter.dev/docs/deployment/android)
- [Android App Bundle Guide](https://developer.android.com/guide/app-bundle)
- [Signing Your Applications](https://developer.android.com/studio/publish/app-signing)
