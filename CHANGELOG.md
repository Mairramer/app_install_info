## 0.1.0

* Initial release of `app_install_info`.
* Synchronous `AppInstallInfo.get()` powered by Pigeon Native Interop (FFI on iOS/macOS, JNI on Android).
* Exposes `installDate`, `lastUpdateDate`, `installSource`, `installerPackageName`, and convenience helpers (`installAge`, `hasBeenUpdated`, `isFromOfficialStore`, `isTestFlight`, `isSideloaded`).
* Includes Swift Package Manager (SPM), CocoaPods, and Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) support.
