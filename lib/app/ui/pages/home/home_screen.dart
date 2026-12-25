// ignore_for_file: deprecated_member_use
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_business_card.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_heading_see_more.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/onesignal_service.dart';

class HomeScreen extends GetItHook<HomeController> {
  HomeScreen({super.key});

  final RxString selectedFilter = ''.obs;

  String get _username {
    final memberData = controller.profileData.value.memberData;
    final name = controller.profileCompleteData.value.data.username;
    if (name.isNotEmpty) {
      return name.getFormattedFullName(
        memberData?.fatherName,
        memberData?.surName,
      );
    }
    final profileName = memberData?.name ?? '';
    if (profileName.isNotEmpty) {
      return profileName.getFormattedFullName(
        memberData?.fatherName,
        memberData?.surName,
      );
    }
    return 'Member';
  }

  String get _userFirstName {
    final fullName = _username.trim();
    if (fullName.isEmpty || fullName == 'Member') return 'Member';
    final parts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.first : 'Member';
  }

  double get _completionPercentage {
    final raw = controller.profileCompleteData.value.data.completionPercentage;
    if (raw.isEmpty) return 0.0;
    return double.tryParse(raw.replaceAll('%', '').trim()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    // Refresh data when screen becomes visible and refresh is needed.
    // The controller shares requests already running and skips data loaded
    // moments ago, so a rebuild does not send duplicate requests.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.allMembers.isEmpty && !controller.isLoadingMembers.value) {
        controller.memberApi();
      }
      if (controller.businessData.value == null &&
          !controller.isLoadingBusiness.value) {
        controller.businessViewApi();
      }
      if (controller.registerVillageData.value == null &&
          !controller.isLoadingRegisterVillage.value) {
        controller.registerVillageApi();
      }
      if (controller.needsRefresh.value) {
        // Reset first, so the next rebuild does not start these again.
        controller.needsRefresh.value = false;
        controller.profileCompleteApi(force: true);
        controller.businessViewApi(force: true);
        controller.userProfileApi(force: true);
        controller.memberApi(force: true);
        controller.registerVillageApi(isRefresh: true);
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Get.theme.customColors.bgColor,
        body: RefreshIndicator(
          color: Get.theme.customColors.primaryColor,
          backgroundColor: Get.theme.customColors.white,
          onRefresh: () async {
            // In parallel: the spinner lasts as long as the slowest call,
            // not the sum of all five.
            await Future.wait([
              controller.profileCompleteApi(force: true),
              controller.businessViewApi(isRefresh: true),
              controller.userProfileApi(force: true),
              controller.memberApi(isRefresh: true),
              controller.registerVillageApi(isRefresh: true),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_buildHeaderAndProfile(), _homeContent(), Gap(12.h)],
            ),
          ),
        ),
      ),
    );
  }

  /// Top Navy Header containing greeting, logo, filter pills, and overlapping profile card
  Widget _buildHeaderAndProfile() {
    return Obx(() {
      final completion = _completionPercentage;
      final bool showProfile = completion < 100.0;

      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: showProfile ? 44.h : 0),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0646A8),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28.r),
                bottomRight: Radius.circular(28.r),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  top: 10.h,
                  bottom: showProfile ? 54.h : 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_buildTopBar(), Gap(18.h), _buildFilterPills()],
                ),
              ),
            ),
          ),
          if (showProfile)
            Positioned(
              left: 18.w,
              right: 18.w,
              bottom: 0,
              child: _buildProfileCard(),
            ),
        ],
      );
    });
  }

  /// Top bar with App Logo and Greeting ("Welcome, [First Name]")
  Widget _buildTopBar() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: 46.w,
          width: 46.w,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: CustomImageView(
            imagePath: AssetConstants.pngSplash,
            fit: BoxFit.contain,
          ),
        ),
        Gap(12.w),
        Expanded(
          child: Obx(() {
            final firstName = _userFirstName;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Welcome, $firstName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'Sabhaya Parivar Surat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  /// Horizontal filter pills row: Village, Members, Business with dynamic counts and tap selection
  Widget _buildFilterPills() {
    return Obx(() {
      final villageCount = controller.uniqueVillagesCount;
      final memberCount = controller.totalMembersCount;
      final businessCount = controller.totalBusinessCount;

      final filters = [
        {'key': 'Villages', 'label': 'Villages ($villageCount)'},
        {'key': 'Members', 'label': 'Members ($memberCount)'},
        {'key': 'Business', 'label': 'Business ($businessCount)'},
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: filters.map((item) {
            final key = item['key']!;
            final label = item['label']!;
            final isSelected = selectedFilter.value == key;

            return Padding(
              padding: EdgeInsets.only(right: 10.w),
              child: InkWell(
                onTap: () async {
                  selectedFilter.value = key;
                  if (key == 'Villages' || key == 'Village') {
                    await NavigationService.to.toNamed(
                      AppRoutes.villagesScreen,
                    );
                  } else if (key == 'Members') {
                    await NavigationService.to.toNamed(
                      AppRoutes.sabhayaParivarScreen,
                    );
                  } else if (key == 'Business') {
                    await NavigationService.to.toNamed(
                      AppRoutes.businessScreen,
                    );
                  }
                  // Reset selection when returning back to Home screen
                  selectedFilter.value = '';
                },
                borderRadius: BorderRadius.circular(22.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF47716)
                        : Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  /// Profile card design matching user reference (shown only when completion < 100%)
  Widget _buildProfileCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildProfilePicture(),
          Gap(10.w),
          Expanded(child: _buildProfileInfo()),
          Gap(6.w),
          _buildViewProfileButton(),
        ],
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Obx(() {
      final userProfileImg =
          controller.profileData.value.memberData?.profileImage;
      final completeProfileImg =
          controller.profileCompleteData.value.data.profileImage;
      final img = (userProfileImg != null && userProfileImg.trim().isNotEmpty)
          ? userProfileImg.trim()
          : (completeProfileImg != null && completeProfileImg.trim().isNotEmpty
                ? completeProfileImg.trim()
                : '');
      final bool hasImg =
          img.isNotEmpty && img != 'null' && !img.contains('icUser');

      return Container(
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFF47716), width: 1.5.w),
        ),
        child: ClipOval(
          child: hasImg
              ? CustomImageView(
                  imagePath: ApiEndPoint.resolveImageUrl(img),
                  fit: BoxFit.cover,
                )
              : CustomImageView(
                  imagePath: AssetConstants.svgUserApproval,
                  fit: BoxFit.contain,
                  color: const Color(0xFF0646A8),
                  margin: const EdgeInsets.all(4.0),
                ),
        ),
      );
    });
  }

  Widget _buildProfileInfo() {
    return Obx(() {
      final name = _username;
      final completion = _completionPercentage;

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFF202938),
              fontWeight: FontWeight.w600,
              fontSize: 15.5.sp,
            ),
          ),
          Gap(3.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildProfileCompletion(completion),
              Gap(5.w),
              Flexible(
                child: Text(
                  AppStrings.T.lbl_profile_completed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF28A928),
                    fontWeight: FontWeight.w500,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildProfileCompletion(double value) {
    final int displayVal = value.toInt();
    return Container(
      height: 18.w,
      width: 18.w,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 1.6,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(
              const Color(0xFF28A928).withOpacity(0.2),
            ),
          ),
          CircularProgressIndicator(
            value: (value <= 0 ? 0.0 : value / 100).clamp(0.0, 1.0),
            strokeWidth: 1.6,
            backgroundColor: Colors.transparent,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF28A928)),
          ),
          Text(
            '$displayVal',
            style: TextStyle(
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF28A928),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewProfileButton() {
    return InkWell(
      onTap: () {
        NavigationService.to.toNamed(AppRoutes.viewProfileScreen)?.then((
          value,
        ) {
          controller.profileCompleteApi(force: true);
          controller.userProfileApi(force: true);
        });
      },
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFF0646A8),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              AppStrings.T.lbl_view_profile,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(4.w),
            Icon(
              Icons.keyboard_double_arrow_right_rounded,
              color: Colors.white,
              size: 15.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeContent() {
    return Column(
      children: [
        Gap(16.h),
        _businessSection(),
        Gap(20.h),
        _announcementsSection(),
      ],
    );
  }

  Widget _businessSection() {
    return Obx(() {
      final advertisements =
          controller.businessData.value?.results?.advertisements ?? [];

      if (controller.isLoadingBusiness.value && advertisements.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w),
              child: HeadingSeeMore(
                title: AppStrings.T.lbl_businesses,
                showSeeMore: false,
              ),
            ),
            Gap(10.h),
            SizedBox(
              height: 256.h,
              child: ShimmerList(
                itemCount: 2,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemBuilder: (context, index) =>
                    const ShimmerHorizontalBusinessCard(),
              ),
            ),
          ],
        );
      }

      if (advertisements.isEmpty) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w),
            child: HeadingSeeMore(
              title: AppStrings.T.lbl_businesses,
              onSeeMore: () {
                NavigationService.to.toNamed(AppRoutes.businessScreen);
              },
            ),
          ),
          Gap(10.h),
          Container(
            height: 256.h,
            color: Colors.transparent,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: advertisements.length,
              itemBuilder: (context, index) {
                final business = advertisements[index];
                final isOwner = controller.isBusinessOwner(business);
                return Padding(
                  padding: EdgeInsets.only(
                    right: index == advertisements.length - 1 ? 0 : 12.w,
                  ),
                  child: BusinessCard(
                    width: 320.w,
                    businessId: business.id,
                    isOwner: isOwner,
                    businessBg:
                        (business.banner.isEmpty || business.banner == '')
                        ? Assets.images.png.other.pngBusinessBg.path
                        : ApiEndPoint.resolveImageUrl(business.banner),
                    profileImage:
                        (business.profile.isEmpty ||
                            business.profile == '' ||
                            business.profile.contains('icUser'))
                        ? AssetConstants.svgUserApproval
                        : ApiEndPoint.resolveImageUrl(business.profile),
                    businessName: business.businessName.isNotEmpty
                        ? business.businessName
                        : business.name,
                    ownerName: business.name,
                    address: business.village,
                    phoneNumber: business.phone,
                    whatsappNumber: business.whatsapp,
                    onTap: () {
                      NavigationService.to.toNamed(
                        AppRoutes.businessDetailsScreen,
                        arguments: business,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _announcementsSection() {
    final settingController = getIt<SettingController>();

    return Obx(() {
      final announcements = settingController.announcements;

      if (settingController.isLoadingAnnouncements.value &&
          announcements.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w),
              child: HeadingSeeMore(
                title: AppStrings.T.lbl_announcements,
                showSeeMore: false,
              ),
            ),
            Gap(10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: const ShimmerAnnouncementCard(),
            ),
          ],
        );
      }

      if (announcements.isEmpty) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w),
            child: HeadingSeeMore(
              title: AppStrings.T.lbl_announcements,
              showSeeMore: false,
            ),
          ),
          Gap(10.h),
          CarouselSlider.builder(
            itemCount: announcements.length,
            itemBuilder: (context, index, realIndex) {
              final announcement = announcements[index];
              return _buildAnnouncementCard(announcement);
            },
            options: CarouselOptions(
              height: 240.h,
              viewportFraction: 0.92,
              enlargeCenterPage: true,
              enableInfiniteScroll: announcements.length > 1,
              autoPlay: announcements.length > 1,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildAnnouncementCard(announcement) {
    final isImageEmpty =
        announcement.image == null || announcement.image.isEmpty;

    final String resolvedImage = isImageEmpty
        ? Assets.images.png.other.pngBusinessBg.path
        : ApiEndPoint.resolveImageUrl(announcement.image);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Get.theme.customColors.white ?? Colors.white,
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Image
            Expanded(
              child: CustomImageView(
                width: double.infinity,
                fit: BoxFit.cover,
                imagePath: resolvedImage,
                onTap: () => CustomImagePreview.show(imagePath: resolvedImage),
              ),
            ),
            // Details Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    announcement.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          Get.theme.customColors.black ??
                          const Color(0xFF202938),
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5.sp,
                    ),
                  ),
                  Gap(3.h),
                  Row(
                    children: [
                      CustomImageView(
                        imagePath: AssetConstants.svgCalendar,
                        height: 14.sp,
                        width: 14.sp,
                        color: const Color(0xFF64748B),
                      ),
                      Gap(5.w),
                      Text(
                        AppDateUtils.format(announcement.date),
                        style: TextStyle(
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                          fontSize: 11.5.sp,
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
                              getIt<SettingController>().fetchAnnouncements(force: true);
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
                              color: const Color(0xFF0646A8),
                            ),
                          ),
                        ),
                        Gap(6.w),
                        GestureDetector(
                          onTap: () {
                            Get.dialog(
                              AlertDialog(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                title: Text(
                                  AppStrings.T.lbl_delete_announcement,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF202938),
                                  ),
                                ),
                                content: Text(
                                  AppStrings
                                      .T
                                      .lbl_delete_announcement_confirmation,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Get.back(),
                                    child: Text(
                                      AppStrings.T.lbl_cancel,
                                      style: TextStyle(
                                        color: const Color(0xFF64748B),
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Get.back();
                                      getIt<SettingController>()
                                          .deleteAnnouncement(announcement.id);
                                    },
                                    child: Text(
                                      AppStrings.T.lbl_delete,
                                      style: TextStyle(
                                        color: const Color(0xFFDC2626),
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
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
      ),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    controller.profileCompleteApi();
    // Shared with any profile request already running, so no duplicate.
    // Needed when this controller was created before sign-in.
    controller.userProfileApi();
    controller.businessViewApi();
    controller.checkAppVersion();
    // Fetch announcements from SettingController
    getIt<SettingController>().fetchAnnouncements();

    // Send OneSignal ID to backend
    _sendOneSignalId();
  }

  /// Send OneSignal ID to backend server
  void _sendOneSignalId() {
    OneSignalService.syncPlayerIdWithBackend();
  }
}
