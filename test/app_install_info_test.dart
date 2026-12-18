import 'package:app_install_info/app_install_info.dart';
import 'package:app_install_info/src/messages.g.dart';
import 'package:app_install_info/src/pigeon_app_install_info.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakeHostApi implements AppInstallInfoHostApiForNativeInterop {
  _FakeHostApi({this.response, this.error});

  final NativeInstallInfo? response;
  final Exception? error;

  @override
  NativeInstallInfo getInstallInfo() {
    if (error != null) {
      throw error!;
    }
    return response!;
  }
}

class _MockPlatform extends AppInstallInfoPlatform with MockPlatformInterfaceMixin {
  _MockPlatform(this._info);

  final AppInstallInfo _info;

  @override
  AppInstallInfo getInstallInfo() => _info;
}

void main() {
  final AppInstallInfoPlatform initialPlatform = AppInstallInfoPlatform.instance;

  tearDown(() {
    AppInstallInfoPlatform.instance = initialPlatform;
  });

  group('AppInstallInfoPlatform', () {
    test('defaults to PigeonAppInstallInfo', () {
      expect(initialPlatform, isA<PigeonAppInstallInfo>());
    });

    test('AppInstallInfo.get() delegates to platform instance', () {
      final expected = AppInstallInfo(
        installDate: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        lastUpdateDate: DateTime.fromMillisecondsSinceEpoch(1710000000000),
        installSource: InstallSource.googlePlay,
        installerPackageName: 'com.android.vending',
      );
      AppInstallInfoPlatform.instance = _MockPlatform(expected);

      expect(AppInstallInfo.get(), equals(expected));
    });
  });

  group('PigeonAppInstallInfo', () {
    test('maps NativeInstallInfo to AppInstallInfo correctly', () {
      const installMs = 1700000000000;
      const updateMs = 1710000000000;
      final platform = PigeonAppInstallInfo(
        hostApi: _FakeHostApi(
          response: NativeInstallInfo(
            installDateEpochMs: installMs,
            lastUpdateDateEpochMs: updateMs,
            installSource: NativeInstallSource.googlePlay,
            installerPackageName: 'com.android.vending',
            initiatingPackageName: 'com.android.vending',
            originatingPackageName: 'com.android.chrome',
            updateOwnerPackageName: 'com.android.vending',
            packageSource: NativePackageSource.store,
          ),
        ),
      );

      final AppInstallInfo info = platform.getInstallInfo();

      expect(info.installDate, DateTime.fromMillisecondsSinceEpoch(installMs));
      expect(info.lastUpdateDate, DateTime.fromMillisecondsSinceEpoch(updateMs));
      expect(info.installSource, InstallSource.googlePlay);
      expect(info.installerPackageName, 'com.android.vending');
      expect(info.initiatingPackageName, 'com.android.vending');
      expect(info.originatingPackageName, 'com.android.chrome');
      expect(info.updateOwnerPackageName, 'com.android.vending');
      expect(info.packageSource, PackageSource.store);
      expect(info.isFromOfficialStore, isTrue);
      expect(info.isFromAlternativeStore, isFalse);
      expect(info.hasBeenUpdated, isTrue);
      expect(info.isTestFlight, isFalse);
      expect(info.isSideloaded, isFalse);
    });

    test('maps all NativeInstallSource and NativePackageSource values', () {
      for (final NativeInstallSource nativeSource in NativeInstallSource.values) {
        final platform = PigeonAppInstallInfo(
          hostApi: _FakeHostApi(
            response: NativeInstallInfo(
              installDateEpochMs: 1700000000000,
              lastUpdateDateEpochMs: 1700000000000,
              installSource: nativeSource,
            ),
          ),
        );

        final AppInstallInfo info = platform.getInstallInfo();
        expect(info.installSource.name, nativeSource.name);
      }

      for (final NativePackageSource nativePackageSource in NativePackageSource.values) {
        final platform = PigeonAppInstallInfo(
          hostApi: _FakeHostApi(
            response: NativeInstallInfo(
              installDateEpochMs: 1700000000000,
              lastUpdateDateEpochMs: 1700000000000,
              installSource: NativeInstallSource.sideloaded,
              packageSource: nativePackageSource,
            ),
          ),
        );

        final AppInstallInfo info = platform.getInstallInfo();
        expect(info.packageSource?.name, nativePackageSource.name);
      }
    });

    test('wraps PlatformException into AppInstallInfoException', () {
      final platform = PigeonAppInstallInfo(
        hostApi: _FakeHostApi(
          error: PlatformException(code: 'UNAVAILABLE', message: 'Could not read install info'),
        ),
      );

      expect(
        platform.getInstallInfo,
        throwsA(
          isA<AppInstallInfoException>()
              .having((e) => e.code, 'code', 'UNAVAILABLE')
              .having((e) => e.message, 'message', 'Could not read install info'),
        ),
      );
    });
  });

  group('AppInstallInfo helpers', () {
    test('installAge computes elapsed duration', () {
      final installDate = DateTime.utc(2026);
      final now = DateTime.utc(2026, 1, 11);
      final info = AppInstallInfo(
        installDate: installDate,
        lastUpdateDate: installDate,
        installSource: InstallSource.appStore,
      );

      expect(info.installAge(now), const Duration(days: 10));
      expect(info.hasBeenUpdated, isFalse);
      expect(info.isFromOfficialStore, isTrue);
    });

    test('isOfficialStore and isAlternativeStore classify stores accurately', () {
      expect(InstallSource.googlePlay.isOfficialStore, isTrue);
      expect(InstallSource.appStore.isOfficialStore, isTrue);
      expect(InstallSource.macAppStore.isOfficialStore, isTrue);
      expect(InstallSource.testFlight.isOfficialStore, isFalse);
      expect(InstallSource.sideloaded.isOfficialStore, isFalse);
      expect(InstallSource.simulator.isOfficialStore, isFalse);
      expect(InstallSource.unknown.isOfficialStore, isFalse);

      for (final InstallSource source in [
        InstallSource.amazonAppStore,
        InstallSource.galaxyStore,
        InstallSource.huaweiAppGallery,
        InstallSource.fDroid,
        InstallSource.xiaomiGetApps,
        InstallSource.oppoAppMarket,
        InstallSource.vivoAppStore,
      ]) {
        expect(source.isOfficialStore, isFalse, reason: '${source.name} is not official');
        expect(source.isAlternativeStore, isTrue, reason: '${source.name} is alternative');
      }
    });

    test('hasBeenUpdated applies tolerance against initial install jitter', () {
      final installDate = DateTime.utc(2026);
      final DateTime slightlyLater = installDate.add(const Duration(seconds: 3));
      final DateTime laterUpdate = installDate.add(const Duration(seconds: 10));

      final fresh = AppInstallInfo(
        installDate: installDate,
        lastUpdateDate: slightlyLater,
        installSource: InstallSource.appStore,
      );
      final updated = AppInstallInfo(
        installDate: installDate,
        lastUpdateDate: laterUpdate,
        installSource: InstallSource.appStore,
      );

      expect(fresh.hasBeenUpdated, isFalse);
      expect(updated.hasBeenUpdated, isTrue);
    });

    test('timeSinceLastUpdate, isInstalledForAtLeast, and isUpdatedWithin work', () {
      final installDate = DateTime.utc(2026);
      final lastUpdateDate = DateTime.utc(2026, 1, 8);
      final now = DateTime.utc(2026, 1, 11);
      final info = AppInstallInfo(
        installDate: installDate,
        lastUpdateDate: lastUpdateDate,
        installSource: InstallSource.googlePlay,
      );

      expect(info.timeSinceLastUpdate(now), const Duration(days: 3));
      expect(info.isInstalledForAtLeast(const Duration(days: 10), now: now), isTrue);
      expect(info.isInstalledForAtLeast(const Duration(days: 11), now: now), isFalse);
      expect(info.isUpdatedWithin(const Duration(days: 3), now: now), isTrue);
      expect(info.isUpdatedWithin(const Duration(days: 2), now: now), isFalse);
    });

    test('toJson and fromJson round-trip all fields', () {
      final original = AppInstallInfo(
        installDate: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        lastUpdateDate: DateTime.fromMillisecondsSinceEpoch(1710000000000),
        installSource: InstallSource.fDroid,
        installerPackageName: 'org.fdroid.fdroid',
        initiatingPackageName: 'org.fdroid.fdroid',
        originatingPackageName: 'org.mozilla.firefox',
        updateOwnerPackageName: 'org.fdroid.fdroid',
        packageSource: PackageSource.store,
      );

      final Map<String, Object?> json = original.toJson();
      final restored = AppInstallInfo.fromJson(json);

      expect(restored, equals(original));
      expect(restored.hashCode, equals(original.hashCode));
    });

    test('isVirtualDevice and isDebug classify sources accurately', () {
      expect(InstallSource.simulator.isVirtualDevice, isTrue);
      expect(InstallSource.emulator.isVirtualDevice, isTrue);
      expect(InstallSource.googlePlay.isVirtualDevice, isFalse);
      expect(InstallSource.adHoc.isOfficialStore, isFalse);
      expect(InstallSource.enterprise.isOfficialStore, isFalse);
      expect(InstallSource.debug.isOfficialStore, isFalse);

      final emulatorInfo = AppInstallInfo(
        installDate: DateTime.utc(2026),
        lastUpdateDate: DateTime.utc(2026),
        installSource: InstallSource.emulator,
      );
      final debugInfo = AppInstallInfo(
        installDate: DateTime.utc(2026),
        lastUpdateDate: DateTime.utc(2026),
        installSource: InstallSource.debug,
      );
      expect(emulatorInfo.isVirtualDevice, isTrue);
      expect(debugInfo.isDebug, isTrue);
      expect(debugInfo.isVirtualDevice, isFalse);
    });
  });
}
