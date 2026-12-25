import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class CustomCard extends StatelessWidget {
  final String imagePath;
  final String label;
  final VoidCallback? onTap;

  const CustomCard({
    super.key,
    required this.imagePath,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 80.h,
          decoration: BoxDecoration(
            color: Get.theme.customColors.white,
            borderRadius: BorderRadius.all(Radius.circular(10.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10.r,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: CustomImageView(
                  margin: EdgeInsets.symmetric(
                    horizontal: 8.0.w,
                    vertical: 8.0.h,
                  ),
                  imagePath: imagePath,
                ),
              ),
              Expanded(
                flex: 2,
                child: CenterText(
                  label,
                  style: Get.theme.textTheme.labelSmall!.copyWith(
                    color: Get.theme.customColors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.sp,
                  ),
                ),
              ),
              Gap(8.h),
            ],
          ),
        ),
      ),
    );
  }
}
