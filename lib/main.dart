import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;

import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sabhaya_parivar/app/ui/pages/not_found/not_found_screen.dart';
import 'package:toastification/toastification.dart';

Future<void> main() async {
  configuration(myApp: const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _themeController = Get.put(ThemeController(), permanent: true);
    Get.put(NavigationService(), permanent: true);
    Get.put(AppController());
  }

  @override
  Widget build(BuildContext context) {
    final String initialLocale = getIt.isRegistered<SharedPreferences>()
        ? (getIt<SharedPreferences>().getAppLocal ?? 'en')
        : 'en';

    return ScreenUtilInit(
      designSize: const Size(400, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return Obx(
          () {
            final bool isIosOrWeb =
                kIsWeb || defaultTargetPlatform == TargetPlatform.iOS;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: StatusBarStyle.getSystemUiOverlayStyle(
                isDark: _themeController.isDarkMode,
              ),
              child: Container(
                color: isIosOrWeb
                    ? Colors.transparent
                    : (_themeController.isDarkMode
                        ? CustomColors.dark.bgColor
                        : CustomColors.light.primaryColor),
                child: SafeArea(
                  top: false,
                  bottom: !isIosOrWeb,
                  left: false,
                  right: false,
                  child: GetMaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'Sabhaya Parivar',
                  getPages: AppPages.routes,
                  initialRoute: AppRoutes.splash,
                  unknownRoute: GetPage(
                    name: '/not-found',
                    page: () => const NotFoundScreen(),
                  ),
                  navigatorObservers: [AnalyticsService.observer],
                  localizationsDelegates: const [
                    S.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                  ],
                  supportedLocales: S.delegate.supportedLocales,
                  locale: Locale(initialLocale),
                  themeMode: _themeController.themeMode.value,
                  theme: SpAppTheme.lightTheme,
                  darkTheme: SpAppTheme.darkTheme,
                  builder: (context, child) {
                    final mediaQuery = MediaQuery.of(context);
                    final responsiveChild = MediaQuery(
                      data: mediaQuery.copyWith(
                        highContrast: true,
                        displayFeatures: mediaQuery.displayFeatures,
                        gestureSettings: mediaQuery.gestureSettings,
                        textScaler: mediaQuery.textScaler.clamp(
                          minScaleFactor: 0.85,
                          maxScaleFactor: 1.35,
                        ),
                        invertColors: false,
                        boldText: false,
                      ),
                      child: child ?? const SizedBox.shrink(),
                    );

                    return ToastificationWrapper(
                      child: EasyLoading.init()(context, responsiveChild),
                    );
                  },
                ),
              ),
            ),
          );
          },
        );
      },
    );
  }
}
