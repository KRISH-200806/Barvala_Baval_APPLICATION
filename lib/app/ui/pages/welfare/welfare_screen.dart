import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class WelfareScreen extends GetItHook<HomeController> {
  const WelfareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  PreferredSizeWidget _buildAppBar() {
    return CustomAppbar(
      hasLeadingIcon: false,
      titleText: AppStrings.T.lbl_welfare,
      onLeadingTap: Get.back,
    );
  }

  Widget _buildBody() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomImageView(imagePath: AssetConstants.pngComingSoon),
          Text(
            AppStrings.T.lbl_coming_soon,
            style: Get.theme.textTheme.bodyMedium!.copyWith(
              color: Get.theme.customColors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {}
}
