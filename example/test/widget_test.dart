import 'package:app_install_info/app_install_info.dart';
import 'package:app_install_info_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppInstallInfoPlatform extends AppInstallInfoPlatform {
  @override
  AppInstallInfo getInstallInfo() => AppInstallInfo(
    installDate: DateTime.utc(2026, 1, 1),
    lastUpdateDate: DateTime.utc(2026, 6, 1),
    installSource: InstallSource.googlePlay,
    installerPackageName: 'com.android.vending',
  );
}

void main() {
  testWidgets('Renders app install info', (WidgetTester tester) async {
    AppInstallInfoPlatform.instance = _FakeAppInstallInfoPlatform();

    await tester.pumpWidget(const MyApp());

    expect(find.text('Install Date'), findsOneWidget);
    expect(find.text('googlePlay'), findsOneWidget);
    expect(find.text('com.android.vending'), findsOneWidget);
  });
}
