import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';

class AnnouncementsScreen extends GetItHook<SettingController> {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        appBar: _buildAppBar(context),
        body: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      automaticallyImplyLeading: false,
      toolbarHeight: 70.h,
      titleSpacing: 20.w,
      title: Row(
        children: [
          if (Navigator.canPop(context)) ...[
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                NavigationService.to.back();
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.w, top: 4.h, bottom: 4.h),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 25.sp,
                  color:
                      Get.theme.customColors.black ?? const Color(0xFF202938),
                ),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.T.lbl_announcements,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Obx(
                  () => Text(
                    '${controller.announcementsCount.value} updates · જાહેરાતો',
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 20.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () async {
                  final result = await NavigationService.to.toNamed(
                    AppRoutes.addAnnouncementScreen,
                  );
                  if (result == true) {
                    controller.fetchAnnouncements(force: true);
                  }
                },
                child: Container(
                  width: 42.w,
                  height: 42.h,
                  decoration: BoxDecoration(
                    color: Get.theme.customColors.white ?? Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    size: 22.sp,
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isLoadingAnnouncements.value &&
          controller.announcements.isEmpty) {
        return _buildShimmerLoading();
      }

      if (controller.announcements.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        color: Get.theme.customColors.primaryColor,
        backgroundColor: Get.theme.customColors.white,
        onRefresh: () async {
          await controller.fetchAnnouncements(force: true);
        },
        child: ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.announcements.length,
          itemBuilder: (context, index) {
            return _buildAnnouncementCard(controller.announcements[index]);
          },
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: Get.theme.customColors.primaryColor,
      backgroundColor: Get.theme.customColors.white,
      onRefresh: () async {
        await controller.fetchAnnouncements(force: true);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: CustomEmptyState(
              imagePath: AssetConstants.emptyAnnouncement,
              title: AppStrings.T.lbl_no_announcements_available,
              subtitle: AppStrings.T.lbl_create_first_announcement,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(Announcement announcement) {
    final isImageEmpty = announcement.image.isEmpty;
    final String resolvedImage = isImageEmpty
        ? Assets.images.png.other.pngBusinessBg.path
        : ApiEndPoint.resolveImageUrl(announcement.image);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Get.theme.customColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16.r),
              topRight: Radius.circular(16.r),
            ),
            child: GestureDetector(
              onTap: () => CustomImagePreview.show(
                imagePath: resolvedImage,
                heroTag: 'announcement_admin_${announcement.id}',
              ),
              child: Hero(
                tag: 'announcement_admin_${announcement.id}',
                child: CustomImageView(
                  imagePath: resolvedImage,
                  height: 160.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  announcement.title,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(4.h),
                // Date row with small action icons (matching Home screen design)
                Row(
                  children: [
                    CustomImageView(
                      imagePath: AssetConstants.svgCalendar,
                      height: 14.sp,
                      width: 14.sp,
                      color: Get.theme.customColors.greyTextColor,
                    ),
                    Gap(5.w),
                    Text(
                      AppDateUtils.format(announcement.date),
                      style: TextStyle(
                        color: Get.theme.customColors.greyTextColor,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (getIt<SharedPreferences>().isAdmin) ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () async {
                          final result = await NavigationService.to.toNamed(
                            AppRoutes.addAnnouncementScreen,
                            arguments: announcement,
                          );
                          if (result == true) {
                            controller.fetchAnnouncements(force: true);
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 2.h,
                          ),
                          child: CustomImageView(
                            imagePath: AssetConstants.svgEdit,
                            height: 17.sp,
                            width: 17.sp,
                            color:
                                Get.theme.customColors.primaryColor ??
                                const Color(0xFF0646A8),
                          ),
                        ),
                      ),
                      Gap(8.w),
                      GestureDetector(
                        onTap: () => _showDeleteDialog(announcement),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 2.h,
                          ),
                          child: CustomImageView(
                            imagePath: AssetConstants.svgDeleteIcon,
                            height: 17.sp,
                            width: 17.sp,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(Announcement announcement) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Get.theme.customColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          AppStrings.T.lbl_delete_announcement,
          style: TextStyle(
            color: Get.theme.customColors.black ?? const Color(0xFF202938),
            fontWeight: FontWeight.w600,
            fontSize: 17.sp,
          ),
        ),
        content: Text(
          AppStrings.T.lbl_delete_announcement_confirmation,
          style: TextStyle(
            color: const Color(0xFF64748B),
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(
              AppStrings.T.lbl_cancel,
              style: TextStyle(
                color: Get.theme.customColors.greyTextColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteAnnouncement(announcement.id);
            },
            child: Text(
              AppStrings.T.lbl_delete,
              style: TextStyle(
                color: Get.theme.customColors.red,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return const ShimmerList(
      itemCount: 4,
      itemWidget: ShimmerAnnouncementCard(),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    controller.fetchAnnouncements();
  }
}
