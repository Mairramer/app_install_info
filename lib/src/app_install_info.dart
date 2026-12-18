import 'package:meta/meta.dart';

import '../app_install_info_platform_interface.dart';
import 'install_source.dart';

/// Exception thrown when installation metadata cannot be retrieved from the
/// host platform.
class AppInstallInfoException implements Exception {
  /// Creates an [AppInstallInfoException] with a machine-readable [code] and
  /// optional [message] / [details].
  const AppInstallInfoException({required this.code, this.message, this.details});

  /// Error code reported by the host platform or plugin.
  final String code;

  /// Human-readable description of the failure.
  final String? message;

  /// Optional platform-specific details.
  final Object? details;

  @override
  String toString() => 'AppInstallInfoException(code: $code, message: $message, details: $details)';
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
    this.initiatingPackageName,
    this.originatingPackageName,
    this.updateOwnerPackageName,
    this.packageSource,
  });

  /// Creates an [AppInstallInfo] from a JSON map produced by [toJson].
  factory AppInstallInfo.fromJson(Map<String, Object?> json) {
    final String sourceName = json['installSource'] as String? ?? InstallSource.unknown.name;
    final packageSourceName = json['packageSource'] as String?;
    return AppInstallInfo(
      installDate: DateTime.fromMillisecondsSinceEpoch(json['installDateEpochMs']! as int),
      lastUpdateDate: DateTime.fromMillisecondsSinceEpoch(json['lastUpdateDateEpochMs']! as int),
      installSource: InstallSource.values.firstWhere(
        (e) => e.name == sourceName,
        orElse: () => InstallSource.unknown,
      ),
      installerPackageName: json['installerPackageName'] as String?,
      initiatingPackageName: json['initiatingPackageName'] as String?,
      originatingPackageName: json['originatingPackageName'] as String?,
      updateOwnerPackageName: json['updateOwnerPackageName'] as String?,
      packageSource: packageSourceName == null
          ? null
          : PackageSource.values.firstWhere(
              (e) => e.name == packageSourceName,
              orElse: () => PackageSource.unspecified,
            ),
    );
  }

  /// Tolerance used by [hasBeenUpdated] to avoid false positives on iOS/macOS,
  /// where the Documents directory and app bundle creation timestamps can
  /// differ slightly during the initial installation.
  static const Duration _updateDetectionTolerance = Duration(seconds: 5);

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

  /// The package name of the app that initiated the installation on Android
  /// (API 30+ `InstallSourceInfo.initiatingPackageName`).
  ///
  /// Always `null` on iOS, macOS, and Android below API 30.
  final String? initiatingPackageName;

  /// The package name of the app from which the installation package originated
  /// on Android (API 30+ `InstallSourceInfo.originatingPackageName`).
  ///
  /// Always `null` on iOS, macOS, and Android below API 30.
  final String? originatingPackageName;

  /// The package name responsible for updating the app on Android
  /// (API 34+ `InstallSourceInfo.updateOwnerPackageName`).
  ///
  /// Always `null` on iOS, macOS, and Android below API 34.
  final String? updateOwnerPackageName;

  /// The high-level package source reported by Android API 33+
  /// (`InstallSourceInfo.packageSource`).
  ///
  /// Always `null` on iOS, macOS, and Android below API 33.
  final PackageSource? packageSource;

  /// Elapsed time since [installDate] relative to [now] (defaults to
  /// `DateTime.now()`).
  Duration installAge([DateTime? now]) => (now ?? DateTime.now()).difference(installDate);

  /// Elapsed time since [lastUpdateDate] relative to [now] (defaults to
  /// `DateTime.now()`).
  Duration timeSinceLastUpdate([DateTime? now]) =>
      (now ?? DateTime.now()).difference(lastUpdateDate);

  /// Whether at least [duration] has elapsed since [installDate].
  bool isInstalledForAtLeast(Duration duration, {DateTime? now}) => installAge(now) >= duration;

  /// Whether [lastUpdateDate] occurred within [duration] prior to [now].
  bool isUpdatedWithin(Duration duration, {DateTime? now}) {
    final Duration elapsed = timeSinceLastUpdate(now);
    return elapsed >= Duration.zero && elapsed <= duration;
  }

  /// Whether the app has been updated after its initial installation.
  ///
  /// Uses a 5-second tolerance to avoid false positives on iOS/macOS where the
  /// Documents directory and app bundle timestamps can differ slightly on a
  /// fresh install.
  bool get hasBeenUpdated => lastUpdateDate.difference(installDate) > _updateDetectionTolerance;

  /// Whether the app was installed from an official first-party store
  /// (Google Play, App Store, or Mac App Store).
  bool get isFromOfficialStore => installSource.isOfficialStore;

  /// Whether the app was installed from a recognized alternative Android store.
  bool get isFromAlternativeStore => installSource.isAlternativeStore;

  /// Whether the app was installed via Apple TestFlight.
  bool get isTestFlight => installSource == InstallSource.testFlight;

  /// Whether the app was sideloaded outside an official store.
  bool get isSideloaded => installSource == InstallSource.sideloaded;

  /// Whether the app is running inside a virtual device (iOS Simulator or
  /// Android Emulator).
  bool get isVirtualDevice => installSource.isVirtualDevice;

  /// Whether the app is a debug build running outside a store or virtual device.
  bool get isDebug => installSource == InstallSource.debug;

  /// Serializes this [AppInstallInfo] into a JSON-compatible map.
  Map<String, Object?> toJson() => {
    'installDateEpochMs': installDate.millisecondsSinceEpoch,
    'lastUpdateDateEpochMs': lastUpdateDate.millisecondsSinceEpoch,
    'installSource': installSource.name,
    'installerPackageName': installerPackageName,
    'initiatingPackageName': initiatingPackageName,
    'originatingPackageName': originatingPackageName,
    'updateOwnerPackageName': updateOwnerPackageName,
    'packageSource': packageSource?.name,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppInstallInfo &&
        other.installDate == installDate &&
        other.lastUpdateDate == lastUpdateDate &&
        other.installSource == installSource &&
        other.installerPackageName == installerPackageName &&
        other.initiatingPackageName == initiatingPackageName &&
        other.originatingPackageName == originatingPackageName &&
        other.updateOwnerPackageName == updateOwnerPackageName &&
        other.packageSource == packageSource;
  }

  @override
  int get hashCode => Object.hash(
    installDate,
    lastUpdateDate,
    installSource,
    installerPackageName,
    initiatingPackageName,
    originatingPackageName,
    updateOwnerPackageName,
    packageSource,
  );

  @override
  String toString() =>
      'AppInstallInfo('
      'installDate: $installDate, '
      'lastUpdateDate: $lastUpdateDate, '
      'installSource: $installSource, '
      'installerPackageName: $installerPackageName, '
      'initiatingPackageName: $initiatingPackageName, '
      'originatingPackageName: $originatingPackageName, '
      'updateOwnerPackageName: $updateOwnerPackageName, '
      'packageSource: $packageSource'
      ')';
}
