import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/profile_repository.dart';

class UserCardWidget extends StatelessWidget {
  final String name;
  final String village;
  final String imagePath;
  final String subDivision;
  final String district;
  final String bloodGroup;
  final String phoneNumber;
  final String fatherName;
  final String surName;
  final dynamic memberId;
  final int? colorIndex;
  final bool isSelf;
  final VoidCallback? onBlockSuccess;
  final VoidCallback? onTap;

  const UserCardWidget({
    super.key,
    required this.name,
    required this.village,
    required this.imagePath,
    required this.subDivision,
    this.district = '',
    this.bloodGroup = '',
    this.phoneNumber = '',
    this.fatherName = '',
    this.surName = '',
    this.memberId,
    this.colorIndex,
    this.isSelf = false,
    this.onBlockSuccess,
    this.onTap,
  });

  /// Full name properly formatted with sequence: [First Name] [Father Name] [Surname]
  String get formattedName => name.getFormattedFullName(fatherName, surName);

  /// 2-letter uppercase initials for avatar badge (e.g., "JS", "MS")
  String get initials {
    final displayName = formattedName;
    if (displayName.trim().isEmpty) return 'SP';
    final words = RegExp(r'[a-zA-Z0-9\u0A80-\u0AFF]+')
        .allMatches(displayName)
        .map((m) => m.group(0)!)
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.length >= 2) {
      final first = words[0][0];
      final second = words[1][0];
      return (first + second).toUpperCase();
    } else if (words.isNotEmpty) {
      final word = words[0];
      if (word.length >= 2) {
        return word.substring(0, 2).toUpperCase();
      }
      return word.toUpperCase();
    }
    return 'SP';
  }

  /// 15 distinct pastel color pairs (excluding phone button light green)
  static const List<({Color bg, Color text})> avatarColorPalette = [
    (bg: Color(0xFFE0E7FF), text: Color(0xFF4338CA)), // 1. Indigo
    (bg: Color(0xFFFEF3C7), text: Color(0xFFB45309)), // 2. Warm Amber
    (bg: Color(0xFFFFEDD5), text: Color(0xFFC2410C)), // 3. Coral
    (bg: Color(0xFFFFE4E6), text: Color(0xFFBE123C)), // 4. Rose
    (bg: Color(0xFFEDE9FE), text: Color(0xFF6D28D9)), // 5. Purple
    (bg: Color(0xFFE0F2FE), text: Color(0xFF0369A1)), // 6. Sky Blue
    (bg: Color(0xFFFAE8FF), text: Color(0xFFA21CAF)), // 7. Fuchsia
    (bg: Color(0xFFCCFBF1), text: Color(0xFF0F766E)), // 8. Teal Blue
    (bg: Color(0xFFFEE2E2), text: Color(0xFFB91C1C)), // 9. Crimson
    (bg: Color(0xFFF1F5F9), text: Color(0xFF334155)), // 10. Slate Blue
    (bg: Color(0xFFFFF1E6), text: Color(0xFFEA580C)), // 11. Sunset Orange
    (bg: Color(0xFFF3E8FF), text: Color(0xFF7E22CE)), // 12. Lavender
    (bg: Color(0xFFFEF9C3), text: Color(0xFFA16207)), // 13. Warm Honey
    (bg: Color(0xFFCFFAFE), text: Color(0xFF0E7490)), // 14. Cyan
    (bg: Color(0xFFFCE7F3), text: Color(0xFF9D174D)), // 15. Plum
  ];

  /// Get distinct sequential or deterministic avatar colors
  ({Color bg, Color text}) get avatarColors {
    if (colorIndex != null) {
      return avatarColorPalette[colorIndex!.abs() % avatarColorPalette.length];
    }
    final cleanName = name.trim();
    int hash = 0;
    for (int i = 0; i < cleanName.length; i++) {
      hash = (hash * 31 + cleanName.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    if (memberId != null) {
      final idStr = memberId.toString();
      for (int i = 0; i < idStr.length; i++) {
        hash = (hash * 17 + idStr.codeUnitAt(i)) & 0x7FFFFFFF;
      }
    }
    return avatarColorPalette[hash % avatarColorPalette.length];
  }

  /// Format location subtitle e.g. "Bhesan · Chorasi · Surat"
  String get locationSubtitle {
    final list = <String>[];
    if (village.trim().isNotEmpty) list.add(village.trim());
    if (subDivision.trim().isNotEmpty) list.add(subDivision.trim());
    if (district.trim().isNotEmpty) list.add(district.trim());
    return list.isNotEmpty ? list.join(' · ') : village;
  }

  /// Member ids whose phone number is being fetched. A second tap on Call
  /// while the lookup runs is ignored instead of sending another request.
  static final Set<String> _phoneLookupsInFlight = <String>{};

  void _launchPhoneDialer(String phone) async {
    String cleanNumber = phone.replaceAll(RegExp(r'[^\d+]'), '').trim();

    // If phone number is empty, fetch member details API using memberId
    if (cleanNumber.isEmpty && memberId != null) {
      final String parsedMemberId = memberId.toString().trim();

      if (parsedMemberId.isNotEmpty &&
          parsedMemberId.toLowerCase() != 'null') {
        if (!_phoneLookupsInFlight.add(parsedMemberId)) return;
        try {
          final response = await ProfileRepository(apiClient: ApiClient())
              .memberDetailsByIdApi(parsedMemberId);

          if (response.status == true && response.userData != null) {
            final fetchedPhone = response.userData!.phoneNumber;
            cleanNumber = fetchedPhone.replaceAll(RegExp(r'[^\d+]'), '').trim();
          }
        } catch (e) {
          Get.log('Error fetching member details for call: $e');
        } finally {
          _phoneLookupsInFlight.remove(parsedMemberId);
        }
      }
    }

    if (cleanNumber.isEmpty) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        'Phone number is not available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
      return;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: cleanNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        await launchUrl(phoneUri);
      }
    } catch (e) {
      try {
        await launchUrl(phoneUri);
      } catch (_) {
        Get.snackbar(
          AppStrings.T.lbl_error,
          'Could not launch phone dialer',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String resolvedImagePath = ApiEndPoint.resolveImageUrl(imagePath);
    final colors = avatarColors;

    final initialsWidget = Center(
      child: Text(
        initials,
        style: TextStyle(
          color: colors.text,
          fontWeight: FontWeight.w700,
          fontSize: 13.5.sp,
          letterSpacing: 0.5,
        ),
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Get.theme.customColors.white ?? Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              width: 1.w,
            ),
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
              // Circular Profile Avatar (Initials with distinct color or Photo)
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.bg,
                ),
                alignment: Alignment.center,
                child: resolvedImagePath.isNotEmpty
                    ? ClipOval(
                        child: CustomImageView(
                          imagePath: resolvedImagePath,
                          width: 48.w,
                          height: 48.h,
                          fit: BoxFit.cover,
                          errorWidget: initialsWidget,
                        ),
                      )
                    : initialsWidget,
              ),
              Gap(12.w),
              // Name and Location details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      formattedName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Get.theme.customColors.black ??
                            const Color(0xFF202938),
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5.sp,
                      ),
                    ),
                    Gap(3.h),
                    Text(
                      locationSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w400,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Gap(8.w),
              // Blood Group Badge (Soft Pink/Red Pill)
              if (bloodGroup.trim().isNotEmpty) ...[
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8E8),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    bloodGroup.trim(),
                    style: TextStyle(
                      color: const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                      fontSize: 10.5.sp,
                    ),
                  ),
                ),
                Gap(8.w),
              ],
              // Quick Call Button (Soft Green Container)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _launchPhoneDialer(phoneNumber),
                  borderRadius: BorderRadius.circular(9.r),
                  child: Container(
                    width: 34.w,
                    height: 34.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F9EB),
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                    child: Center(
                      child: CustomImageView(
                        imagePath: AssetConstants.svgCall,
                        width: 18.sp,
                        height: 18.sp,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
