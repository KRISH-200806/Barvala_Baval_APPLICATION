import 'dart:io';
import 'package:get/get.dart';
import 'package:injectable/injectable.dart' as i;
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/admin_repository.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_business_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_user_list_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/generated/l10n.dart';

import 'package:image_cropper/image_cropper.dart';
import 'package:sabhaya_parivar/app/utils/helpers/app_image_cropper.dart';

@i.lazySingleton
@i.injectable
class SettingController extends GetxController {
  SettingController() {
    onInit();
  }

  // Use language code instead of localized string
  RxString selectedLanguageCode = 'en'.obs;
  final Rx<int> selectedReasonIndex = (-1).obs;

  final reasonController = TextEditingController();
  final declineNoteController = TextEditingController();

  // Pending Users State
  final RxList<UserModel> pendingUsers = <UserModel>[].obs;
  final RxBool isLoadingPendingUsers = false.obs;
  final RxInt pendingCount = 0.obs;

  /// True while any user approval/decline is running.
  final RxBool isApprovingUser = false.obs;

  /// Running action per user id ('approve' or 'decline'). Each row is locked
  /// on its own, so one slow request no longer blocks every other row.
  final RxMap<String, String> _userActions = <String, String>{}.obs;

  bool isUserActionRunning(String userId, String action) {
    return _userActions[userId] == action;
  }

  bool isUserBusy(String userId) => _userActions.containsKey(userId);

  void _startUserAction(String userId, String action) {
    _userActions[userId] = action;
    isApprovingUser.value = true;
  }

  void _endUserAction(String userId) {
    _userActions.remove(userId);
    isApprovingUser.value = _userActions.isNotEmpty;
  }

  // Pending Businesses State
  final RxList<PendingBusinessModel> pendingBusinesses =
      <PendingBusinessModel>[].obs;
  final RxBool isLoadingPendingBusinesses = false.obs;
  final RxInt pendingBusinessCount = 0.obs;

  /// True while any business approval/decline is running.
  final RxBool isApprovingBusiness = false.obs;

  /// Running action per business id ('approve' or 'decline').
  final RxMap<String, String> _businessActions = <String, String>{}.obs;

  bool isBusinessActionRunning(String businessId, String action) {
    return _businessActions[businessId] == action;
  }

  bool isBusinessBusy(String businessId) =>
      _businessActions.containsKey(businessId);

  void _startBusinessAction(String businessId, String action) {
    _businessActions[businessId] = action;
    isApprovingBusiness.value = true;
  }

  void _endBusinessAction(String businessId) {
    _businessActions.remove(businessId);
    isApprovingBusiness.value = _businessActions.isNotEmpty;
  }

  // Admin lists: shared requests and a short freshness window, so switching
  // tabs does not refetch everything each time.
  static const Duration _adminListFreshFor = Duration(seconds: 60);
  Future<void>? _pendingUsersInFlight;
  DateTime? _pendingUsersFetchedAt;
  Future<void>? _pendingBusinessesInFlight;
  DateTime? _pendingBusinessesFetchedAt;
  Future<void>? _announcementsInFlight;
  DateTime? _announcementsFetchedAt;

  static bool _isFresh(DateTime? at, Duration maxAge) =>
      at != null && DateTime.now().difference(at) < maxAge;

  /// Ids whose approve/decline succeeded, with the time it succeeded. A list
  /// fetch that started before that time can still return the row, so it is
  /// filtered out. A fetch that started later is trusted and clears the entry.
  final Map<String, DateTime> _resolvedUserIds = {};
  final Map<String, DateTime> _resolvedBusinessIds = {};

  /// Puts a row back at its old position after a failed approve/decline.
  static void _restoreRow<T>(
    RxList<T> list,
    T item,
    int index,
    bool Function(T) isSame,
  ) {
    if (list.any(isSame)) return;
    list.insert(index.clamp(0, list.length), item);
  }

