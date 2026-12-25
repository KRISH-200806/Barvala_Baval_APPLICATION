import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:baravala_baval/app/ui/pages/setting/privacy_policy_screen.dart';
import 'package:baravala_baval/app/ui/pages/setting/terms_and_conditions_screen.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';
import 'package:baravala_baval/app/utils/helpers/injectable_properties/injectable_properties.dart';
import 'package:baravala_baval/generated/l10n.dart';
import 'package:baravala_baval/main.dart';

class _TestRegisterModule extends RegisterModule {}

class _FakeAppController extends AppController {
  @override
  Future<void> onSplash([BuildContext? context]) async {}
}

void main() {
  setUpAll(() async {
    dotenv.testLoad(fileInput: 'BASE_URL=https://example.com/api/');
    await S.load(const Locale('en'));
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

  testWidgets(
    'PrivacyPolicyScreen and TermsAndConditionsScreen build safely without WebViewPlatform',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(400, 812),
          builder: (_, __) => GetMaterialApp(
            theme: SpAppTheme.lightTheme,
            localizationsDelegates: const [S.delegate],
            supportedLocales: S.delegate.supportedLocales,
            home: const PrivacyPolicyScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Page link is currently unavailable.'), findsOneWidget);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(400, 812),
          builder: (_, __) => GetMaterialApp(
            theme: SpAppTheme.lightTheme,
            localizationsDelegates: const [S.delegate],
            supportedLocales: S.delegate.supportedLocales,
            home: const TermsAndConditionsScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Open in Browser'), findsOneWidget);
    },
  );
}

