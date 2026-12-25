import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final customColors = Get.theme.customColors;

    return Scaffold(
      backgroundColor: customColors.bgColor,
      appBar: CustomAppbar(
        title: Text(
          'Page Not Found',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: customColors.black,
              ),
        ),
        hasLeadingIcon: true,
        onLeadingTap: () => _handleBackToHome(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100.r,
                height: 100.r,
                decoration: BoxDecoration(
                  color: customColors.bgOneColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.explore_off_rounded,
                  size: 48.sp,
                  color: customColors.primaryColor,
                ),
              ),
              Gap(24.h),
              Text(
                'Page Not Found',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: customColors.black,
                    ),
                textAlign: TextAlign.center,
              ),
              Gap(12.h),
              Text(
                'The page or link you requested is unavailable or has moved.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: customColors.greyTextColor,
                    ),
                textAlign: TextAlign.center,
              ),
              Gap(32.h),
              CustomElevatedButton(
                text: 'Back to Home',
                onPressed: () => _handleBackToHome(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBackToHome() {
    try {
      final isLoggedIn = getIt<SharedPreferences>().isLoggedIn;
      if (isLoggedIn) {
        NavigationService.to.goToNavigationMenu();
      } else {
        NavigationService.to.goToSignIn();
      }
    } catch (_) {
      NavigationService.to.offAllNamed(AppRoutes.splash);
    }
  }
}
