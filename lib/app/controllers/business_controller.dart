import 'dart:async';
import 'package:get/get.dart';
import 'package:injectable/injectable.dart' as i;
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/business_repository.dart';
import 'package:sabhaya_parivar/app/data/models/businessModel/all_business_get_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/category_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/sub_catrgory_model.dart';
import 'dart:io';
import 'package:image_cropper/image_cropper.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/app_image_cropper.dart';

@i.lazySingleton
@i.injectable
class BusinessController extends GetxController {
  BusinessController() {
    onInit();
  }

  // Text Controllers for Add/Edit Business Form
  final businessNameController = TextEditingController();
  final businessAddressController = TextEditingController();
  final businessPhoneController = TextEditingController();
  final businessWhatsappController = TextEditingController();

  // Image Picker
  final ImagePicker _imagePicker = ImagePicker();
  final Rxn<File> selectedBannerImage = Rxn<File>();

  // Observable variables
  final Rx<bool> isLoading = false.obs;
  final Rx<bool> isLoadingMainCategory = false.obs;
  final Rx<bool> isLoadingSubCategory = false.obs;
  final Rxn<MainCategoryResponse> mainCategoryData =
      Rxn<MainCategoryResponse>();
  final Rxn<SubCategoryResponse> subCategoryData = Rxn<SubCategoryResponse>();
  final Rxn<BusinessAdvertisementResponse> businessData =
      Rxn<BusinessAdvertisementResponse>();

