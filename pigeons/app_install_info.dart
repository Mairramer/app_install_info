import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    input: 'pigeons/app_install_info.dart',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/dev/mveloso/app_install_info/Messages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.mveloso.app_install_info',
      useJni: true,
      appDirectory: 'example/',
    ),
    swiftOut:
        'darwin/app_install_info/Sources/app_install_info/Messages.g.swift',
    swiftOptions: SwiftOptions(
      useFfi: true,
      ffiModuleName: 'app_install_info',
      appDirectory: './',
    ),
  ),
)
enum NativeInstallSource {
  googlePlay,
  amazonAppStore,
  galaxyStore,
  huaweiAppGallery,
  appStore,
  macAppStore,
  testFlight,
  sideloaded,
  simulator,
  unknown,
}

class NativeInstallInfo {
  NativeInstallInfo({
    required this.installDateEpochMs,
    required this.lastUpdateDateEpochMs,
    required this.installSource,
    this.installerPackageName,
  });

  final int installDateEpochMs;
  final int lastUpdateDateEpochMs;
  final NativeInstallSource installSource;
  final String? installerPackageName;
}

@HostApi()
abstract class AppInstallInfoHostApi {
  NativeInstallInfo getInstallInfo();
}

