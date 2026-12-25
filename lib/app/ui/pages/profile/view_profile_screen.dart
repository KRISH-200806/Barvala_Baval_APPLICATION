import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/businessModel/all_business_get_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/user_profile_model.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_business_card.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:url_launcher/url_launcher.dart';

class ViewProfileScreen extends GetItHook<HomeController> {
  const ViewProfileScreen({super.key});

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
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        body: Obx(() {
          final member = controller.profileData.value.memberData;
          if (member == null || member.name.isEmpty) {
            return const ShimmerProfileSkeleton();
          }
          return _buildBody();
        }),
      ),
    );
  }

  Widget _buildBody() {
    final member = controller.profileData.value.memberData!;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 24.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(member),
          Gap(16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPersonalDetailsCard(member),
                Gap(20.h),
                _buildVillageDetailsCard(member),
                Gap(20.h),
                _buildBusinessCardList(),
                Gap(20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Top Header matching MemberDetailsScreen with dark teal background and horizontal profile info
  Widget _buildHeader(MemberData member) {
    final profilePath = ApiEndPoint.resolveImageUrl(member.profileImage);
    final String initials =
        '${member.name.isNotEmpty ? member.name[0] : ''}${member.surName.isNotEmpty ? member.surName[0] : ''}'
            .toUpperCase();

    final locationParts = <String>[];
    if (member.village.isNotEmpty) {
      locationParts.add(
        member.village +
            (member.subDivision.isNotEmpty ? ' (${member.subDivision})' : ''),
      );
    }
    if (member.district.isNotEmpty && member.district != member.village) {
      locationParts.add(member.district);
    }
    final locationText = locationParts.join(' · ');

    final primaryTeal =
        Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8);

    final initialsWidget = Center(
      child: Text(
        initials.isNotEmpty
            ? initials
            : (member.name.isNotEmpty ? member.name[0].toUpperCase() : 'U'),
        style: TextStyle(
          color: primaryTeal,
          fontSize: 28.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final hasBloodGroup = member.bloodGroup.trim().isNotEmpty &&
        member.bloodGroup.trim().toLowerCase() != 'null';

    return Container(
      width: double.infinity,
      color: primaryTeal,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Navigation Bar (Clean Back Button + Edit Button)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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

                  // Edit Profile Button
                  GestureDetector(
                    onTap: () {
                      NavigationService.to
                          .toNamed(AppRoutes.updateProfileScreen)
                          ?.then((value) {
                            controller.userProfileApi(force: true);
                            controller.profileCompleteApi(force: true);
                          });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 4.h,
                        horizontal: 4.w,
                      ),
                      child: CustomImageView(
                        imagePath: AssetConstants.svgEdit,
                        height: 18.sp,
                        width: 18.sp,
                        color: Colors.white,
                      ),
                    ),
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
                          heroTag: 'member_profile_${member.id}',
                          isPrimaryBorder: true,
                        );
                      } else {
                        final String avatarInitials = initials.isNotEmpty
                            ? initials
                            : (member.name.isNotEmpty
                                  ? member.name[0].toUpperCase()
                                  : 'U');
                        CustomImagePreview.showCircle(
                          heroTag: 'member_profile_${member.id}',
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
                        tag: 'member_profile_${member.id}',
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
                          member.name.getFormattedFullName(
                            member.fatherName,
                            member.surName,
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
                        if (hasBloodGroup || member.isVolunteer) ...[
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
                                    'Blood ${member.bloodGroup}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),

                              // Volunteer / Committee Badge (Translucent Teal Pill)
                              if (member.isVolunteer)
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

  /// Section 1: Personal Details Card (Box 1)
  Widget _buildPersonalDetailsCard(MemberData member) {
    final List<Widget> rows = [];

    // Mobile Number
    if (member.phoneNumber.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_mobile_no,
          value: _formatDisplayPhoneNumber(member.phoneNumber),
          rawValue: member.phoneNumber,
          isPhone: true,
        ),
      );
    }

    // Email
    if (member.email.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_email,
          value: member.email,
          isEmail: true,
        ),
      );
    }

    // Gender
    if (member.genderDisplay.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_gender,
          value: member.genderDisplay,
        ),
      );
    }

    // Blood Group
    if (member.bloodGroup.trim().isNotEmpty &&
        member.bloodGroup.trim().toLowerCase() != 'null') {
      rows.add(_buildDetailRow(label: 'Blood Group', value: member.bloodGroup));
    }

    // Date of Birth
    if (member.dateOfBirth.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: 'Date of Birth',
          value: AppDateUtils.format(member.dateOfBirth),
        ),
      );
    }

    // Education
    if (member.education.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_education,
          value: member.education,
        ),
      );
    }

    // Address
    if (_hasValidResidentAddress(member)) {
      rows.add(
        _buildDetailRow(
          label: 'Address',
          value: member.residentAddress,
          isAddress: true,
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('PERSONAL · વ્યક્તિગત'),
        _buildCardContainer(rows),
      ],
    );
  }

  /// Section 2: Village / Location Details Card (Box 2)
  Widget _buildVillageDetailsCard(MemberData member) {
    final List<Widget> rows = [];

    // Village
    if (member.village.isNotEmpty) {
      rows.add(
        _buildDetailRow(label: AppStrings.T.lbl_village, value: member.village),
      );
    }

    // Sub-Division / Taluka
    if (member.subDivision.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_sub_division,
          value: member.subDivision,
        ),
      );
    }

    // District
    if (member.district.isNotEmpty) {
      rows.add(
        _buildDetailRow(
          label: AppStrings.T.lbl_district,
          value: member.district,
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('VILLAGE · મૂળ ગામ'),
        _buildCardContainer(rows),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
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

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFF8FAFC));
  }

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
          // Right: Value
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
                        fontSize: 13.5.sp,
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

  String _formatDisplayPhoneNumber(String phone) {
    final clean = phone.trim();
    if (clean.isEmpty) return '';
    if (clean.startsWith('+91')) {
      return clean;
    }
    return '+91 $clean';
  }

  void _launchEmail(String email) async {
    if (email.trim().isEmpty) return;
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      }
    } catch (_) {}
  }

  bool _hasValidResidentAddress(MemberData member) {
    final rawAddress = member.residentAddress.trim();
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

    final normVillage = normalize(member.village);

    if (normVillage.isNotEmpty && normAddress == normVillage) return false;

    final comboAll = normalize(
      '${member.village}${member.subDivision}${member.district}',
    );
    final comboVillageDistrict = normalize(
      '${member.village}${member.district}',
    );
    final comboVillageSubDiv = normalize(
      '${member.village}${member.subDivision}',
    );
    final comboSubDivDistrict = normalize(
      '${member.subDivision}${member.district}',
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

  List<Advertisement> _getAllBusinessesForUser(MemberData member) {
    final Map<dynamic, Advertisement> businessMap = {};

    // 1. Add all from member.businessDetails
    for (final b in member.businessDetails) {
      final adObj = Advertisement(
        id: b.businessId,
        userId: member.id,
        name: member.name.getFormattedFullName(
          member.fatherName,
          member.surName,
        ),
        village: member.village,
        userMobile: member.phoneNumber,
        profile: b.profile.isNotEmpty ? b.profile : member.profileImage,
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

    // Normalize comparison keys
    final memberId = member.id;
    final cleanMemberPhone = member.phoneNumber.replaceAll(RegExp(r'\D'), '');
    final memberPhoneLast10 = cleanMemberPhone.length >= 10
        ? cleanMemberPhone.substring(cleanMemberPhone.length - 10)
        : cleanMemberPhone;

    final memberFullName = member.name
        .getFormattedFullName(member.fatherName, member.surName)
        .trim()
        .toLowerCase();
    final memberFirstName = member.name.trim().toLowerCase();
    final memberVillage = member.village.trim().toLowerCase();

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

      // Match by business ID already in member.businessDetails
      if (!isMatch &&
          member.businessDetails.any(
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

    return businessMap.values.toList();
  }

  Widget _buildBusinessCardList() {
    final member = controller.profileData.value.memberData;
    if (member == null) {
      return const SizedBox.shrink();
    }

    final advertisements = _getAllBusinessesForUser(member);
    if (advertisements.isEmpty) {
      return const SizedBox.shrink();
    }

    final ownerFullName = member.name.getFormattedFullName(
      member.fatherName,
      member.surName,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(AppStrings.T.lbl_business.toUpperCase()),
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
                : (member.profileImage.isNotEmpty
                      ? member.profileImage
                      : AssetConstants.icUser);

            return BusinessCard(
              businessId: advertisement.id,
              isOwner: true,
              width: double.infinity,
              businessBg: (advertisement.banner.isEmpty)
                  ? ''
                  : advertisement.banner,
              profileImage: resolvedProfile,
              businessName: advertisement.businessName.isNotEmpty
                  ? advertisement.businessName
                  : advertisement.name,
              ownerName: ownerFullName.isNotEmpty ? ownerFullName : member.name,
              address: advertisement.category.isNotEmpty
                  ? advertisement.category
                  : (advertisement.subCategory.isNotEmpty
                        ? advertisement.subCategory
                        : advertisement.address),
              phoneNumber: advertisement.phone.isNotEmpty
                  ? advertisement.phone
                  : (advertisement.userMobile.isNotEmpty
                        ? advertisement.userMobile
                        : member.phoneNumber),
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

  void _launchPhoneDialer(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (_) {}
  }

  void _launchGoogleMaps(String address) async {
    await MapLauncher.launchMap(address);
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.userProfileApi();
      if (controller.businessData.value?.results?.advertisements == null ||
          controller.businessData.value!.results!.advertisements.isEmpty) {
        controller.businessViewApi();
      }
    });
  }
}
