import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    input: 'pigeons/app_install_info.dart',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/dev/mveloso/app_install_info/Messages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.mveloso.app_install_info',
      useJni: true,
      appDirectory: 'example/',
    ),
    swiftOut: 'darwin/app_install_info/Sources/app_install_info/Messages.g.swift',
    swiftOptions: SwiftOptions(useFfi: true, ffiModuleName: 'app_install_info', appDirectory: './'),
  ),
)
enum NativeInstallSource {
  googlePlay,
  amazonAppStore,
  galaxyStore,
  huaweiAppGallery,
  fDroid,
  xiaomiGetApps,
  oppoAppMarket,
  vivoAppStore,
  appStore,
  macAppStore,
  testFlight,
  adHoc,
  enterprise,
  debug,
  sideloaded,
  simulator,
  emulator,
  unknown,
}

enum NativePackageSource { unspecified, other, store, localFile, downloadedFile }

class NativeInstallInfo {
  NativeInstallInfo({
    required this.installDateEpochMs,
    required this.lastUpdateDateEpochMs,
    required this.installSource,
    this.installerPackageName,
    this.initiatingPackageName,
    this.originatingPackageName,
    this.updateOwnerPackageName,
    this.packageSource,
  });

  final int installDateEpochMs;
  final int lastUpdateDateEpochMs;
  final NativeInstallSource installSource;
  final String? installerPackageName;
  final String? initiatingPackageName;
  final String? originatingPackageName;
  final String? updateOwnerPackageName;
  final NativePackageSource? packageSource;
}

@HostApi()
abstract class AppInstallInfoHostApi {
  NativeInstallInfo getInstallInfo();
}
