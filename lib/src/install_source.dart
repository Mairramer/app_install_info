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

  /// Installed from F-Droid (Android).
  fDroid,

  /// Installed from Xiaomi GetApps (Android).
  xiaomiGetApps,

  /// Installed from OPPO / OnePlus App Market (Android).
  oppoAppMarket,

  /// Installed from Vivo App Store (Android).
  vivoAppStore,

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
  bool get isOfficialStore => this == googlePlay || this == appStore || this == macAppStore;

  /// Whether the app was installed from a recognized third-party /
  /// alternative app store (Android).
  bool get isAlternativeStore =>
      this == amazonAppStore ||
      this == galaxyStore ||
      this == huaweiAppGallery ||
      this == fDroid ||
      this == xiaomiGetApps ||
      this == oppoAppMarket ||
      this == vivoAppStore;
}

/// High-level source category reported by Android's
/// `InstallSourceInfo.packageSource` (API 33+).
enum PackageSource {
  /// The source was not specified by the installer.
  unspecified,

  /// Installed from a source other than the standard categories.
  other,

  /// Installed from an app store.
  store,

  /// Installed from a local file on the device.
  localFile,

  /// Installed from a downloaded file (for example, via a browser).
  downloadedFile,
}
