import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'src/app_install_info.dart';
import 'src/pigeon_app_install_info.dart';

/// The interface that implementations of `app_install_info` must implement.
///
/// Platform implementations should extend this class rather than implement it,
/// so newly added methods can provide default implementations without breaking
/// existing subclasses.
abstract class AppInstallInfoPlatform extends PlatformInterface {
  /// Constructs an [AppInstallInfoPlatform].
  AppInstallInfoPlatform() : super(token: _token);

  static final Object _token = Object();

  static AppInstallInfoPlatform _instance = PigeonAppInstallInfo();

  /// The default instance of [AppInstallInfoPlatform] to use.
  ///
  /// Defaults to [PigeonAppInstallInfo].
  static AppInstallInfoPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [AppInstallInfoPlatform] when they
  /// register themselves.
  ///
  /// Can also be overridden in unit tests to inject fake [AppInstallInfo] data.
  static set instance(AppInstallInfoPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Synchronously retrieves [AppInstallInfo] from the host platform.
  AppInstallInfo getInstallInfo() {
    throw UnimplementedError('getInstallInfo() has not been implemented.');
  }
}
