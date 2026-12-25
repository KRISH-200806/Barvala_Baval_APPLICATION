import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class HeadingSeeMore extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeMore;
  final bool showSeeMore;

  const HeadingSeeMore({
    super.key,
    required this.title,
    this.onSeeMore,
    this.showSeeMore = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Get.theme.textTheme.displayMedium!.copyWith(
            color: Get.theme.customColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 17.sp,
          ),
        ),
        if (showSeeMore)
          GestureDetector(
            onTap: onSeeMore,
            child: SizedBox(
              width: 100.w,
              height: 20.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CenterText(
                    AppStrings.T.lbl_see_more,
                    style: Get.theme.textTheme.displaySmall!.copyWith(
                      color: Get.theme.customColors.black,
                      fontWeight: FontWeight.w500,
                      fontSize: 13.5.sp,
                    ),
                  ),
                  CustomImageView(
                    height: 10.h,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    imagePath: AssetConstants.icDoubleArrowRight,
                    color: Get.theme.customColors.black,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
