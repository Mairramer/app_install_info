## 0.3.0

* Added Android emulator detection (`InstallSource.emulator`) when running sideloaded on an emulator.
* Added Android debug build detection (`InstallSource.debug` via `ApplicationInfo.FLAG_DEBUGGABLE`) when running outside a store on a physical device.
* Added Apple provisioning profile inspection (`embedded.mobileprovision`) on iOS/macOS to detect `InstallSource.adHoc`, `InstallSource.enterprise`, and `InstallSource.debug`, with a testable `parseMobileProvision(data:)` helper.
* Added `InstallSource.isVirtualDevice`, `AppInstallInfo.isVirtualDevice`, and `AppInstallInfo.isDebug`.

## 0.2.0

* Expanded Android `InstallSourceInfo` metadata with `initiatingPackageName`, `originatingPackageName` (API 30+), `packageSource` (API 33+), and `updateOwnerPackageName` (API 34+).
* Added `InstallSource` entries for `fDroid`, `xiaomiGetApps`, `oppoAppMarket`, and `vivoAppStore`, and mapped system package installers (`com.android.packageinstaller`, `com.google.android.packageinstaller`) to `InstallSource.sideloaded`.
* Added `PackageSource` enum exported from `app_install_info.dart`.
* Added `AppInstallInfo` helpers: `timeSinceLastUpdate`, `isInstalledForAtLeast`, `isUpdatedWithin`, `isFromAlternativeStore`, `toJson`, and `AppInstallInfo.fromJson`.
* Added a 5-second tolerance to `hasBeenUpdated` to avoid false positives on fresh iOS/macOS installs.

## 0.1.0

* Initial release of `app_install_info`.
* Synchronous `AppInstallInfo.get()` powered by Pigeon Native Interop (FFI on iOS/macOS, JNI on Android).
* Exposes `installDate`, `lastUpdateDate`, `installSource`, `installerPackageName`, and convenience helpers (`installAge`, `hasBeenUpdated`, `isFromOfficialStore`, `isTestFlight`, `isSideloaded`).
* Includes Swift Package Manager (SPM), CocoaPods, and Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) support.
