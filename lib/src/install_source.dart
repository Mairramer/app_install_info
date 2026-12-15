/// The store or mechanism from which the application was installed.
enum InstallSource {
  /// Installed from Google Play Store (Android).
  googlePlay,

  /// Installed from Amazon Appstore (Android).
  amazonAppStore,

  /// Installed from Samsung Galaxy Store (Android).
  galaxyStore,

  /// Installed from Huawei AppGallery (Android).
  huaweiAppGallery,

  /// Installed from the Apple App Store (iOS).
  appStore,

  /// Installed from the Mac App Store (macOS).
  macAppStore,

  /// Installed via Apple TestFlight (iOS / macOS).
  testFlight,

  /// Installed directly outside an official store (e.g. APK sideload,
  /// Xcode debug build, ad-hoc, enterprise, or direct macOS distribution).
  sideloaded,

  /// Running inside an iOS Simulator.
  simulator,

  /// Installed from an unrecognized installer package or unknown source.
  unknown;

  /// Whether the app was installed from an official first-party store
  /// ([googlePlay], [appStore], or [macAppStore]).
  bool get isOfficialStore =>
      this == googlePlay || this == appStore || this == macAppStore;
}

