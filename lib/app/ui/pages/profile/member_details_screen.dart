import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sabhaya_parivar/app/data/models/businessModel/all_business_get_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/member_details_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/profile_model.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/ui/widgets/block_user_dialog.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_business_card.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:url_launcher/url_launcher.dart';

class MemberDetailsScreen extends GetItHook<HomeController> {
  const MemberDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Obx(() {
        final memberData = controller.memberDetailsData.value?.userData;

        if (memberData == null) {
          return _buildLoadingSkeleton();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFFFFFFF),
          body: _buildBody(memberData),
        );
      }),
    );
  }

  Widget _buildBody(MemberDetailsData? memberData) {
    if (memberData == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 24.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dark Teal Header with Horizontal Profile Details
          _buildHeader(memberData),
          Gap(16.h),

          // Main Content (Action Buttons, Personal Info, Village/Address, Businesses)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3 Action Buttons Card (Call, WhatsApp, Save)
                _buildActionButtonsCard(memberData),
                Gap(20.h),

                // 1. Personal Information Box (with Address)
                _buildPersonalDetailsCard(memberData),
                Gap(20.h),

                // 2. Village Details Box
                _buildVillageDetailsCard(memberData),
                Gap(20.h),

                // Business Listings Section (if any)
                _buildBusinessCardList(memberData),
                Gap(20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Top Header with dark teal background, custom navigation buttons, and horizontal profile info
  Widget _buildHeader(MemberDetailsData memberData) {
    final profilePath = ApiEndPoint.resolveImageUrl(memberData.profileImage);
    final String initials =
        '${memberData.name.isNotEmpty ? memberData.name[0] : ''}${memberData.surName.isNotEmpty ? memberData.surName[0] : ''}'
            .toUpperCase();

    final locationParts = <String>[];
    if (memberData.village.isNotEmpty) {
      locationParts.add(
        memberData.village +
            (memberData.subDivision.isNotEmpty
                ? ' (${memberData.subDivision})'
                : ''),
      );
    }
    if (memberData.district.isNotEmpty &&
        memberData.district != memberData.village) {
      locationParts.add(memberData.district);
    }
    final locationText = locationParts.join(' · ');

    final primaryTeal =
        Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8);

    final initialsWidget = Center(
      child: Text(
        initials.isNotEmpty
            ? initials
            : (memberData.name.isNotEmpty
                  ? memberData.name[0].toUpperCase()
                  : 'U'),
        style: TextStyle(
          color: primaryTeal,
          fontSize: 28.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final hasBloodGroup =
        memberData.bloodGroup.trim().isNotEmpty &&
        memberData.bloodGroup.trim().toLowerCase() != 'null';

    final currentUserId = getIt<SharedPreferences>().userId;
    final isSelf =
        memberData.id == currentUserId ||
        (controller.profileData.value.memberData != null &&
            memberData.id == controller.profileData.value.memberData!.id) ||
        (memberData.phoneNumber.isNotEmpty &&
            memberData.phoneNumber ==
                controller.profileData.value.memberData?.phoneNumber);

    return Container(
      width: double.infinity,
      color: primaryTeal,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Navigation Bar (Clean Back Button only, Share removed)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button (Clean Icon without background box)
                  GestureDetector(
                    onTap: () {
                      FocusScope.of(Get.context!).unfocus();
                      NavigationService.to.back();
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 4.h,
                        horizontal: 2.w,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 25.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // Top 3-Dots Popup Menu (only shown for other members)
                  if (!isSelf)
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.more_vert_rounded,
                        size: 24.sp,
                        color: Colors.white,
                      ),
                      color: Colors.white,
                      surfaceTintColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      onSelected: (value) {
                        if (value == 'block') {
                          _showBlockMemberConfirmationDialog(
                            Get.context!,
                            memberData.name,
                          );
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem<String>(
                          value: 'block',
                          height: 40.h,
                          child: Row(
                            children: [
                              Icon(
                                Icons.block_rounded,
                                size: 20.sp,
                                color: const Color(0xFFDC2626),
                              ),
                              Gap(10.w),
                              Text(
                                'Block Member',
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
                ],
              ),
            ),

            // Horizontal Profile Info Row (Avatar on left, Name/Location/Badges on right)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 14.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Circular Avatar
                  GestureDetector(
                    onTap: () {
                      if (profilePath.isNotEmpty) {
                        CustomImagePreview.showCircle(
                          imagePath: profilePath,
                          heroTag: 'member_profile_${memberData.id}',
                          isPrimaryBorder: true,
                        );
                      } else {
                        final String avatarInitials = initials.isNotEmpty
                            ? initials
                            : (memberData.name.isNotEmpty
                                  ? memberData.name[0].toUpperCase()
                                  : 'U');
                        CustomImagePreview.showCircle(
                          heroTag: 'member_profile_${memberData.id}',
                          isPrimaryBorder: true,
                          customWidget: Center(
                            child: Text(
                              avatarInitials,
                              style: TextStyle(
                                color: primaryTeal,
                                fontSize: 72.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 82.w,
                      height: 82.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10.r,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Hero(
                        tag: 'member_profile_${memberData.id}',
                        child: ClipOval(
                          child: profilePath.isNotEmpty
                              ? CustomImageView(
                                  imagePath: profilePath,
                                  fit: BoxFit.cover,
                                  errorWidget: initialsWidget,
                                )
                              : initialsWidget,
                        ),
                      ),
                    ),
                  ),
                  Gap(16.w),

                  // Name + Location + Badges
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Member Full Name
                        Text(
                          memberData.name.getFormattedFullName(
                            memberData.fatherName,
                            memberData.surName,
                          ),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 19.sp,
                            letterSpacing: -0.3,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // Location Subtitle
                        if (locationText.isNotEmpty) ...[
                          Gap(3.h),
                          Text(
                            locationText,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],

                        // Badges Row (Blood Group + Volunteer/Committee)
                        if (hasBloodGroup || memberData.isVolunteer) ...[
                          Gap(8.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 6.h,
                            children: [
                              // Blood Group Badge (Orange Pill)
                              if (hasBloodGroup)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF47716),
                                    borderRadius: BorderRadius.circular(20.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFFF47716,
                                        ).withValues(alpha: 0.3),
                                        blurRadius: 4.r,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'Blood ${memberData.bloodGroup}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),

                              // Volunteer / Committee Badge (Translucent Teal Pill)
                              if (memberData.isVolunteer)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Text(
                                    AppStrings.T.lbl_volunteers,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3 Action Buttons Card (Call, WhatsApp, Save)
  Widget _buildActionButtonsCard(MemberDetailsData memberData) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Call Button (Matching Home Screen Icon)
          Expanded(
            child: _buildActionButton(
              iconAsset: AssetConstants.svgPhoneIcon,
              label: AppStrings.T.lbl_call,
              iconColor:
                  Get.theme.customColors.primaryColor ??
                  const Color(0xFF0646A8),
              bgColor: const Color(0xFFEFF5FF),
              onTap: () => _launchPhoneDialer(memberData.phoneNumber),
            ),
          ),
          Container(height: 34.h, width: 1.w, color: const Color(0xFFE2E8F0)),

          // 2. WhatsApp Button (Matching Home Screen Icon)
          Expanded(
            child: _buildActionButton(
              iconAsset: AssetConstants.svgWhatsappIcon,
              label: 'WhatsApp',
              bgColor: const Color(0xFFF0F9EB),
              onTap: () => _launchWhatsApp(memberData.phoneNumber),
            ),
          ),
          Container(height: 34.h, width: 1.w, color: const Color(0xFFE2E8F0)),

          // 3. Save Contact Button
          Expanded(
            child: _buildActionButton(
              iconAsset: AssetConstants.svgProfileSaveIcon,
              label: 'Save Contact',
              iconColor: const Color(0xFF0646A8),
              bgColor: const Color(0xFFEFF5FF),
              onTap: () => _saveContact(
                firstName: memberData.name,
                surname: memberData.fatherName,
                phone: memberData.phoneNumber,
                email: memberData.email,
                address: memberData.village,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    IconData? icon,
    String? iconAsset,
    required String label,
    Color? iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: iconAsset != null
                      ? CustomImageView(
                          imagePath: iconAsset,
                          height: 22.w,
                          width: 22.w,
                          color: iconColor,
                        )
                      : Icon(
                          icon,
                          color: iconColor ?? const Color(0xFF202938),
                          size: 22.sp,
                        ),
                ),
              ),
              Gap(6.h),
              Text(
                label,
                style: TextStyle(
                  color: const Color(0xFF202938),
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section 1: Personal Details Card (Box 1)
  Widget _buildPersonalDetailsCard(MemberDetailsData memberData) {
    final List<Widget> rows = [];

    // Mobile Number
    if (memberData.phoneNumber.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_mobile_no,
          value: _formatDisplayPhoneNumber(memberData.phoneNumber),
          rawValue: memberData.phoneNumber,
          isPhone: true,
        ),
      );
    }

    // Email
    if (memberData.email.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_email,
          value: memberData.email,
          isEmail: true,
        ),
      );
    }

    // Gender
    if (memberData.genderDisplay.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_gender,
          value: memberData.genderDisplay,
        ),
      );
    }

    // Blood Group
    if (memberData.bloodGroup.trim().isNotEmpty &&
        memberData.bloodGroup.trim().toLowerCase() != 'null') {
      rows.add(
        _buildDetailRow(label: 'Blood Group', value: memberData.bloodGroup),
      );
    }

    // Date of Birth
    if (memberData.dateOfBirth.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: 'Date of Birth',
          value: AppDateUtils.format(memberData.dateOfBirth),
        ),
      );
    }

    // Education
    if (memberData.education.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_education,
          value: memberData.education,
        ),
      );
    }

    // Address (Only show if a valid, distinct resident address was provided)
    if (_hasValidResidentAddress(memberData)) {
      rows.add(
        _buildDetailRow(
          label: 'Address',
          value: memberData.residentAddress,
          isAddress: true,
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('PERSONAL · વ્યક્તિગત'),
        Gap(8.h),
        _buildCardContainer(rows),
      ],
    );
  }

  /// Returns true only if the member has a real, distinct resident address
  /// that is not empty and not identical to their native village / taluka / district info.
  bool _hasValidResidentAddress(MemberDetailsData memberData) {
    final rawAddress = memberData.residentAddress.trim();
    if (rawAddress.isEmpty) return false;

    final lowerAddress = rawAddress.toLowerCase();
    if (lowerAddress == 'null' ||
        lowerAddress == 'n/a' ||
        lowerAddress == '-' ||
        lowerAddress == 'na') {
      return false;
    }

    String normalize(String s) =>
        s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    final normAddress = normalize(rawAddress);
    if (normAddress.isEmpty) return false;

    final normVillage = normalize(memberData.village);

    // If address is simply the village name
    if (normVillage.isNotEmpty && normAddress == normVillage) return false;

    // Combinations of native village data that represent village-fallback address
    final comboAll = normalize(
      '${memberData.village}${memberData.subDivision}${memberData.district}',
    );
    final comboVillageDistrict = normalize(
      '${memberData.village}${memberData.district}',
    );
    final comboVillageSubDiv = normalize(
      '${memberData.village}${memberData.subDivision}',
    );
    final comboSubDivDistrict = normalize(
      '${memberData.subDivision}${memberData.district}',
    );

    if ((comboAll.isNotEmpty && normAddress == comboAll) ||
        (comboVillageDistrict.isNotEmpty &&
            normAddress == comboVillageDistrict) ||
        (comboVillageSubDiv.isNotEmpty && normAddress == comboVillageSubDiv) ||
        (comboSubDivDistrict.isNotEmpty &&
            normAddress == comboSubDivDistrict)) {
      return false;
    }

    if (normAddress == '${comboAll}gujarat' ||
        normAddress == '${comboAll}gujaratindia' ||
        normAddress == '${comboVillageDistrict}gujarat') {
      return false;
    }

    return true;
  }

  /// Section 2: Village / Location Details Card (Box 2)
  Widget _buildVillageDetailsCard(MemberDetailsData memberData) {
    final List<Widget> rows = [];

    // Village
    if (memberData.village.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_village,
          value: memberData.village,
        ),
      );
    }

    // Sub-Division / Taluka
    if (memberData.subDivision.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_sub_division,
          value: memberData.subDivision,
        ),
      );
    }

    // District
    if (memberData.district.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_district,
          value: memberData.district,
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('VILLAGE · મૂળ ગામ'),
        Gap(8.h),
        _buildCardContainer(rows),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF64748B),
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildCardContainer(List<Widget> rows) {
    List<Widget> childrenWithDividers = [];
    for (int i = 0; i < rows.length; i++) {
      if (i > 0) {
        childrenWithDividers.add(_buildDivider());
      }
      childrenWithDividers.add(rows[i]);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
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
        children: childrenWithDividers,
      ),
    );
  }

  /// Clean row with label on left (fixed width) and value on right (same start position)
  Widget _buildDetailRow({
    required String label,
    required String value,
    String? rawValue,
    bool isPhone = false,
    bool isEmail = false,
    bool isAddress = false,
    int? maxLines = 2,
  }) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    final isClickable = isPhone || isEmail || isAddress;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Label with fixed width so all answers start at the exact same point
          SizedBox(
            width: 105.w,
            child: Text(
              label,
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Gap(20.w),
          // Right: Value (Answer starts at the same horizontal position)
          Expanded(
            child: GestureDetector(
              onTap: isClickable
                  ? () {
                      final targetVal = rawValue ?? value;
                      if (isPhone) {
                        _launchPhoneDialer(targetVal);
                      } else if (isEmail) {
                        _launchEmail(targetVal);
                      } else if (isAddress) {
                        _launchGoogleMaps(targetVal);
                      }
                    }
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.start,
                      maxLines: maxLines,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isAddress
                            ? (Get.theme.customColors.primaryColor ??
                                  const Color(0xFF0646A8))
                            : const Color(0xFF202938),
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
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

  /// Formats phone numbers nicely: Adds +91 for 10-digit Indian numbers, keeps international codes if present
  String _formatDisplayPhoneNumber(String phone) {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('+')) {
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('91') && digits.length == 12) {
        final mobile = digits.substring(2);
        return '+91 ${mobile.substring(0, 5)} ${mobile.substring(5)}';
      }
      return trimmed;
    }

    final digits = trimmed.replaceAll(RegExp(r'\D'), '');

    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }

    if (digits.length == 11 && digits.startsWith('0')) {
      final mobile = digits.substring(1);
      return '+91 ${mobile.substring(0, 5)} ${mobile.substring(5)}';
    }

    if (digits.length == 12 && digits.startsWith('91')) {
      final mobile = digits.substring(2);
      return '+91 ${mobile.substring(0, 5)} ${mobile.substring(5)}';
    }

    if (digits.length > 10) {
      return '+$digits';
    }

    return trimmed;
  }

  Widget _buildDivider() {
    return Divider(height: 1.h, thickness: 1.h, color: const Color(0xFFF8FAFC));
  }

  List<Advertisement> _getAllBusinessesForMember(MemberDetailsData memberData) {
    final Map<dynamic, Advertisement> businessMap = {};

    // 1. Add all from memberData.businessDetails
    for (final b in memberData.businessDetails) {
      final adObj = Advertisement(
        id: b.businessId,
        userId: memberData.id,
        name: memberData.name.getFormattedFullName(
          memberData.fatherName,
          memberData.surName,
        ),
        village: memberData.village,
        userMobile: memberData.phoneNumber,
        profile: b.profile.isNotEmpty ? b.profile : memberData.profileImage,
        businessName: b.name,
        address: b.address,
        category: b.category,
        subCategory: b.subCategory,
        phone: b.phone,
        whatsapp: b.whatsapp,
        banner: b.banner,
      );
      final key = b.businessId.isNotEmpty
          ? b.businessId
          : b.name.trim().toLowerCase();
      businessMap[key] = adObj;
    }

    // 2. Query all advertisements in businessData and filteredBusinessData
    final allAds = <Advertisement>[
      ...?controller.businessData.value?.results?.advertisements,
      ...?controller.filteredBusinessData.value?.results?.advertisements,
    ];

    // Normalize member comparison keys
    final memberId = memberData.id;
    final cleanMemberPhone = memberData.phoneNumber.replaceAll(
      RegExp(r'\D'),
      '',
    );
    final memberPhoneLast10 = cleanMemberPhone.length >= 10
        ? cleanMemberPhone.substring(cleanMemberPhone.length - 10)
        : cleanMemberPhone;

    final memberFullName = memberData.name
        .getFormattedFullName(memberData.fatherName, memberData.surName)
        .trim()
        .toLowerCase();
    final memberFirstName = memberData.name.trim().toLowerCase();
    final memberVillage = memberData.village.trim().toLowerCase();

    for (final ad in allAds) {
      bool isMatch = false;

      // Match by userId
      if (memberId.isNotEmpty &&
          ad.userId != null &&
          ad.userId!.isNotEmpty &&
          ad.userId == memberId) {
        isMatch = true;
      }

      // Match by phone number (userMobile, phone, or whatsapp)
      if (!isMatch &&
          memberPhoneLast10.isNotEmpty &&
          memberPhoneLast10.length >= 8) {
        final adUserMobile = ad.userMobile.replaceAll(RegExp(r'\D'), '');
        final adPhone = ad.phone.replaceAll(RegExp(r'\D'), '');
        final adWhatsapp = ad.whatsapp.replaceAll(RegExp(r'\D'), '');

        if ((adUserMobile.length >= 10 &&
                adUserMobile.endsWith(memberPhoneLast10)) ||
            (adPhone.length >= 10 && adPhone.endsWith(memberPhoneLast10)) ||
            (adWhatsapp.length >= 10 &&
                adWhatsapp.endsWith(memberPhoneLast10))) {
          isMatch = true;
        }
      }

      // Match by owner name
      if (!isMatch && memberFullName.isNotEmpty) {
        final adOwnerName = ad.name.trim().toLowerCase();
        if (adOwnerName.isNotEmpty) {
          if (adOwnerName == memberFullName ||
              (memberFirstName.isNotEmpty && adOwnerName == memberFirstName) ||
              memberFullName.contains(adOwnerName) ||
              adOwnerName.contains(memberFullName)) {
            final adVillage = ad.village.trim().toLowerCase();
            if (memberVillage.isEmpty ||
                adVillage.isEmpty ||
                memberVillage == adVillage ||
                memberVillage.contains(adVillage) ||
                adVillage.contains(memberVillage)) {
              isMatch = true;
            }
          }
        }
      }

      // Match by business ID already in memberData.businessDetails
      if (!isMatch &&
          memberData.businessDetails.any(
            (b) => b.businessId == ad.id && ad.id.isNotEmpty,
          )) {
        isMatch = true;
      }

      if (isMatch) {
        final key = ad.id.isNotEmpty
            ? ad.id
            : (ad.businessName.isNotEmpty ? ad.businessName : ad.name)
                  .trim()
                  .toLowerCase();
        businessMap[key] = ad;
      }
    }

    // 3. If member is logged-in user, also merge from profileData.businessDetails
    if (memberId.isNotEmpty &&
        controller.profileData.value.memberData != null &&
        (controller.profileData.value.memberData!.id == memberId ||
            (memberPhoneLast10.isNotEmpty &&
                controller.profileData.value.memberData!.phoneNumber
                    .replaceAll(RegExp(r'\D'), '')
                    .endsWith(memberPhoneLast10)))) {
      final myBizList =
          controller.profileData.value.memberData!.businessDetails;
      for (final b in myBizList) {
        final key = b.businessId.isNotEmpty
            ? b.businessId
            : b.name.trim().toLowerCase();
        if (!businessMap.containsKey(key)) {
          final adObj = Advertisement(
            id: b.businessId,
            userId: memberId,
            name: memberData.name.getFormattedFullName(
              memberData.fatherName,
              memberData.surName,
            ),
            village: memberData.village,
            userMobile: memberData.phoneNumber,
            profile: b.profile.isNotEmpty ? b.profile : memberData.profileImage,
            businessName: b.name,
            address: b.address,
            category: b.category,
            subCategory: b.subCategory,
            phone: b.phone,
            whatsapp: b.whatsapp,
            banner: b.banner,
          );
          businessMap[key] = adObj;
        }
      }
    }

    return businessMap.values.toList();
  }

  /// Business Listings Section (if member has businesses)
  Widget _buildBusinessCardList(MemberDetailsData memberData) {
    final advertisements = _getAllBusinessesForMember(memberData);
    if (advertisements.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentUserId = getIt<SharedPreferences>().userId;
    final isOwner =
        memberData.id == currentUserId ||
        (controller.profileData.value.memberData != null &&
            memberData.id == controller.profileData.value.memberData!.id) ||
        (memberData.phoneNumber.isNotEmpty &&
            memberData.phoneNumber ==
                controller.profileData.value.memberData?.phoneNumber);

    final ownerFullName = memberData.name.getFormattedFullName(
      memberData.fatherName,
      memberData.surName,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('BUSINESS · વ્યવસાય'),
        Gap(8.h),
        ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: advertisements.length,
          separatorBuilder: (_, __) => Gap(12.h),
          itemBuilder: (context, index) {
            final advertisement = advertisements[index];
            final resolvedProfile = advertisement.profile.isNotEmpty
                ? advertisement.profile
                : (memberData.profileImage.isNotEmpty
                      ? memberData.profileImage
                      : AssetConstants.icUser);

            return BusinessCard(
              businessId: advertisement.id,
              isOwner: isOwner,
              width: double.infinity,
              businessBg: (advertisement.banner.isEmpty)
                  ? ''
                  : advertisement.banner,
              profileImage: resolvedProfile,
              businessName: advertisement.businessName.isNotEmpty
                  ? advertisement.businessName
                  : advertisement.name,
              ownerName: ownerFullName.isNotEmpty
                  ? ownerFullName
                  : memberData.name,
              address: advertisement.category.isNotEmpty
                  ? advertisement.category
                  : (advertisement.subCategory.isNotEmpty
                        ? advertisement.subCategory
                        : advertisement.address),
              phoneNumber: advertisement.phone.isNotEmpty
                  ? advertisement.phone
                  : (advertisement.userMobile.isNotEmpty
                        ? advertisement.userMobile
                        : memberData.phoneNumber),
              whatsappNumber: advertisement.whatsapp.isNotEmpty
                  ? advertisement.whatsapp
                  : advertisement.phone,
              onTap: () {
                NavigationService.to.toNamed(
                  AppRoutes.businessDetailsScreen,
                  arguments: advertisement,
                );
              },
            );
          },
        ),
      ],
    );
  }

  String calculateAge(String dateOfBirth) {
    if (dateOfBirth.isEmpty) {
      return "";
    }

    try {
      DateTime? dob;
      List<String> possibleFormats = [
        "d MMM yyyy",
        "dd MMM yyyy",
        "dd-MM-yyyy",
        "dd-M-yyyy",
        "d-M-yyyy",
        "d-MM-yyyy",
        "MM-dd-yyyy",
        "M-d-yyyy",
        "yyyy-MM-dd",
        "yyyy-M-d",
        "dd/MM/yyyy",
        "dd/M/yyyy",
        "d/M/yyyy",
        "d/MM/yyyy",
        "MM/dd/yyyy",
        "M/d/yyyy",
        "yyyy/MM/dd",
        "yyyy/M/d",
      ];

      for (var format in possibleFormats) {
        try {
          dob = DateFormat(format).parseStrict(dateOfBirth);
          break;
        } catch (_) {}
      }

      if (dob == null) return "";

      DateTime today = DateTime.now();
      if (dob.isAfter(today)) return "";

      if (dob.year == today.year) {
        int months = today.month - dob.month;
        if (today.day < dob.day) months--;
        months = months < 0 ? 0 : months;

        if (months == 0) {
          return "Less than 1 Month";
        } else if (months == 1) {
          return "1 Month";
        } else {
          return "$months Months";
        }
      }

      int age = today.year - dob.year;
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }

      return "$age Years";
    } catch (e) {
      return "";
    }
  }

  void _launchPhoneDialer(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (_) {}
  }

  void _launchWhatsApp(String phoneNumber) async {
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanNumber.startsWith('0')) {
      cleanNumber = cleanNumber.substring(1);
    }
    if (cleanNumber.length == 10) {
      cleanNumber = '91$cleanNumber';
    }
    final Uri whatsappUri = Uri.parse('https://wa.me/$cleanNumber');
    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  void _launchEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      }
    } catch (_) {}
  }

  void _launchGoogleMaps(String address) async {
    await MapLauncher.launchMap(address);
  }

  static const _contactChannel = MethodChannel(
    'com.sabhayaparivar.app/contacts',
  );

  void _saveContact({
    required String firstName,
    required String surname,
    required String phone,
    String? email,
    String? address,
  }) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _contactChannel.invokeMethod('addContact', {
          'name': '$firstName $surname'.trim(),
          'phone': phone,
          'email': email ?? '',
          'address': address ?? '',
        });
      } catch (e) {
        controller.copyToClipboard(phone);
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

  Widget _buildLoadingSkeleton() {
    return const Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      body: ShimmerProfileSkeleton(),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    Loading.dismiss();
  }

  @override
  void onInit() {
    String memberId = '';
    if (Get.arguments is String || Get.arguments is int) {
      memberId = Get.arguments.toString().trim();
      final existingMember =
          (controller.masterMembers.isNotEmpty
                  ? controller.masterMembers
                  : controller.allMembers)
              .firstWhereOrNull((m) => m.id == memberId);
      if (existingMember != null) {
        controller.memberDetailsData.value = MemberDetailsResponse(
          status: true,
          message: 'Success',
          userData: MemberDetailsData(
            id: existingMember.id,
            profileImage: existingMember.profileImage,
            name: existingMember.name,
            fatherName: existingMember.fatherName,
            surName: existingMember.surName,
            email: '',
            bloodGroup: existingMember.bloodGroup,
            residentAddress: '',
            village: existingMember.village,
            subDivision: existingMember.subDivision,
            district: existingMember.district,
            isVolunteer: false,
            phoneNumber: existingMember.phoneNumber,
            education: '',
            dateOfBirth: '',
            businessDetails: [],
          ),
        );
      } else {
        // Clear the previously opened member, so their details are not shown
        // while this member loads.
        controller.memberDetailsData.value = null;
        controller.isLoadingMemberDetails.value = true;
      }
    } else if (Get.arguments is UserData) {
      final user = Get.arguments as UserData;
      memberId = user.id;
      controller.memberDetailsData.value = MemberDetailsResponse(
        status: true,
        message: 'Success',
        userData: MemberDetailsData(
          id: user.id,
          profileImage: user.profileImage,
          name: user.name,
          fatherName: user.fatherName,
          surName: user.surName,
          email: '',
          bloodGroup: user.bloodGroup,
          residentAddress: '',
          village: user.village,
          subDivision: user.subDivision,
          district: user.district,
          isVolunteer: false,
          phoneNumber: user.phoneNumber,
          education: '',
          dateOfBirth: '',
          businessDetails: [],
        ),
      );
    } else if (Get.arguments is Advertisement) {
      final biz = Get.arguments as Advertisement;
      memberId = (biz.userId ?? '').trim();
      if (memberId.isEmpty) {
        final membersList = controller.masterMembers.isNotEmpty
            ? controller.masterMembers
            : controller.allMembers;
        final cleanBizName = biz.name.trim().toLowerCase();
        final cleanBizPhone = biz.userMobile.replaceAll(RegExp(r'\D'), '');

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
          memberId = match.id;
        }
      }

      controller.memberDetailsData.value = MemberDetailsResponse(
        status: true,
        message: 'Success',
        userData: MemberDetailsData(
          id: memberId,
          profileImage: biz.profile,
          name: biz.name,
          fatherName: '',
          surName: '',
          email: '',
          bloodGroup: '',
          residentAddress: biz.address,
          village: biz.village,
          subDivision: '',
          district: '',
          isVolunteer: false,
          phoneNumber: biz.phone.isNotEmpty ? biz.phone : biz.userMobile,
          education: '',
          dateOfBirth: '',
          businessDetails: [
            MemberBusinessDetail(
              businessId: biz.id,
              name: biz.businessName.isNotEmpty ? biz.businessName : biz.name,
              category: biz.category,
              subCategory: biz.subCategory,
              phone: biz.phone,
              whatsapp: biz.whatsapp,
              banner: biz.banner,
              profile: biz.profile,
              address: biz.address,
            ),
          ],
        ),
      );
    }

    if (controller.businessData.value?.results?.advertisements == null ||
        controller.businessData.value!.results!.advertisements.isEmpty) {
      controller.businessViewApi();
    }

    if (memberId.isNotEmpty) {
      controller.memberDetailsByIdApi(memberId);
    }
  }

  void _showBlockMemberConfirmationDialog(
    BuildContext context,
    String memberName,
  ) {
    final memberId = controller.memberDetailsData.value?.userData?.id;
    if (memberId == null) return;

    showBlockUserDialog(
      context: context,
      memberId: memberId,
      onSuccess: () => Get.back(), // pop MemberDetailsScreen after block
    );
  }
}
