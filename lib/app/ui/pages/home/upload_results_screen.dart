import 'dart:io';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_dropdown.dart';
import 'package:sabhaya_parivar/app/utils/helpers/app_image_cropper.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class UploadResultsScreen extends GetItHook<HomeController> {
  UploadResultsScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  // In a real implementation this list would likely come from API/controller
  final RxString _selectedStandard = ''.obs;
  final List<String> _standards = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
  ];

  final ImagePicker _imagePicker = ImagePicker();
  final Rx<File?> _selectedImage = Rx<File?>(null);

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Scaffold(
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
            top: 12.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameField(),
              Gap(20.h),
              _buildStandardDropdown(),
              Gap(20.h),
              Obx(() {
                final image = _selectedImage.value;
                return image == null
                    ? _buildUploadFilesField()
                    : _buildSelectedImageRow(image);
              }),
              Gap(30.h),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return const CustomAppbar(titleText: 'Upload Results');
  }

  Widget _buildNameField() {
    return textFormField(
      controller: _nameController,
      hintText: AppStrings.T.lbl_name,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      context: Get.context!,
      validator: (value) => AppValidations.validateRequired(
        value,
        fieldName: AppStrings.T.lbl_name,
      ),
      prefixIcon: Icon(Icons.person_sharp, color: Get.theme.customColors.white),
    );
  }

  Widget _buildStandardDropdown() {
    final Map<String, String> standardNamesMap = {
      for (final s in _standards) s: 'Standard $s',
    };

    return CustomDropdown(
      items: _standards,
      itemNamesMap: standardNamesMap,
      hintText: 'Select Standard',
      prefixIcon: Icon(Icons.school_sharp, color: Get.theme.customColors.white),
      selectedValue: _selectedStandard,
      validator: 'Please select a standard',
      onChange: (String? value) {
        if (value != null) {
          _selectedStandard.value = value;
        }
      },
    );
  }

  Widget _buildUploadFilesField() {
    return GestureDetector(
      onTap: _showImageSourceSheet,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Get.theme.customColors.primaryColor?.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Get.theme.customColors.primaryColor!,
            width: 1.w,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.filter, color: Get.theme.customColors.primaryColor),
            Gap(10.w),
            Expanded(
              child: Text(
                'Upload Files',
                style: Get.theme.textTheme.bodyLarge!.copyWith(
                  color: Get.theme.customColors.black,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedImageRow(File image) {
    final fileName = image.path.split('/').last;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Get.theme.customColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: Get.theme.customColors.primaryColor!.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.insert_drive_file,
            size: 20.sp,
            color: Get.theme.customColors.primaryColor,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Get.theme.textTheme.bodyMedium!.copyWith(
                color: Get.theme.customColors.black,
                fontSize: 14.sp,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.remove_red_eye_outlined,
              size: 22.sp,
              color: Get.theme.customColors.primaryColor,
            ),
            onPressed: () => _showFullImagePreview(image),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              size: 22.sp,
              color: Get.theme.customColors.red,
            ),
            onPressed: () {
              _selectedImage.value = null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return CustomElevatedButton(
      text: 'Save Results',
      onPressed: () {
        if (!(_formKey.currentState?.validate() ?? false)) return;
        Get.focusScope?.unfocus();

        // TODO: call API to save results once available
        Get.back(); // For now just go back after "saving"
      },
    );
  }

  void _showImageSourceSheet() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Get.theme.customColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.T.lbl_select_profile_picture,
                style: Get.theme.textTheme.titleLarge!.copyWith(
                  color: Get.theme.customColors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 20.sp,
                ),
              ),
              Gap(20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImageSourceOption(
                    icon: Icons.camera_alt,
                    label: AppStrings.T.lbl_camera,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                  _buildImageSourceOption(
                    icon: Icons.photo_library,
                    label: AppStrings.T.lbl_gallery,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ],
              ),
              Gap(20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Get.theme.customColors.primaryColor!.withValues(
                alpha: 0.1,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40.sp,
              color: Get.theme.customColors.primaryColor,
            ),
          ),
          Gap(10.h),
          Text(
            label,
            style: Get.theme.textTheme.bodyMedium!.copyWith(
              color: Get.theme.customColors.black,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Get.back(); // Close bottom sheet

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final croppedFile = await AppImageCropper.cropImage(
          sourcePath: pickedFile.path,
          title: 'Crop Result Image',
          uiPresets: [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
        );

        if (croppedFile != null) {
          _selectedImage.value = File(croppedFile.path);
        }
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        '${AppStrings.T.lbl_failed_to_pick_image}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    }
  }

  void _showFullImagePreview(File image) {
    showDialog(
      context: Get.context!,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.all(10.w),
          child: Stack(
            children: [
              InteractiveViewer(child: Center(child: Image.file(image))),
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    _nameController.dispose();
  }

  @override
  void onInit() {}
}
