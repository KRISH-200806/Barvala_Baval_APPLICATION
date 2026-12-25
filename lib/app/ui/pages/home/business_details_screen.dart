import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/businessModel/all_business_get_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';
import 'package:url_launcher/url_launcher.dart';

class BusinessDetailsScreen extends GetItHook<HomeController> {
  const BusinessDetailsScreen({super.key});

  Advertisement _resolveBusiness(
    dynamic args,
    Map<String, String?>? parameters,
  ) {
    if (args is Advertisement) {
      return args;
    }
    if (args is Map) {
      try {
        return Advertisement.fromJson(Map<String, dynamic>.from(args));
      } catch (_) {}
    }

    String? searchId;
    if (args is String) {
      searchId = args.trim();
    } else if (args is int) {
      searchId = args.toString();
    } else if (parameters != null && parameters['id'] != null) {
      searchId = parameters['id']!.trim();
    } else if (Get.parameters['id'] != null) {
      searchId = Get.parameters['id']!.trim();
    }

    final allAds = [
      ...?controller.businessData.value?.results?.advertisements,
      ...?controller.filteredBusinessData.value?.results?.advertisements,
      ...controller.masterAdvertisements,
    ];

    if (searchId != null && searchId.isNotEmpty) {
      for (final ad in allAds) {
        if (ad.id == searchId) return ad;
      }
    }

    try {
      if (args != null && args is! int && args is! String) {
        final json = (args as dynamic).toJson();
        if (json is Map) {
          return Advertisement.fromJson(Map<String, dynamic>.from(json));
        }
      }
    } catch (_) {}

    if (allAds.isNotEmpty) {
      return allAds.first;
    }

    return Advertisement(
      id: '',
      name: '',
      village: '',
      userMobile: '',
      profile: '',
      businessName: '',
      address: '',
      category: '',
      subCategory: '',
      phone: '',
      whatsapp: '',
      banner: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final Advertisement business = _resolveBusiness(
      Get.arguments,
      Get.parameters,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: _buildAppBar(context, business),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(business),
            Transform.translate(
              offset: Offset(0, -20.h),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMainBusinessCard(business),
                    Gap(20.h),
                    _buildSectionHeader('BUSINESS INFO'),
                    _buildBusinessInfoCard(business),
                    Gap(20.h),
                    _buildSectionHeader('OWNER'),
                    _buildOwnerCard(business),
                    Gap(20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    Advertisement business,
  ) {
    final categoryText = business.category.isNotEmpty
        ? business.category
        : (business.businessName.isNotEmpty
              ? business.businessName
              : 'Business');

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
                  AppStrings.T.lbl_business_details,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Text(
                  '$categoryText · બિઝનેસ વિગત',
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (!controller.isBusinessOwner(business))
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              Icons.more_vert_rounded,
              size: 24.sp,
              color: const Color(0xFF202938),
            ),
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            onSelected: (value) {
              if (value == 'report') {
                _showReportBusinessDialog(context, business);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'report',
                height: 40.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.report_problem_outlined,
                      size: 20.sp,
                      color: const Color(0xFFDC2626),
                    ),
                    Gap(10.w),
                    Text(
                      'Report Business',
                      style: TextStyle(
                        color: const Color(0xFFDC2626),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        Gap(12.w),
      ],
    );
  }

  Widget _buildBanner(Advertisement business) {
    final bannerPath = (business.banner.isEmpty || business.banner == '')
        ? Assets.images.png.other.pngBusinessBg.path
        : ApiEndPoint.resolveImageUrl(business.banner);

    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 0),
      child: Hero(
        tag: 'business_banner_${business.id}',
        child: GestureDetector(
          onTap: () => CustomImagePreview.show(
            imagePath: bannerPath,
            heroTag: 'business_banner_${business.id}',
          ),
          child: Container(
            height: 170.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: CustomImageView(imagePath: bannerPath, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainBusinessCard(Advertisement business) {
    final personInitials = _getInitials(
      business.name.isNotEmpty ? business.name : business.businessName,
    );
    final hasProfileImage =
        business.profile.isNotEmpty &&
        business.profile != '' &&
        !business.profile.contains('default');
    final resolvedProfilePath = hasProfileImage
        ? ApiEndPoint.resolveImageUrl(business.profile)
        : '';

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Avatar + Person Name + Village Subtitle
          Row(
            children: [
              Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E8),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFFFFF4E8).withValues(alpha: 0.4),
                    width: 1.w,
                  ),
                ),
                alignment: Alignment.center,
                child: resolvedProfilePath.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(11.r),
                        child: CustomImageView(
                          imagePath: resolvedProfilePath,
                          width: 46.w,
                          height: 46.w,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Text(
                        personInitials,
                        style: TextStyle(
                          color: const Color(0xFFF47716),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name.isNotEmpty
                          ? business.name
                          : (business.businessName.isNotEmpty
                                ? business.businessName
                                : 'Name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF202938),
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (business.village.isNotEmpty ||
                        business.category.isNotEmpty) ...[
                      Gap(2.h),
                      Text(
                        business.village.isNotEmpty
                            ? business.village
                            : business.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Gap(14.h),

          // 2. Action Buttons (Call now + WhatsApp + Save Contact)
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _launchPhoneDialer(business.phone),
                  child: Container(
                    height: 38.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0646A8),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomImageView(
                          imagePath: AssetConstants.svgPhoneIcon,
                          height: 15.w,
                          width: 15.w,
                          color: Colors.white,
                        ),
                        Gap(4.w),
                        Text(
                          'Call',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: GestureDetector(
                  onTap: () => _launchWhatsApp(
                    business.whatsapp.isNotEmpty
                        ? business.whatsapp
                        : business.phone,
                  ),
                  child: Container(
                    height: 38.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F9EB),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomImageView(
                          imagePath: AssetConstants.svgWhatsappIcon,
                          height: 17.w,
                          width: 17.w,
                        ),
                        Gap(4.w),
                        Text(
                          'WhatsApp',
                          style: TextStyle(
                            color: const Color(0xFF28A928),
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: GestureDetector(
                  onTap: () => _saveContact(business),
                  child: Container(
                    height: 38.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF5FF),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomImageView(
                          imagePath: AssetConstants.svgSaveContact,
                          height: 16.w,
                          width: 16.w,
                          color: const Color(0xFF0646A8),
                        ),
                        Gap(4.w),
                        Text(
                          'Save',
                          style: TextStyle(
                            color: const Color(0xFF0646A8),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 6.h),
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF64748B),
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildBusinessInfoCard(Advertisement business) {
    final businessNameDisplay = business.businessName.isNotEmpty
        ? business.businessName
        : business.name;
    final phoneDisplay = business.phone.isNotEmpty
        ? (business.phone.startsWith('+91')
              ? business.phone
              : '+91 ${business.phone}')
        : '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Column(
          children: [
            if (businessNameDisplay.isNotEmpty) ...[
              _buildInfoRow(label: 'Name', value: businessNameDisplay),
              _buildDivider(),
            ],
            if (business.category.isNotEmpty) ...[
              _buildInfoRow(label: 'Category', value: business.category),
              _buildDivider(),
            ],
            if (business.subCategory.isNotEmpty) ...[
              _buildInfoRow(label: 'S-Category', value: business.subCategory),
              _buildDivider(),
            ],
            if (phoneDisplay.isNotEmpty) ...[
              _buildInfoRow(label: 'Phone', value: phoneDisplay),
              _buildDivider(),
            ],
            if (business.village.isNotEmpty) ...[
              _buildInfoRow(label: 'Village', value: business.village),
              _buildDivider(),
            ],
            if (business.address.isNotEmpty) ...[
              _buildInfoRow(
                label: 'Address',
                value: business.address,
                isAddress: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    bool isAddress = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90.w,
            child: Text(
              label,
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Gap(8.w),
          Expanded(
            child: GestureDetector(
              onTap: isAddress ? () => _launchGoogleMaps(value) : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        color: isAddress
                            ? (Get.theme.customColors.primaryColor ??
                                  const Color(0xFF0646A8))
                            : const Color(0xFF202938),
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
                  if (isAddress) ...[
                    Gap(6.w),
                    CustomImageView(
                      imagePath: AssetConstants.icLocation1,
                      height: 16.sp,
                      width: 16.sp,
                      color:
                          Get.theme.customColors.primaryColor ??
                          const Color(0xFF0646A8),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFF8FAFC));
  }

  Widget _buildOwnerCard(Advertisement business) {
    final initials = _getInitials(business.name);
    final hasProfile =
        business.profile.isNotEmpty &&
        business.profile != '' &&
        !business.profile.contains('default');
    final profilePath = hasProfile
        ? ApiEndPoint.resolveImageUrl(business.profile)
        : '';

    return GestureDetector(
      onTap: () {
        String targetUserId = (business.userId ?? '').trim();

        if (targetUserId.isEmpty) {
          final membersList = controller.masterMembers.isNotEmpty
              ? controller.masterMembers
              : controller.allMembers;
          final cleanBizName = business.name.trim().toLowerCase();
          final cleanBizPhone = business.userMobile.replaceAll(
            RegExp(r'\D'),
            '',
          );

          final match = membersList.firstWhereOrNull((m) {
            final mCleanPhone = (m.phoneNumber ?? '').toString().replaceAll(
              RegExp(r'\D'),
              '',
            );
            if (cleanBizPhone.isNotEmpty &&
                mCleanPhone.isNotEmpty &&
                mCleanPhone == cleanBizPhone) {
              return true;
            }
            final mFullName = (m.name ?? '')
                .toString()
                .getFormattedFullName(
                  (m.fatherName ?? '').toString(),
                  (m.surName ?? '').toString(),
                )
                .trim()
                .toLowerCase();
            if (cleanBizName.isNotEmpty &&
                (mFullName == cleanBizName ||
                    (m.name ?? '').toString().trim().toLowerCase() ==
                        cleanBizName)) {
              return true;
            }
            return false;
          });

          if (match != null) {
            targetUserId = match.id;
          }
        }

        final targetBusiness =
            (targetUserId.isNotEmpty &&
                (business.userId == null || business.userId!.isEmpty))
            ? business.copyWith(userId: targetUserId)
            : business;

        Get.toNamed(AppRoutes.memberDetailsScreen, arguments: targetBusiness);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19.r,
              backgroundColor: const Color(0xFFEFF5FF),
              backgroundImage: profilePath.isNotEmpty
                  ? NetworkImage(profilePath)
                  : null,
              child: profilePath.isEmpty
                  ? Text(
                      initials,
                      style: TextStyle(
                        color: const Color(0xFF0646A8),
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : null,
            ),
            Gap(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    business.name.isNotEmpty ? business.name : 'Owner',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF202938),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Gap(1.5.h),
                  Text(
                    business.village.isNotEmpty
                        ? business.village
                        : 'Sabhaya Parivar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15.sp,
              color: const Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return 'SP';
    final parts = cleanName.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final first = parts[0].isNotEmpty ? parts[0][0] : '';
      final second = parts[1].isNotEmpty ? parts[1][0] : '';
      return (first + second).toUpperCase();
    } else if (cleanName.length >= 2) {
      return cleanName.substring(0, 2).toUpperCase();
    } else {
      return cleanName.toUpperCase();
    }
  }

  void _launchPhoneDialer(String phoneNumber) async {
    if (phoneNumber.trim().isEmpty) return;
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (_) {}
  }

  void _launchWhatsApp(String phoneNumber) async {
    if (phoneNumber.trim().isEmpty) return;
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri whatsappUri = Uri.parse('https://wa.me/$cleanNumber');
    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  static const _contactChannel = MethodChannel(
    'com.sabhayaparivar.app/contacts',
  );

  void _saveContact(Advertisement business) async {
    final name = business.name.isNotEmpty
        ? business.name
        : (business.businessName.isNotEmpty
              ? business.businessName
              : 'Contact');
    final phone = business.phone.isNotEmpty
        ? business.phone
        : business.whatsapp;
    if (phone.trim().isEmpty) return;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _contactChannel.invokeMethod('addContact', {
          'name': name.trim(),
          'phone': phone.trim(),
          'email': '',
          'address': business.address,
        });
      } catch (e) {
        controller.copyToClipboard(phone);
        AppSnackbar.showSuccess(
          title: AppStrings.T.lbl_success,
          message: 'Phone number copied to clipboard',
        );
      }
    } else {
      final Uri contactUri = Uri(scheme: 'tel', path: phone);
      try {
        if (await canLaunchUrl(contactUri)) {
          await launchUrl(contactUri);
        }
      } catch (_) {
        controller.copyToClipboard(phone);
      }
    }
  }

  void _launchGoogleMaps(String address) async {
    await MapLauncher.launchMap(address);
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {}

  void _showReportBusinessDialog(BuildContext context, Advertisement business) {
    showReportBusinessDialog(
      context,
      businessId: business.id,
      isOwner: controller.isBusinessOwner(business),
    );
  }
}
