import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class CustomEmptyState extends StatelessWidget {
  final String imagePath;
  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;
  final String? retryText;
  final double? imageWidth;
  final double? imageHeight;

  const CustomEmptyState({
    super.key,
    required this.imagePath,
    required this.title,
    this.subtitle,
    this.onRetry,
    this.retryText,
    this.imageWidth,
    this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomImageView(
              imagePath: imagePath,
              width: imageWidth ?? 200.w,
              height: imageHeight ?? 160.h,
              fit: BoxFit.contain,
            ),
            Gap(16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Get.theme.customColors.black ?? const Color(0xFF202938),
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              Gap(6.h),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Get.theme.customColors.greyTextColor ??
                      const Color(0xFF64748B),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
            if (onRetry != null) ...[
              Gap(18.h),
              CustomElevatedButton(
                height: 40.h,
                width: 140.w,
                text: retryText ?? 'Retry',
                buttonStyle: ElevatedButton.styleFrom(
                  backgroundColor: Get.theme.customColors.primaryColor ??
                      const Color(0xFF0646A8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                buttonTextStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5.sp,
                ),
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