  // Selected values for dropdowns
  final RxString selectedCategoryId = ''.obs;
  final RxString selectedSubCategoryId = ''.obs;
  final RxString selectedCategoryName = ''.obs;
  final RxString selectedSubCategoryName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Load initial data
    loadMainCategories();
  }

  /// Load main categories for business
  Future<void> loadMainCategories() async {
    try {
      isLoadingMainCategory.value = true;
      final response = await BusinessRepository(
        apiClient: ApiClient(),
      ).mainCategoryApi();
      if (response.status == true) {
        mainCategoryData.value = response;
        Get.log("✅ Main categories loaded successfully");
      } else {
        Get.log("⚠️ No main categories found or status false");
      }
    } catch (e) {
      Get.log("❌ Error fetching main categories: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_load_main_category);
    } finally {
      isLoadingMainCategory.value = false;
    }
  }

  /// Load sub-categories based on selected main category
  Future<void> loadSubCategories(String categoryId) async {
    try {
      isLoadingSubCategory.value = true;
      final response = await BusinessRepository(
        apiClient: ApiClient(),
      ).subCategoryApi(id: categoryId);
      if (response.status == true) {
        subCategoryData.value = response;
        Get.log(
          "✅ Sub-categories loaded successfully for category ID: $categoryId",
        );
      } else {
        Get.log("⚠️ No sub-categories found for category ID: $categoryId");
        subCategoryData.value = SubCategoryResponse(
          status: false,
          message: response.message,
          data: [],
        );
      }
    } catch (e) {
      Get.log("❌ Error fetching sub-categories for ID $categoryId: $e");
      if (e is DioException) {
        _handleApiError(e, AppStrings.T.lbl_failed_to_load_sub_category);
      } else {
        Get.log("Error details: $e");
        subCategoryData.value = SubCategoryResponse(
          status: false,
          message: AppStrings.T.lbl_error_loading_data,
          data: [],
        );
      }
    } finally {
      isLoadingSubCategory.value = false;
    }
  }

  /// Handle category selection
  void onCategorySelected(String categoryId, String categoryName) {
    selectedCategoryId.value = categoryId;
    selectedCategoryName.value = categoryName;

    // Clear sub-category when category changes
    selectedSubCategoryId.value = '';
    selectedSubCategoryName.value = '';
    subCategoryData.value = null;

    // Load sub-categories for selected category
    if (categoryId.trim().isNotEmpty) {
      loadSubCategories(categoryId.trim());
    }

    Get.log("Selected Category: $categoryName (ID: $categoryId)");
  }

  /// Handle sub-category selection
  void onSubCategorySelected(String subCategoryId, String subCategoryName) {
    selectedSubCategoryId.value = subCategoryId;
    selectedSubCategoryName.value = subCategoryName;
    Get.log("Selected Sub-Category: $subCategoryName (ID: $subCategoryId)");
  }

  /// Validate business form
  /// Validate business form
  /// Banner is required for creation but optional for updates
  bool validateBusinessForm({bool isEditMode = false}) {
    if (businessNameController.text.trim().isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_please_enter_business_name,
      );
      return false;
    }

    if (businessAddressController.text.trim().isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_please_enter_business_address,
      );
      return false;
    }

    if (businessPhoneController.text.trim().isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_please_enter_phone_number,
      );
      return false;
    }

    if (businessPhoneController.text.trim().length != 10) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_phone_number_must_be_10_digits,
      );
      return false;
    }

    if (businessWhatsappController.text.trim().isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_please_enter_whatsapp_number,
      );
      return false;
    }

    if (businessWhatsappController.text.trim().length != 10) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_whatsapp_number_must_be_10_digits,
      );
      return false;
    }

    if (selectedCategoryId.value.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_please_select_main_category,
      );
      return false;
    }

    if (selectedSubCategoryId.value.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_please_select_sub_category,
      );
      return false;
    }

    return true;
  }

  /// Pick banner image from camera or gallery and crop it
  Future<void> pickBannerImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final croppedFile = await AppImageCropper.cropImage(
          sourcePath: pickedFile.path,
          title: 'Crop Business Banner',
          uiPresets: [
            CropAspectRatioPreset.ratio16x9,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.original,
          ],
        );

        if (croppedFile != null) {
          selectedBannerImage.value = File(croppedFile.path);
        }
      }
    } catch (e) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: '${AppStrings.T.lbl_failed_to_pick_image}: $e',
      );
    }
  }

  /// Clear all business form fields
  void clearBusinessForm() {
    businessNameController.clear();
    businessAddressController.clear();
    businessPhoneController.clear();
    businessWhatsappController.clear();
    selectedBannerImage.value = null;
    selectedCategoryId.value = '';
    selectedSubCategoryId.value = '';
    selectedCategoryName.value = '';
    selectedSubCategoryName.value = '';

    subCategoryData.value = null;
  }

  /// Centralized error handling helper
  void _handleApiError(dynamic error, String customMessage) {
    String message = customMessage;

    if (error is DioException) {
      // Try to extract error message from API response
      if (error.response?.data is Map<String, dynamic>) {
        final responseData = error.response?.data as Map<String, dynamic>?;
        message = responseData?['message'] ?? customMessage;
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        message = AppStrings.T.lbl_connection_timeout_msg;
      } else if (error.type == DioExceptionType.connectionError) {
        message = AppStrings.T.lbl_no_internet_msg;
      }
    }

    AppSnackbar.showError(
      title: AppStrings.T.lbl_error,
      message: message,
    );
  }

  Future<void> createBusiness() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;

      final response = await BusinessRepository(apiClient: ApiClient())
          .createBusinessApi(
            name: businessNameController.text.trim(),
            category: selectedCategoryId.value,
            subCategory: selectedSubCategoryId.value,
            address: businessAddressController.text.trim(),
            phone: businessPhoneController.text.trim(),
            whatsapp: businessWhatsappController.text.trim(),
            banner: selectedBannerImage.value,
          );

      if (response.status ?? false) {
        clearBusinessForm();

        // Refresh profile data to get the updated business list. Not awaited:
        // the list updates reactively, so the user does not wait for a
        // second request before the screen closes.
        unawaited(getIt<HomeController>().userProfileApi(force: true));

        AppSnackbar.showSuccess(
          title: AppStrings.T.lbl_success,
          message: response.message ?? 'Business created successfully',
        );

        Get.back();
      } else {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: response.message ?? AppStrings.T.lbl_failed_to_create_business,
        );
      }
    } catch (e) {
      Get.log("❌ Error creating business: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_create_business);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateBusiness(String businessId) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;

      final response = await BusinessRepository(apiClient: ApiClient())
          .updateBusinessApi(
            businessId: businessId,
            name: businessNameController.text.trim(),
            category: selectedCategoryId.value,
            subCategory: selectedSubCategoryId.value,
            address: businessAddressController.text.trim(),
            phone: businessPhoneController.text.trim(),
            whatsapp: businessWhatsappController.text.trim(),
            banner:
                selectedBannerImage.value, // validated in validateBusinessForm
          );

      if (response.status ?? false) {
        clearBusinessForm();

        // Refresh profile data to get the updated business list. Not awaited:
        // the list updates reactively once the profile arrives.
        unawaited(getIt<HomeController>().userProfileApi(force: true));

        AppSnackbar.showSuccess(
          title: AppStrings.T.lbl_success,
          message: response.message ?? 'Business updated successfully',
        );

        Get.back();
      } else {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: response.message ?? AppStrings.T.lbl_failed_to_update_business,
        );
      }
    } catch (e) {
      Get.log("❌ Error updating business: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_update_business);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteBusiness(String businessId) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;

      final response = await BusinessRepository(
        apiClient: ApiClient(),
      ).deleteBusinessApi(businessId: businessId);

      if (response.status ?? false) {
        // Refresh profile data to get the updated business list
        final homeController = getIt<HomeController>();
        await homeController.userProfileApi(force: true);

        AppSnackbar.showSuccess(
          title: AppStrings.T.lbl_success,
          message: response.message ?? 'Business deleted successfully',
        );
      } else {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: response.message ?? AppStrings.T.lbl_failed_to_delete_business,
        );
      }
    } catch (e) {
      Get.log("❌ Error deleting business: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_delete_business);
    } finally {
      isLoading.value = false;
    }
  }

  /// Separate from [isLoading], so reporting never disables the business
  /// form, and a second report tap is ignored while one is sending.
  final RxBool isReporting = false.obs;

  Future<Map<String, dynamic>> reportBusiness({
    required String businessId,
    required String reason,
    required String description,
  }) async {
    if (isReporting.value) {
      return {'status': false, 'message': 'Report already in progress'};
    }
    try {
      isReporting.value = true;
      final response = await BusinessRepository(apiClient: ApiClient())
          .reportBusinessApi(
            businessId: businessId,
            reason: reason,
            description: description,
          );
      return response;
    } catch (e) {
      Get.log("❌ Error reporting business: $e");
      rethrow;
    } finally {
      isReporting.value = false;
    }
  }

  @override
  void onClose() {
    businessNameController.dispose();
    businessAddressController.dispose();
    businessPhoneController.dispose();
    businessWhatsappController.dispose();
    super.onClose();
  }
}
