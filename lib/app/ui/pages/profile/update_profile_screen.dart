import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/ui/widgets/family_location_picker.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class UpdateProfileScreen extends GetItHook<AuthController> {
  UpdateProfileScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        resizeToAvoidBottomInset: true,
        appBar: _buildAppBar(),
        body: _buildBody(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return CustomAppbar(
      titleText: AppStrings.T.lbl_update_profile,
      appbarBgColor: const Color(0xFFF8FAFC),
      onLeadingTap: () => Get.back(),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom / 4,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 12.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProfileImageHeader(),
              Gap(24.h),
              _buildSectionLabel('FULL NAME · નામ'),
              Gap(8.h),
              _buildNameFields(),
              Gap(18.h),
              _buildSectionLabel("FATHER'S NAME · પિતાનું નામ"),
              Gap(8.h),
              _buildFatherNameFields(),
              Gap(18.h),
              _buildSectionLabel('GENDER · લિંગ'),
              Gap(8.h),
              _buildGenderDropdown(context),
              Gap(18.h),
              _buildSectionLabel('DATE OF BIRTH · જન્મ તારીખ'),
              Gap(8.h),
              _buildDateOfBirthTextField(context),
              Gap(18.h),
              _buildSectionLabel('BLOOD GROUP · બ્લડ ગ્રુપ'),
              Gap(8.h),
              _buildBloodGroupPicker(context),
              Gap(18.h),
              _buildSectionLabel('EDUCATION · અભ્યાસ'),
              Gap(8.h),
              _buildEducationTextField(),
              Gap(24.h),
              _buildSectionLabel('WHERE YOUR FAMILY IS FROM · વતન ની માહિતી'),
              Gap(8.h),
              _buildLocationCard(context),
              Gap(24.h),
              _buildSectionLabel('CONTACT & RESIDENCE · સંપર્ક અને સરનામું'),
              Gap(8.h),
              _buildMobileNoTextField(),
              Gap(12.h),
              _buildEmailTextField(),
              Gap(12.h),
              _buildResidentAddressTextField(),
              Gap(32.h),
              _buildButtons(),
              Gap(20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: const Color(0xFF64748B),
      ),
    );
  }

  // --- PROFILE IMAGE HEADER ---
  Widget _buildProfileImageHeader() {
    return Center(
      child: Obx(() {
        final hasLocalImage = controller.selectedProfileImage.value != null;
        final serverImage =
            controller.profileData.value.memberData?.profileImage ?? '';
        final hasServerImage = serverImage.isNotEmpty &&
            serverImage != 'null' &&
            !serverImage.contains('icUser');

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 110.w,
              height: 110.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(width: 3.w, color: const Color(0xFF0646A8)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0646A8).withValues(alpha: 0.12),
                    offset: const Offset(0, 8),
                    blurRadius: 16,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: ClipOval(
                child: hasLocalImage
                    ? Image.file(
                        controller.selectedProfileImage.value!,
                        width: 110.w,
                        height: 110.w,
                        fit: BoxFit.cover,
                      )
                    : (hasServerImage
                          ? CustomImageView(
                              width: 110.w,
                              height: 110.w,
                              imagePath:
                                  ApiEndPoint.resolveImageUrl(serverImage),
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 110.w,
                              height: 110.w,
                              color: const Color(0xFFF8FAFC),
                              alignment: Alignment.center,
                              child: CustomImageView(
                                imagePath: AssetConstants.svgUserApproval,
                                width: 56.w,
                                height: 56.h,
                                fit: BoxFit.contain,
                              ),
                            )),
              ),
            ),
            Positioned(
              bottom: 2,
              right: 2,
              child: Material(
                color: const Color(0xFF0646A8),
                shape: const CircleBorder(),
                elevation: 3,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => controller.pickProfileImage(),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.w),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.camera_alt_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // --- NAME FIELDS ---
  Widget _buildNameFields() {
    return Column(
      children: [
        TextFormField(
          controller: controller.updateProfileNameController,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          inputFormatters: [SurnameNormalizationFormatter()],
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF202938),
          ),
          cursorColor: const Color(0xFF0646A8),
          decoration: _inputDecoration(hintText: 'Enter your name (English)'),
          validator: (value) => AppValidations.validateRequired(
            value,
            fieldName: AppStrings.T.lbl_name,
          ),
        ),
        Gap(10.h),
        Obx(
          () => TextFormField(
            controller: controller.updateProfileNameGujController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            inputFormatters: [GujaratiSurnameNormalizationFormatter()],
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: _inputDecoration(
              hintText: 'તમારું નામ દાખલ કરો (ગુજરાતી)',
              suffixIcon: controller.isTranslatingUpdateProfileName.value
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CupertinoActivityIndicator(
                          color: Color(0xFF0646A8),
                        ),
                      ),
                    )
                  : null,
            ),
            validator: (value) => AppValidations.validateRequiredGu(
              value,
              fieldName: AppStrings.T.lbl_name_guj,
            ),
          ),
        ),
      ],
    );
  }

  // --- FATHER NAME FIELDS ---
  Widget _buildFatherNameFields() {
    return Column(
      children: [
        TextFormField(
          controller: controller.updateProfileFatherNameController,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          inputFormatters: [SurnameNormalizationFormatter()],
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF202938),
          ),
          cursorColor: const Color(0xFF0646A8),
          decoration: _inputDecoration(
            hintText: "Enter father's name (English)",
          ),
        ),
        Gap(10.h),
        Obx(
          () => TextFormField(
            controller: controller.updateProfileFatherNameGujController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            inputFormatters: [GujaratiSurnameNormalizationFormatter()],
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: _inputDecoration(
              hintText: 'પિતાનું નામ દાખલ કરો (ગુજરાતી)',
              suffixIcon: controller.isTranslatingUpdateProfileFatherName.value
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CupertinoActivityIndicator(
                          color: Color(0xFF0646A8),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  // --- GENDER DROPDOWN ---
  Widget _buildGenderDropdown(BuildContext context) {
    return Obx(() {
      final value = controller.selectedGender.value;
      final isMale = value.toLowerCase() == 'male';
      final isFemale = value.toLowerCase() == 'female';
      final isNoSelect = value.isEmpty || value.toLowerCase() == 'no select';

      String displayText;
      if (isMale) {
        displayText = 'Male · પુરુષ';
      } else if (isFemale) {
        displayText = 'Female · સ્ત્રી';
      } else {
        displayText = 'No Select · પસંદ કરેલ નથી';
      }

      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => _openGenderPicker(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            ),
            child: Row(
              children: [
                CustomImageView(
                  imagePath: AssetConstants.svgGender,
                  height: 22.h,
                  width: 22.w,
                  fit: BoxFit.contain,
                ),
                Gap(12.w),
                Expanded(
                  child: Text(
                    displayText,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: (!isNoSelect)
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: (!isNoSelect)
                          ? const Color(0xFF202938)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xFF94A3B8),
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _openGenderPicker(BuildContext context) {
    final options = [
      {
        'id': 'Male',
        'title': 'Male',
        'subtitle': 'પુરુષ',
        'icon': Icons.male_rounded,
      },
      {
        'id': 'Female',
        'title': 'Female',
        'subtitle': 'સ્ત્રી',
        'icon': Icons.female_rounded,
      },
      {
        'id': 'No Select',
        'title': 'No Select',
        'subtitle': 'પસંદ કરેલ નથી',
        'icon': Icons.remove_circle_outline_rounded,
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  Gap(14.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Gender · લિંગ પસંદ કરો',
                        style: TextStyle(
                          fontSize: 16.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF202938),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF64748B),
                        ),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const Divider(
                    height: 12,
                    thickness: 1,
                    color: Color(0xFFF8FAFC),
                  ),
                  Gap(8.h),
                  ...options.map((option) {
                    return Obx(() {
                      final current = controller.selectedGender.value;
                      final isSelected =
                          (current.isEmpty && option['id'] == 'No Select') ||
                          (current.toLowerCase() ==
                              (option['id'] as String).toLowerCase());

                      return Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Material(
                          color: isSelected
                              ? const Color(0xFF0646A8).withValues(alpha: 0.08)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12.r),
                            onTap: () {
                              controller.selectedGender.value =
                                  option['id'] as String;
                              Navigator.of(ctx).pop();
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    option['icon'] as IconData,
                                    color: isSelected
                                        ? const Color(0xFF0646A8)
                                        : const Color(0xFF64748B),
                                    size: 22,
                                  ),
                                  Gap(14.w),
                                  Expanded(
                                    child: Text(
                                      '${option['title']} · ${option['subtitle']}',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? const Color(0xFF0646A8)
                                            : const Color(0xFF202938),
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF0646A8),
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    });
                  }),
                  Gap(6.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- DATE OF BIRTH ---
  Widget _buildDateOfBirthTextField(BuildContext context) {
    return TextFormField(
      readOnly: true,
      controller: controller.updateProfileDateOfBirthController,
      style: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF202938),
      ),
      cursorColor: const Color(0xFF0646A8),
      decoration: _inputDecoration(
        hintText: AppStrings.T.lbl_date_of_birth,
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.svgCalendar,
          height: 20.h,
          width: 20.w,
          fit: BoxFit.contain,
        ),
      ),
      validator: (value) =>
          AppValidations.validateRequired(value, fieldName: 'Date of Birth'),
      onTap: () async {
        DateTime initial = DateTime.now();
        final currentText = controller.updateProfileDateOfBirthController.text
            .trim();
        if (currentText.isNotEmpty) {
          initial = AppDateUtils.parse(currentText) ?? initial;
        }

        DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          initialEntryMode: DatePickerEntryMode.calendarOnly,
        );

        if (selectedDate != null) {
          controller.updateProfileDateOfBirthController.text =
              AppDateUtils.format(selectedDate);
        }
      },
    );
  }

  // --- BLOOD GROUP PICKER ---
  Widget _buildBloodGroupPicker(BuildContext context) {
    return Obx(() {
      final value = controller.selectedBloodGroup.value;
      final hasValue = value.isNotEmpty;

      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => _openBloodGroupPicker(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            ),
            child: Row(
              children: [
                CustomImageView(
                  imagePath: AssetConstants.svgBloodGroup,
                  height: 22.h,
                  width: 22.w,
                  fit: BoxFit.contain,
                ),
                Gap(12.w),
                Expanded(
                  child: Text(
                    hasValue ? value : 'Select blood group',
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                      color: hasValue
                          ? const Color(0xFF202938)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xFF94A3B8),
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _openBloodGroupPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  Gap(14.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Blood Group · બ્લડ ગ્રુપ',
                        style: TextStyle(
                          fontSize: 16.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF202938),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF64748B),
                        ),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const Divider(
                    height: 12,
                    thickness: 1,
                    color: Color(0xFFF8FAFC),
                  ),
                  Gap(10.h),
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children: controller.bloodGroups.map((bg) {
                      return Obx(() {
                        final isSelected =
                            controller.selectedBloodGroup.value == bg;
                        return Material(
                          color: isSelected
                              ? const Color(0xFF0646A8)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12.r),
                            onTap: () {
                              controller.selectedBloodGroup.value = bg;
                              Navigator.of(ctx).pop();
                            },
                            child: Container(
                              width:
                                  (MediaQuery.of(context).size.width - 60.w) /
                                  3,
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF0646A8)
                                      : const Color(0xFFE2E8F0),
                                  width: 1.2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                bg,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF202938),
                                ),
                              ),
                            ),
                          ),
                        );
                      });
                    }).toList(),
                  ),
                  Gap(10.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- EDUCATION ---
  Widget _buildEducationTextField() {
    return TextFormField(
      controller: controller.updateProfileEducationController,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      style: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF202938),
      ),
      cursorColor: const Color(0xFF0646A8),
      decoration: _inputDecoration(
        hintText: 'Enter your education / qualification',
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.svgEducation,
          height: 22.h,
          width: 22.w,
          fit: BoxFit.contain,
        ),
      ),
      validator: (value) =>
          AppValidations.validateRequired(value, fieldName: 'Education'),
    );
  }

  // --- LOCATION CARD ---
  Widget _buildLocationCard(BuildContext context) {
    return FormField<void>(
      validator: (_) {
        if (controller.selectedDistrict.value.isEmpty) {
          return AppStrings.T.lbl_please_select_a_district;
        }
        if (controller.selectedSubDistrict.value.isEmpty) {
          return AppStrings.T.lbl_please_select_a_sub_district;
        }
        if (controller.selectedVillage.value.isEmpty) {
          return AppStrings.T.lbl_please_select_a_village;
        }
        return null;
      },
      builder: (field) {
        return FamilyLocationPicker(
          controller: controller,
          districtLabel: '${AppStrings.T.lbl_district} · જિલ્લો',
          talukaLabel: '${AppStrings.T.lbl_taluka_title} · તાલુકો',
          villageLabel: '${AppStrings.T.lbl_village_title} · ગામ',
          errorText: field.errorText,
          onChanged: () => field.didChange(null),
        );
      },
    );
  }

  // --- CONTACT DETAILS ---
  Widget _buildMobileNoTextField() {
    return TextFormField(
      controller: controller.updateProfileMobileNoController,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      style: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF202938),
      ),
      cursorColor: const Color(0xFF0646A8),
      decoration: _inputDecoration(
        hintText: AppStrings.T.lbl_mobile_no,
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.svgCall,
          height: 22.h,
          width: 22.w,
          fit: BoxFit.contain,
        ),
      ),
      validator: (value) =>
          AppValidations.validateRequired(value, fieldName: 'Mobile Number'),
    );
  }

  Widget _buildEmailTextField() {
    return TextFormField(
      readOnly: true,
      controller: controller.updateProfileEmailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      style: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF64748B),
      ),
      cursorColor: const Color(0xFF0646A8),
      decoration: _inputDecoration(
        hintText: AppStrings.T.lbl_email,
        readOnly: true,
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.svgMail,
          height: 22.h,
          width: 22.w,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildResidentAddressTextField() {
    return TextFormField(
      controller: controller.updateProfileResidentAddressController,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      minLines: 1,
      maxLines: 4,
      textAlignVertical: TextAlignVertical.center,
      style: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF202938),
      ),
      cursorColor: const Color(0xFF0646A8),
      decoration: _inputDecoration(
        hintText: 'Enter resident address · રહેઠાણનું સરનામું',
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.svgHome,
          height: 22.h,
          width: 22.w,
          fit: BoxFit.contain,
        ),
      ),
      validator: (value) =>
          AppValidations.validateRequired(value, fieldName: 'Resident Address'),
    );
  }

  // --- SUBMIT BUTTON ---
  Widget _buildButtons() {
    return Obx(() {
      final isLoading = controller.updateProfileState.value is LoadingState;

      return SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0646A8),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          onPressed: isLoading
              ? null
              : () {
                  if (_formKey.currentState?.validate() ?? false) {
                    Get.focusScope!.unfocus();
                    controller.updateProfile();
                  }
                },
          child: isLoading
              ? const CupertinoActivityIndicator(color: Colors.white)
              : Text(
                  'Save Changes · ફેરફાર સાચવો',
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
        ),
      );
    });
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool readOnly = false,
  }) {
    return InputDecoration(
      isDense: true,
      hintText: hintText,
      counterText: '',
      hintStyle: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: readOnly ? const Color(0xFFF8FAFC) : Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
      prefixIcon: prefixIcon != null
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: prefixIcon,
            )
          : null,
      prefixIconConstraints: prefixIcon != null
          ? BoxConstraints(minWidth: 48.w, minHeight: 48.h)
          : null,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIcon != null
          ? BoxConstraints(minHeight: 48.h, minWidth: 48.w)
          : null,
      errorMaxLines: 2,
      errorStyle: TextStyle(
        fontSize: 12.sp,
        color: const Color(0xFFDC2626),
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(
          color: readOnly ? const Color(0xFFE2E8F0) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(
          color: readOnly ? const Color(0xFFCBD5E1) : const Color(0xFF0646A8),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8),
      ),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    controller.removeUpdateProfileTranslationListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearUpdateProfileFields();
    });
  }

  @override
  void onInit() async {
    await controller.fetchDistrictList();
    await controller.userProfileApi();
    controller.setupUpdateProfileTranslationListeners();
  }
}