  /// Removes the row at once when approve/decline is tapped, so the admin
  /// does not wait for the server. Returns what is needed to put it back.
  ({UserModel user, int index})? _removePendingUser(String userId) {
    final index = pendingUsers.indexWhere((user) => user.id == userId);
    if (index < 0) return null;
    final user = pendingUsers.removeAt(index);
    if (pendingCount.value > 0) pendingCount.value--;
    return (user: user, index: index);
  }

  void _restorePendingUser(({UserModel user, int index})? removed) {
    if (removed == null) return;
    final id = removed.user.id;
    if (pendingUsers.any((user) => user.id == id)) return;
    _restoreRow(pendingUsers, removed.user, removed.index, (u) => u.id == id);
    pendingCount.value++;
  }

  ({PendingBusinessModel business, int index})? _removePendingBusiness(
    String businessId,
  ) {
    final index = pendingBusinesses.indexWhere(
      (business) => business.businessId == businessId,
    );
    if (index < 0) return null;
    final business = pendingBusinesses.removeAt(index);
    if (pendingBusinessCount.value > 0) pendingBusinessCount.value--;
    return (business: business, index: index);
  }

  void _restorePendingBusiness(
    ({PendingBusinessModel business, int index})? removed,
  ) {
    if (removed == null) return;
    final id = removed.business.businessId;
    if (pendingBusinesses.any((b) => b.businessId == id)) return;
    _restoreRow(
      pendingBusinesses,
      removed.business,
      removed.index,
      (b) => b.businessId == id,
    );
    pendingBusinessCount.value++;
  }

  // Announcements State
  final RxList<Announcement> announcements = <Announcement>[].obs;
  final RxBool isLoadingAnnouncements = false.obs;
  final RxInt announcementsCount = 0.obs;
  final RxBool isSubmittingAnnouncement = false.obs;

