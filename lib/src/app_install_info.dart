import 'package:meta/meta.dart';

import '../app_install_info_platform_interface.dart';
import 'install_source.dart';

/// Exception thrown when installation metadata cannot be retrieved from the
/// host platform.
class AppInstallInfoException implements Exception {
  /// Creates an [AppInstallInfoException] with a machine-readable [code] and
  /// optional [message] / [details].
  const AppInstallInfoException({
    required this.code,
    this.message,
    this.details,
  });

  /// Error code reported by the host platform or plugin.
  final String code;

  /// Human-readable description of the failure.
  final String? message;

  /// Optional platform-specific details.
  final Object? details;

  @override
  String toString() =>
      'AppInstallInfoException(code: $code, message: $message, details: $details)';
}

/// Installation metadata for the running application.
///
/// Retrieve the current app's installation info synchronously via Pigeon
/// native interop (FFI on iOS/macOS, JNI on Android):
///
/// ```dart
/// final info = AppInstallInfo.get();
/// print(info.installDate);
/// print(info.lastUpdateDate);
/// print(info.installSource);
/// ```
@immutable
class AppInstallInfo {
  /// Creates an [AppInstallInfo] instance.
  const AppInstallInfo({
    required this.installDate,
    required this.lastUpdateDate,
    required this.installSource,
    this.installerPackageName,
  });

  /// Synchronously retrieves installation metadata from the host platform.
  ///
  /// Uses Pigeon native interop (Dart FFI on iOS/macOS and JNI on Android),
  /// allowing synchronous calls on both the root isolate and background
  /// isolates.
  ///
  /// Throws [AppInstallInfoException] if the host platform fails to provide
  /// the installation metadata.
  static AppInstallInfo get() => AppInstallInfoPlatform.instance.getInstallInfo();

  /// The date and time when the application was first installed.
  ///
  /// - **Android**: `PackageInfo.firstInstallTime`.
  /// - **iOS / macOS**: creation date of the application's Documents directory
  ///   (persists across app updates and resets on a clean reinstall).
  final DateTime installDate;

  /// The date and time when the application was last updated.
  ///
  /// - **Android**: `PackageInfo.lastUpdateTime`.
  /// - **iOS / macOS**: creation/modification date of `Bundle.main.bundleURL`.
  final DateTime lastUpdateDate;

  /// The detected store or installation channel.
  final InstallSource installSource;

  /// The raw installer package name reported by Android's `PackageManager`
  /// (for example, `com.android.vending` for Google Play).
  ///
  /// Always `null` on iOS and macOS, and may be `null` on Android when
  /// sideloaded.
  final String? installerPackageName;

  /// Elapsed time since [installDate] relative to [now] (defaults to
  /// `DateTime.now()`).
  Duration installAge([DateTime? now]) =>
      (now ?? DateTime.now()).difference(installDate);

  /// Whether the app has been updated after its initial installation.
  bool get hasBeenUpdated => lastUpdateDate.isAfter(installDate);

  /// Whether the app was installed from an official first-party store
  /// (Google Play, App Store, or Mac App Store).
  bool get isFromOfficialStore => installSource.isOfficialStore;

  /// Whether the app was installed via Apple TestFlight.
  bool get isTestFlight => installSource == InstallSource.testFlight;

  /// Whether the app was sideloaded outside an official store.
  bool get isSideloaded => installSource == InstallSource.sideloaded;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppInstallInfo &&
        other.installDate == installDate &&
        other.lastUpdateDate == lastUpdateDate &&
        other.installSource == installSource &&
        other.installerPackageName == installerPackageName;
  }

  @override
  int get hashCode => Object.hash(
    installDate,
    lastUpdateDate,
    installSource,
    installerPackageName,
  );

  @override
  String toString() =>
      'AppInstallInfo('
      'installDate: $installDate, '
      'lastUpdateDate: $lastUpdateDate, '
      'installSource: $installSource, '
      'installerPackageName: $installerPackageName'
      ')';
}

