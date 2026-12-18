import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

import '../app_install_info_platform_interface.dart';
import 'app_install_info.dart';
import 'install_source.dart';
import 'messages.g.dart';

/// Default [AppInstallInfoPlatform] implementation backed by Pigeon native
/// interop (FFI on iOS/macOS, JNI on Android).
class PigeonAppInstallInfo extends AppInstallInfoPlatform {
  /// Creates a [PigeonAppInstallInfo].
  ///
  /// Optionally accepts a custom [hostApi] for unit testing.
  PigeonAppInstallInfo({@visibleForTesting AppInstallInfoHostApiForNativeInterop? hostApi})
    : _customHostApi = hostApi;

  final AppInstallInfoHostApiForNativeInterop? _customHostApi;

  // Lazily resolved so JNI is never touched before DartJNI is initialized.
  late final AppInstallInfoHostApiForNativeInterop _hostApi =
      _customHostApi ?? _resolveNativeHostApi();

  static AppInstallInfoHostApiForNativeInterop _resolveNativeHostApi() {
    final AppInstallInfoHostApiForNativeInterop? api =
        AppInstallInfoHostApiForNativeInterop.getInstance();
    if (api == null) {
      throw const AppInstallInfoException(
        code: 'unregistered-instance',
        message: 'AppInstallInfoHostApi has not been registered on this platform.',
      );
    }
    return api;
  }

  @override
  AppInstallInfo getInstallInfo() {
    try {
      final NativeInstallInfo native = _hostApi.getInstallInfo();
      return AppInstallInfo(
        installDate: DateTime.fromMillisecondsSinceEpoch(native.installDateEpochMs),
        lastUpdateDate: DateTime.fromMillisecondsSinceEpoch(native.lastUpdateDateEpochMs),
        installSource: _mapInstallSource(native.installSource),
        installerPackageName: native.installerPackageName,
        initiatingPackageName: native.initiatingPackageName,
        originatingPackageName: native.originatingPackageName,
        updateOwnerPackageName: native.updateOwnerPackageName,
        packageSource: native.packageSource == null
            ? null
            : _mapPackageSource(native.packageSource!),
      );
    } on AppInstallInfoException {
      rethrow;
    } on PlatformException catch (e) {
      throw AppInstallInfoException(code: e.code, message: e.message, details: e.details);
    } on UnsupportedError catch (e) {
      throw AppInstallInfoException(code: 'unsupported-platform', message: e.message);
    }
  }

  InstallSource _mapInstallSource(NativeInstallSource source) {
    return switch (source) {
      NativeInstallSource.googlePlay => InstallSource.googlePlay,
      NativeInstallSource.amazonAppStore => InstallSource.amazonAppStore,
      NativeInstallSource.galaxyStore => InstallSource.galaxyStore,
      NativeInstallSource.huaweiAppGallery => InstallSource.huaweiAppGallery,
      NativeInstallSource.fDroid => InstallSource.fDroid,
      NativeInstallSource.xiaomiGetApps => InstallSource.xiaomiGetApps,
      NativeInstallSource.oppoAppMarket => InstallSource.oppoAppMarket,
      NativeInstallSource.vivoAppStore => InstallSource.vivoAppStore,
      NativeInstallSource.appStore => InstallSource.appStore,
      NativeInstallSource.macAppStore => InstallSource.macAppStore,
      NativeInstallSource.testFlight => InstallSource.testFlight,
      NativeInstallSource.adHoc => InstallSource.adHoc,
      NativeInstallSource.enterprise => InstallSource.enterprise,
      NativeInstallSource.debug => InstallSource.debug,
      NativeInstallSource.sideloaded => InstallSource.sideloaded,
      NativeInstallSource.simulator => InstallSource.simulator,
      NativeInstallSource.emulator => InstallSource.emulator,
      NativeInstallSource.unknown => InstallSource.unknown,
    };
  }

  PackageSource _mapPackageSource(NativePackageSource source) {
    return switch (source) {
      NativePackageSource.unspecified => PackageSource.unspecified,
      NativePackageSource.other => PackageSource.other,
      NativePackageSource.store => PackageSource.store,
      NativePackageSource.localFile => PackageSource.localFile,
      NativePackageSource.downloadedFile => PackageSource.downloadedFile,
    };
  }
}
