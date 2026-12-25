import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/themes/button_theme.dart';

void main() {
  group('BARWALA BAVAL brand color palette', () {
    test('AppColors matches official HEX tokens', () {
      expect(AppColors.primaryBlue, const Color(0xFF0646A8));
      expect(AppColors.darkRoyalBlue, const Color(0xFF073580));
      expect(AppColors.hoverBlue, const Color(0xFF053783));
      expect(AppColors.lightBlueBg, const Color(0xFFEFF5FF));

      expect(AppColors.agricultureGreen, const Color(0xFF28A928));
      expect(AppColors.freshGreen, const Color(0xFF79D34A));
      expect(AppColors.lightGreenBg, const Color(0xFFF0F9EB));

      expect(AppColors.sunriseOrange, const Color(0xFFF47716));
      expect(AppColors.lightOrangeBg, const Color(0xFFFFF4E8));

      expect(AppColors.mainBg, const Color(0xFFFFFFFF));
      expect(AppColors.secondaryBg, const Color(0xFFF8FAFC));
      expect(AppColors.cardBg, const Color(0xFFFFFFFF));

      expect(AppColors.primaryText, const Color(0xFF202938));
      expect(AppColors.secondaryText, const Color(0xFF64748B));
      expect(AppColors.mutedText, const Color(0xFF94A3B8));
      expect(AppColors.whiteText, const Color(0xFFFFFFFF));

      expect(AppColors.defaultBorder, const Color(0xFFE2E8F0));
      expect(AppColors.strongBorder, const Color(0xFFCBD5E1));

      expect(AppColors.success, const Color(0xFF28A928));
      expect(AppColors.warning, const Color(0xFFF47716));
      expect(AppColors.error, const Color(0xFFDC2626));
      expect(AppColors.info, const Color(0xFF0646A8));
    });

    test('CustomColors.light and CustomColors.dark expose brand colors', () {
      expect(CustomColors.light.primaryColor, const Color(0xFF0646A8));
      expect(CustomColors.light.bgColor, const Color(0xFFFFFFFF));
      expect(CustomColors.light.green, const Color(0xFF28A928));
      expect(CustomColors.light.orange, const Color(0xFFF47716));
      expect(CustomColors.light.red, const Color(0xFFDC2626));
      expect(CustomColors.light.black, const Color(0xFF202938));
      expect(CustomColors.light.greyTextColor, const Color(0xFF64748B));
      expect(CustomColors.light.greyBorder, const Color(0xFFE2E8F0));
    });

    testWidgets(
      'SpAppTheme.lightTheme, hover/secondary buttons, and CustomAppbar colors',
      (tester) async {
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(400, 812),
            builder: (context, _) => GetMaterialApp(
              theme: SpAppTheme.lightTheme,
              home: Builder(
                builder: (ctx) {
                  final theme = Theme.of(ctx);
                  expect(theme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
                  expect(theme.colorScheme.primary, const Color(0xFF0646A8));
                  expect(theme.colorScheme.secondary, const Color(0xFF28A928));
                  expect(theme.colorScheme.error, const Color(0xFFDC2626));
                  expect(theme.colorScheme.surface, const Color(0xFFFFFFFF));
                  expect(theme.colorScheme.onSurface, const Color(0xFF202938));
                  expect(theme.appBarTheme.backgroundColor, const Color(0xFFFFFFFF));

                  final primaryStyle = ButtonThemeHelper.primaryButtonStyle(ctx);
                  final secondaryStyle = ButtonThemeHelper.secondaryButtonStyle(ctx);
                  expect(
                    primaryStyle.backgroundColor?.resolve(<WidgetState>{}),
                    const Color(0xFF0646A8),
                  );
                  expect(
                    primaryStyle.backgroundColor?.resolve({WidgetState.hovered}),
                    const Color(0xFF053783),
                  );
                  expect(
                    secondaryStyle.backgroundColor?.resolve(<WidgetState>{}),
                    const Color(0xFFFFFFFF),
                  );
                  expect(
                    secondaryStyle.foregroundColor?.resolve(<WidgetState>{}),
                    const Color(0xFF0646A8),
                  );

                  return const Scaffold(
                    appBar: CustomAppbar(titleText: 'Barwala Baval'),
                    body: SizedBox.shrink(),
                  );
                },
              ),
            ),
          ),
        );

        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        expect(appBar.backgroundColor, const Color(0xFFFFFFFF));
      },
    );
  });
}
