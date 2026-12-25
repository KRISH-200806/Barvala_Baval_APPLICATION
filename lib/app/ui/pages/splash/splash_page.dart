import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class SplashPage extends GetItHook<AppController> {
  const SplashPage({super.key, super.controller});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomImageView(
                imagePath: AssetConstants.pngSplash,
                width: 200.w,
                height: 200.h,
                fit: BoxFit.contain,
              ),
              Gap(28.h),
              const GradientLoadingBar(width: 180, height: 5),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool get canDisposeController => true;

  @override
  void onDispose() {}

  @override
  void onInit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
      controller.onSplash(Get.context);
    });
  }
}

class GradientLoadingBar extends StatefulWidget {
  final double width;
  final double height;

  const GradientLoadingBar({super.key, this.width = 180, this.height = 5});

  @override
  State<GradientLoadingBar> createState() => _GradientLoadingBarState();
}

class _GradientLoadingBarState extends State<GradientLoadingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double barWidth = widget.width.w;
    final double barHeight = widget.height.h;

    return Container(
      width: barWidth,
      height: barHeight,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final x = -1.8 + (_controller.value * 3.6);
          return Align(
            alignment: Alignment(x, 0.0),
            child: Container(
              width: barWidth * 0.55,
              height: barHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.agricultureGreen,
                    AppColors.sunriseOrange,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
