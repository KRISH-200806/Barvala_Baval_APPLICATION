import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable_properties/injectable_properties.dart';
import 'package:sabhaya_parivar/main.dart';

class _TestRegisterModule extends RegisterModule {}

class _FakeAppController extends AppController {
  @override
  Future<void> onSplash([BuildContext? context]) async {}
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'BASE_URL=https://example.com/api/');
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    Get.reset();
  });

  test('RegisterModule.dio sets devicetype from defaultTargetPlatform', () {
    final module = _TestRegisterModule();

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(module.dio().options.headers['devicetype'], 'Android');

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(module.dio().options.headers['devicetype'], 'iOS');

    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(module.dio().options.headers['devicetype'], 'Other');
  });

  testWidgets('MyApp builds under iOS and Android target platforms', (
    tester,
  ) async {
    Get.put<AppController>(_FakeAppController());

    try {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpWidget(const MyApp());
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

