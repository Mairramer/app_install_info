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
          ),
        ),
      );

      final AppInstallInfo info = platform.getInstallInfo();

      expect(info.installDate, DateTime.fromMillisecondsSinceEpoch(installMs));
      expect(info.lastUpdateDate, DateTime.fromMillisecondsSinceEpoch(updateMs));
      expect(info.installSource, InstallSource.googlePlay);
      expect(info.installerPackageName, 'com.android.vending');
      expect(info.isFromOfficialStore, isTrue);
      expect(info.hasBeenUpdated, isTrue);
      expect(info.isTestFlight, isFalse);
      expect(info.isSideloaded, isFalse);
    });

    test('maps all NativeInstallSource values', () {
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

    test('isOfficialStore is true only for official stores', () {
      expect(InstallSource.googlePlay.isOfficialStore, isTrue);
      expect(InstallSource.appStore.isOfficialStore, isTrue);
      expect(InstallSource.macAppStore.isOfficialStore, isTrue);
      expect(InstallSource.testFlight.isOfficialStore, isFalse);
      expect(InstallSource.sideloaded.isOfficialStore, isFalse);
      expect(InstallSource.simulator.isOfficialStore, isFalse);
      expect(InstallSource.amazonAppStore.isOfficialStore, isFalse);
      expect(InstallSource.galaxyStore.isOfficialStore, isFalse);
      expect(InstallSource.huaweiAppGallery.isOfficialStore, isFalse);
      expect(InstallSource.unknown.isOfficialStore, isFalse);
    });
  });
}
