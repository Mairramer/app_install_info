import 'package:app_install_info/app_install_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AppInstallInfo.get returns valid metadata', (WidgetTester tester) async {
    final AppInstallInfo info = AppInstallInfo.get();
    expect(info.installDate.millisecondsSinceEpoch, greaterThan(0));
    expect(info.lastUpdateDate.millisecondsSinceEpoch, greaterThan(0));
    expect(info.installSource, isA<InstallSource>());
  });
}
