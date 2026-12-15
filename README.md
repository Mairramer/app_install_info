# app_install_info

A Flutter plugin to retrieve application installation metadata — **install date**, **last update date**, and **install source** (Google Play, App Store, TestFlight, sideload, etc.) — synchronously via **Pigeon Native Interop** (Dart FFI on iOS/macOS and JNI on Android).

## Features

- **Zero extra permissions** required on Android, iOS, or macOS.
- **Synchronous API** powered by Pigeon Native Interop (works on both the root isolate and background isolates).
- **Swift Package Manager (SPM)** and **CocoaPods** support, with an Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) included.
- **Modern Android** support (`compileSdk 36`, AGP 9, API 30+ `getInstallSourceInfo` and API 33+ `PackageInfoFlags`).

## Usage

```dart
import 'package:app_install_info/app_install_info.dart';

final info = AppInstallInfo.get();

print(info.installDate);          // 2026-01-10 14:22:00.000
print(info.lastUpdateDate);       // 2026-12-01 09:15:00.000
print(info.installSource);        // InstallSource.googlePlay / .appStore / .testFlight / ...
print(info.installerPackageName); // e.g. 'com.android.vending' on Android, null on Apple platforms
print(info.installAge.inDays);    // Days since first install
print(info.isFromOfficialStore);  // true for Play Store, App Store, or Mac App Store
print(info.hasBeenUpdated);       // true if lastUpdateDate > installDate
```

## How It Works

| Field | Android | iOS / macOS |
| :--- | :--- | :--- |
| `installDate` | `PackageInfo.firstInstallTime` | Creation date of `.documentDirectory` (persists across updates) |
| `lastUpdateDate` | `PackageInfo.lastUpdateTime` | Creation/modification date of `Bundle.main.bundleURL` |
| `installSource` | `PackageManager.getInstallSourceInfo` (API 30+) / `getInstallerPackageName` | `Bundle.main.appStoreReceiptURL` + simulator check |

## Testing

You can mock `AppInstallInfoPlatform.instance` in unit tests:

```dart
class FakeInstallInfoPlatform extends AppInstallInfoPlatform
    with MockPlatformInterfaceMixin {
  @override
  AppInstallInfo getInstallInfo() => AppInstallInfo(
        installDate: DateTime(2026, 1, 1),
        lastUpdateDate: DateTime(2026, 6, 1),
        installSource: InstallSource.googlePlay,
        installerPackageName: 'com.android.vending',
      );
}
```