  // Announcement Form State
  final announcementTitleController = TextEditingController();
  final announcementDateController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final Rxn<File> selectedAnnouncementImage = Rxn<File>();
  final RxnString existingAnnouncementImageUrl = RxnString();

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
  }

  /// Load saved language preference
  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString('appLocal');

    if (savedLocale != null) {
      // Determine language code from saved locale
      if (savedLocale.contains('ગુજરાતી') || savedLocale == 'gu') {
        selectedLanguageCode.value = 'gu';
      } else {
        selectedLanguageCode.value = 'en';
      }
    } else {
      selectedLanguageCode.value = 'en';
    }
  }

  void changeLanguage(String language) async {
    Locale newLocale;

    // Check if the language is Gujarati (works with both English and Gujarati UI)
    if (language.contains('ગુજરાતી') || language == 'Gujarati') {
      selectedLanguageCode.value = 'gu';
      newLocale = const Locale('gu', '');
    } else {
      selectedLanguageCode.value = 'en';
      newLocale = const Locale('en', '');
    }

    await Get.updateLocale(newLocale);
    await S.load(newLocale);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appLocal', selectedLanguageCode.value);
    update();
  }

  void deleteAccount(BuildContext buildContext) {}

  /// Fetch pending users list for admin
  /// `force: true` (pull-to-refresh, after a change) always fetches.
  Future<void> fetchPendingUsers({bool force = false}) async {
    final inFlight = _pendingUsersInFlight;
    if (inFlight != null) {
      await inFlight;
      if (!force) return;
    }
    if (!force && _isFresh(_pendingUsersFetchedAt, _adminListFreshFor)) return;
    final future = _fetchPendingUsersRequest();
    _pendingUsersInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_pendingUsersInFlight, future)) {
        _pendingUsersInFlight = null;
      }
    }
  }

  Future<void> _fetchPendingUsersRequest() async {
    // Existing rows stay visible while the list reloads.
    isLoadingPendingUsers.value = true;
    final startedAt = DateTime.now();

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).getPendingUserList();

      if (response.status) {
        _resolvedUserIds.removeWhere((_, at) => at.isBefore(startedAt));
        // Rows with a running or just-finished action are already removed
        // on screen; do not bring them back.
        final users = response.users
            .where(
              (user) =>
                  !_userActions.containsKey(user.id) &&
                  !_resolvedUserIds.containsKey(user.id),
            )
            .toList();
        final hidden = response.users.length - users.length;
        pendingUsers.value = users;
        final count = response.pendingCount - hidden;
        pendingCount.value = count < users.length ? users.length : count;
        _pendingUsersFetchedAt = DateTime.now();
      } else {
        pendingUsers.clear();
        pendingCount.value = 0;
      }
    } on DioException catch (e) {
      Get.log('Error fetching pending users: $e');
      pendingUsers.clear();
      pendingCount.value = 0;
    } catch (e) {
      Get.log('Error fetching pending users: $e');
      pendingUsers.clear();
      pendingCount.value = 0;
    } finally {
      isLoadingPendingUsers.value = false;
    }
  }

  /// Approve a user
  Future<void> approveUser(String userId) async {
    if (isUserBusy(userId)) return;
    _startUserAction(userId, 'approve');
    final removed = _removePendingUser(userId);
    var succeeded = false;

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).approveUser(userId: userId);

      if (response.status) {
        // The row was already removed when the button was tapped.
        succeeded = true;
        _resolvedUserIds[userId] = DateTime.now();

        Get.snackbar(
          AppStrings.T.lbl_success,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_success,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.green!,
          colorText: Get.theme.customColors.white!,
        );
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error approving user: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error approving user: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      if (!succeeded) _restorePendingUser(removed);
      _endUserAction(userId);
    }
  }

  /// Decline a user with a note
  Future<void> declineUser(String userId, String note) async {
    if (isUserBusy(userId)) return;
    _startUserAction(userId, 'decline');
    final removed = _removePendingUser(userId);
    var succeeded = false;
    // The note is already captured; clear the shared field now so a second
    // decline dialog starts empty.
    declineNoteController.clear();

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).approveUser(userId: userId, status: false, note: note);

      if (response.status) {
        // The row was already removed when the button was tapped.
        succeeded = true;
        _resolvedUserIds[userId] = DateTime.now();

        Get.snackbar(
          AppStrings.T.lbl_success,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_user_declined_success,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.green!,
          colorText: Get.theme.customColors.white!,
        );
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_something_went_wrong_try_again,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error declining user: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error declining user: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      if (!succeeded) _restorePendingUser(removed);
      _endUserAction(userId);
    }
  }

  /// Fetch pending businesses list for admin
  /// `force: true` (pull-to-refresh, after a change) always fetches.
  Future<void> fetchPendingBusinesses({bool force = false}) async {
    final inFlight = _pendingBusinessesInFlight;
    if (inFlight != null) {
      await inFlight;
      if (!force) return;
    }
    if (!force && _isFresh(_pendingBusinessesFetchedAt, _adminListFreshFor)) {
      return;
    }
    final future = _fetchPendingBusinessesRequest();
    _pendingBusinessesInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_pendingBusinessesInFlight, future)) {
        _pendingBusinessesInFlight = null;
      }
    }
  }

  Future<void> _fetchPendingBusinessesRequest() async {
    // Existing rows stay visible while the list reloads.
    isLoadingPendingBusinesses.value = true;
    final startedAt = DateTime.now();

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).getPendingBusinessList();

      if (response.status) {
        _resolvedBusinessIds.removeWhere((_, at) => at.isBefore(startedAt));
        // Rows with a running or just-finished action are already removed
        // on screen; do not bring them back.
        final businesses = response.pendingBusinesses
            .where(
              (business) =>
                  !_businessActions.containsKey(business.businessId) &&
                  !_resolvedBusinessIds.containsKey(business.businessId),
            )
            .toList();
        final hidden = response.pendingBusinesses.length - businesses.length;
        pendingBusinesses.value = businesses;
        final count = response.pendingCount - hidden;
        pendingBusinessCount.value = count < businesses.length
            ? businesses.length
            : count;
        _pendingBusinessesFetchedAt = DateTime.now();
      } else {
        pendingBusinesses.clear();
        pendingBusinessCount.value = 0;
      }
    } on DioException catch (e) {
      Get.log('Error fetching pending businesses: $e');
      pendingBusinesses.clear();
      pendingBusinessCount.value = 0;
    } catch (e) {
      Get.log('Error fetching pending businesses: $e');
      pendingBusinesses.clear();
      pendingBusinessCount.value = 0;
    } finally {
      isLoadingPendingBusinesses.value = false;
    }
  }

  /// Approve a business
  Future<void> approveBusiness(String businessId) async {
    if (isBusinessBusy(businessId)) return;
    _startBusinessAction(businessId, 'approve');
    final removed = _removePendingBusiness(businessId);
    var succeeded = false;

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).approveDeclineBusiness(businessId: businessId, isApprove: true);

      if (response.status) {
        // The row was already removed when the button was tapped.
        succeeded = true;
        _resolvedBusinessIds[businessId] = DateTime.now();
        Get.snackbar(
          AppStrings.T.lbl_success,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_successful,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.green!,
          colorText: Get.theme.customColors.white!,
        );
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_something_went_wrong_try_again,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error approving business: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error approving business: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      if (!succeeded) _restorePendingBusiness(removed);
      _endBusinessAction(businessId);
    }
  }

  /// Decline a business with a note
  Future<void> declineBusiness(String businessId, String note) async {
    if (isBusinessBusy(businessId)) return;
    _startBusinessAction(businessId, 'decline');
    final removed = _removePendingBusiness(businessId);
    var succeeded = false;
    // The note is already captured; clear the shared field now so a second
    // decline dialog starts empty.
    declineNoteController.clear();

    try {
      final response = await AdminRepository(apiClient: ApiClient())
          .approveDeclineBusiness(
            businessId: businessId,
            isApprove: false,
            note: note,
          );

      if (response.status) {
        // The row was already removed when the button was tapped.
        succeeded = true;
        _resolvedBusinessIds[businessId] = DateTime.now();

        Get.snackbar(
          AppStrings.T.lbl_success,
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.green!,
          colorText: Get.theme.customColors.white!,
        );
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error declining business: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error declining business: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      if (!succeeded) _restorePendingBusiness(removed);
      _endBusinessAction(businessId);
    }
  }

  /// Fetch announcements list for admin
  /// `force: true` (pull-to-refresh, after a change) always fetches.
  Future<void> fetchAnnouncements({bool force = false}) async {
    final inFlight = _announcementsInFlight;
    if (inFlight != null) {
      await inFlight;
      if (!force) return;
    }
    if (!force && _isFresh(_announcementsFetchedAt, _adminListFreshFor)) return;
    final future = _fetchAnnouncementsRequest();
    _announcementsInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_announcementsInFlight, future)) {
        _announcementsInFlight = null;
      }
    }
  }

  Future<void> _fetchAnnouncementsRequest() async {
    // Existing rows stay visible while the list reloads.
    isLoadingAnnouncements.value = true;

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).getAnnouncementList();

      if (response.results.status) {
        announcements.value = response.results.announcements;
        announcementsCount.value = response.count;
        _announcementsFetchedAt = DateTime.now();
      } else {
        announcements.clear();
        announcementsCount.value = 0;
      }
    } on DioException catch (e) {
      Get.log('Error fetching announcements: $e');
      announcements.clear();
      announcementsCount.value = 0;
    } catch (e) {
      Get.log('Error fetching announcements: $e');
      announcements.clear();
      announcementsCount.value = 0;
    } finally {
      isLoadingAnnouncements.value = false;
    }
  }

  /// Pick image for announcement
  Future<void> pickAnnouncementImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        final croppedFile = await AppImageCropper.cropImage(
          sourcePath: image.path,
          title: 'Crop Announcement Image',
          uiPresets: [
            CropAspectRatioPreset.ratio16x9,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.original,
          ],
        );

        if (croppedFile != null) {
          selectedAnnouncementImage.value = File(croppedFile.path);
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

  /// Clear the selected announcement image (revert to existing)
  void clearSelectedAnnouncementImage() {
    selectedAnnouncementImage.value = null;
  }

  /// Clear announcement form
  void clearAnnouncementForm() {
    announcementTitleController.clear();
    announcementDateController.clear();
    selectedAnnouncementImage.value = null;
    existingAnnouncementImageUrl.value = null;
  }

  /// Populate announcement form for edit mode
  void populateAnnouncementForm(Announcement announcement) {
    announcementTitleController.text = announcement.title;
    announcementDateController.text = AppDateUtils.formatDdMmYyyy(
      announcement.date,
    );
    existingAnnouncementImageUrl.value = announcement.image;
    selectedAnnouncementImage.value = null;
  }

  /// Select date for announcement
  Future<void> selectAnnouncementDate(BuildContext context) async {
    DateTime initial = DateTime.now();
    final currentText = announcementDateController.text.trim();
    if (currentText.isNotEmpty) {
      initial = AppDateUtils.parse(currentText) ?? initial;
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(3030),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      announcementDateController.text = AppDateUtils.formatDdMmYyyy(picked);
    }
  }

  /// Create a new announcement
  Future<void> createAnnouncement({
    required String title,
    required String date,
    required File image,
  }) async {
    if (isSubmittingAnnouncement.value) return;
    isSubmittingAnnouncement.value = true;

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).createAnnouncement(title: title, date: date, image: image);

      if (response.status) {
        clearAnnouncementForm();
        // Refresh announcements list
        fetchAnnouncements(force: true);
        Get.back();
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_something_went_wrong_try_again,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error creating announcement: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error creating announcement: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      isSubmittingAnnouncement.value = false;
    }
  }

  /// Update an existing announcement
  Future<void> updateAnnouncement({
    required String announcementId,
    required String title,
    required String date,
    File? image,
  }) async {
    if (isSubmittingAnnouncement.value) return;
    isSubmittingAnnouncement.value = true;

    try {
      final response = await AdminRepository(apiClient: ApiClient())
          .updateAnnouncement(
            announcementId: announcementId,
            title: title,
            date: date,
            image: image,
          );

      if (response.status) {
        clearAnnouncementForm();
        // Refresh announcements list
        fetchAnnouncements(force: true);
        Get.back();
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message.isNotEmpty
              ? response.message
              : AppStrings.T.lbl_something_went_wrong_try_again,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error updating announcement: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error updating announcement: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      isSubmittingAnnouncement.value = false;
    }
  }

  /// Delete an announcement
  Future<void> deleteAnnouncement(String announcementId) async {
    if (isSubmittingAnnouncement.value) return;
    isSubmittingAnnouncement.value = true;

    try {
      final response = await AdminRepository(
        apiClient: ApiClient(),
      ).deleteAnnouncement(announcementId: announcementId);

      if (response.status) {
        announcements.removeWhere((a) => a.id == announcementId);
        announcementsCount.value = announcements.length;

        Get.snackbar(
          AppStrings.T.lbl_success,
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.green!,
          colorText: Get.theme.customColors.white!,
        );
      } else {
        Get.snackbar(
          AppStrings.T.lbl_error,
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.customColors.red!,
          colorText: Get.theme.customColors.white!,
        );
      }
    } on DioException catch (e) {
      Get.log('Error deleting announcement: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } catch (e) {
      Get.log('Error deleting announcement: $e');
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_something_went_wrong_try_again,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
        colorText: Get.theme.customColors.white!,
      );
    } finally {
      isSubmittingAnnouncement.value = false;
    }
  }

  @override
  void onClose() {
    reasonController.dispose();
    declineNoteController.dispose();
    announcementTitleController.dispose();
    announcementDateController.dispose();
    super.onClose();
  }
}
