import 'dart:async';
import 'package:get/get.dart';
import 'package:injectable/injectable.dart' as i;
import 'package:baravala_baval/app/data/apis/api_client/api_client.dart';
import 'package:baravala_baval/app/data/apis/repository/auth_repository.dart';
import 'package:baravala_baval/app/data/apis/repository/business_repository.dart';
import 'package:baravala_baval/app/data/apis/repository/profile_repository.dart';
import 'package:baravala_baval/app/data/apis/repository/village_repository.dart';
import 'package:baravala_baval/app/data/models/businessModel/all_business_get_model.dart';
import 'package:baravala_baval/app/data/models/business_model/category_model.dart';
import 'package:baravala_baval/app/data/models/business_model/sub_catrgory_model.dart';
import 'package:baravala_baval/app/data/models/home/business_model.dart';
import 'package:baravala_baval/app/data/models/profile/profile_complete_model.dart';
import 'package:baravala_baval/app/data/models/profile/profile_model.dart';
import 'package:baravala_baval/app/data/models/profile/member_details_model.dart';
import 'package:baravala_baval/app/data/models/profile/user_profile_model.dart';
import 'package:baravala_baval/app/data/models/villageData/register_village_model.dart';
import 'package:baravala_baval/app/services/app_version_service.dart';
import 'package:baravala_baval/app/services/session_manager.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';

@i.lazySingleton
@i.injectable
class HomeController extends GetxController {
  HomeController() {
    onInit();
  }

  final searchController = TextEditingController();
  final myBusinessSearchController = TextEditingController();
  final RxList<BusinessModel> filteredBusinesses = <BusinessModel>[].obs;
  var copiedText = ''.obs;

  // Debounce timers for search
  Timer? _memberSearchDebounce;
  Timer? _businessSearchDebounce;
  RxList<BusinessAdvertisementResponse> businessList =
      <BusinessAdvertisementResponse>[].obs;
  final Rx<bool> isLoadingMainCategory = false.obs;
  final Rxn<MainCategoryResponse> mainCategoryData =
      Rxn<MainCategoryResponse>();

  final Rx<bool> isLoadingSubCategory = false.obs;
  final Rxn<SubCategoryResponse> subCategoryData = Rxn<SubCategoryResponse>();

  // For My Business screen local search
  final RxList<dynamic> filteredMyBusinesses = <dynamic>[].obs;
  final RxList<dynamic> allMyBusinesses = <dynamic>[].obs;

  // For Baravala Baval screen member filtering
  final RxList<dynamic> filteredMembers = <dynamic>[].obs;
  final RxList<dynamic> allMembers = <dynamic>[].obs;
  final RxList<dynamic> masterMembers = <dynamic>[].obs;
  final RxList<UserData> _allServerMembers = <UserData>[].obs;
  final RxList<Advertisement> _allServerBusinesses = <Advertisement>[].obs;
  final selectedMemberDistrictFilter = Rxn<String>();
  final selectedMemberSubDistrictFilter = Rxn<String>();
  final selectedMemberVillageFilter = Rxn<String>();
  final selectedMemberBloodGroupFilter = Rxn<String>();
  final selectedMemberSurnameFilter = Rxn<String>();
  final selectedMemberBusinessCategoryFilter = Rxn<String>();
  final selectedMemberBusinessSubCategoryFilter = Rxn<String>();
  final isSearchingMembers = false.obs;
  final isAscendingSort = true.obs;

  final Rx<bool> isLoadingRegisterVillage = false.obs;
  final Rxn<RegisterVillageModel> registerVillageData =
      Rxn<RegisterVillageModel>();

  var profileCompleteData = Rx<ProfileCompleteModel>(
    ProfileCompleteModel(
      status: false,
      message: '',
      data: UserProfileData(completionPercentage: '', username: ''),
    ),
  );

  var profileData = Rx<UserDataResponse>(
    UserDataResponse(
      status: false,
      message: '',
      memberData: MemberData(
        id: '',
        name: "",
        profileImage: "",
        fatherName: "",
        surName: "",
        email: "",
        bloodGroup: "",
        residentAddress: "",
        village: "",
        subDivision: "",
        district: "",
        isVolunteer: false,
        gender: null,
        phoneNumber: "",
        dateOfBirth: "",
        education: "",
        businessDetails: [],
      ),
    ),
  );

  var memberdata = Rx<UserListResponse>(
    UserListResponse(
      count: 0,
      next: null,
      previous: null,
      results: UserListResult(status: false, message: '', usersData: []),
    ),
  );
  final businessData = Rxn<BusinessAdvertisementResponse>();
  final filteredBusinessData =
      Rxn<BusinessAdvertisementResponse>(); // For filtered results
  final masterAdvertisements = <Advertisement>[].obs;
  var currentIndex = 0.obs;

  // Flag to track if data needs refresh
  var needsRefresh = false.obs;

  // Loading states for each API call
  var isLoadingProfileComplete = false.obs;
  var isLoadingUserProfile = false.obs;
  var isLoadingMembers = false.obs;
  var isLoadingBusiness = false.obs;

  // Pagination for business list
  var currentBusinessPage = 1.obs;
  var hasMoreBusinesses = true.obs;
  var isLoadingMoreBusinesses = false.obs;

  // Pagination for member list
  var currentMemberPage = 1.obs;
  var hasMoreMembers = true.obs;
  var isLoadingMoreMembers = false.obs;

  void changeIndex(int index) {
    currentIndex.value = index;
  }

  var businessTypes = <String>[].obs;

  var villages = <String>[].obs;

  var businesses = <BusinessModel>[].obs;
  var selectedBusinessType = Rxn<String>();
  var selectedVillage = Rxn<String>();
  var selectedRegisterVillage = Rxn<String>(); // For register village filter

  @override
  void onInit() {
    super.onInit();
    currentIndex.value = 0;
    filteredBusinesses.value = businesses;
    // Pre-fetch user profile to ensure ownership detection is instantly available
    if (SessionManager.hasSession) {
      userProfileApi();
    }
  }

  void filterBusinesses(String query) {
    if (query.isEmpty) {
      filteredBusinesses.value = businesses;
    } else {
      filteredBusinesses.value = businesses
          .where(
            (business) => business.businessName.toLowerCase().contains(
              query.toLowerCase(),
            ),
          )
          .toList();
    }
  }

  final selectedMyBusinessCategory = Rxn<String>();
  final selectedMyBusinessSubCategory = Rxn<String>();

  // Filter My Businesses by name/title, category, and sub-category
  void filterMyBusinesses([String? query]) {
    final searchQuery = (query ?? myBusinessSearchController.text)
        .trim()
        .toLowerCase();

    // 1. Resolve category name from selected ID or raw name
    String? categoryName;
    if (selectedMyBusinessCategory.value != null &&
        selectedMyBusinessCategory.value!.isNotEmpty) {
      final val = selectedMyBusinessCategory.value!;
      final cat = mainCategoryData.value?.data?.firstWhere(
        (c) =>
            c.id.toString() == val ||
            c.name?.toLowerCase() == val.toLowerCase(),
        orElse: () => MainCategory(id: null, name: null),
      );
      categoryName = (cat?.name ?? val).toLowerCase();
    }

    // 2. Resolve sub-category name from selected ID or raw name
    String? subCategoryName;
    if (selectedMyBusinessSubCategory.value != null &&
        selectedMyBusinessSubCategory.value!.isNotEmpty) {
      final val = selectedMyBusinessSubCategory.value!;
      final sc = subCategoryData.value?.data?.firstWhere(
        (s) =>
            s.id.toString() == val ||
            s.name?.toLowerCase() == val.toLowerCase(),
        orElse: () => SubCategory(id: null, name: null),
      );
      subCategoryName = (sc?.name ?? val).toLowerCase();
    }

    if (searchQuery.isEmpty &&
        categoryName == null &&
        subCategoryName == null) {
      filteredMyBusinesses.value = allMyBusinesses;
      return;
    }

    filteredMyBusinesses.value = allMyBusinesses.where((business) {
      final bName = (business.name ?? '').toString().toLowerCase();
      final bCategory = (business.category ?? '').toString().toLowerCase();
      final bSubCategory = (business.subCategory ?? '')
          .toString()
          .toLowerCase();
      final bAddress = (business.address ?? '').toString().toLowerCase();

      final matchesSearch =
          searchQuery.isEmpty ||
          bName.contains(searchQuery) ||
          bCategory.contains(searchQuery) ||
          bSubCategory.contains(searchQuery) ||
          bAddress.contains(searchQuery);

      final matchesCategory =
          categoryName == null ||
          bCategory == categoryName ||
          (selectedMyBusinessCategory.value != null &&
              bCategory == selectedMyBusinessCategory.value!.toLowerCase());

      final matchesSubCategory =
          subCategoryName == null ||
          bSubCategory == subCategoryName ||
          (selectedMyBusinessSubCategory.value != null &&
              bSubCategory ==
                  selectedMyBusinessSubCategory.value!.toLowerCase());

      return matchesSearch && matchesCategory && matchesSubCategory;
    }).toList();
  }

  // Initialize my businesses list
  void initializeMyBusinesses(List<dynamic> businesses) {
    allMyBusinesses.value = businesses;
    filterMyBusinesses();
  }

  /// Determines if the current authenticated user owns this business
  bool isBusinessOwner(Advertisement advertisement) {
    final currentUserId = getIt<SharedPreferences>().userId;
    final memberData = profileData.value.memberData;
    final currentMemberId = memberData?.id;

    // Helper to normalize phone numbers (e.g., +91 98765 43210 -> 9876543210)
    String normalizePhone(String? phone) {
      if (phone == null || phone.isEmpty) return '';
      final digits = phone.replaceAll(_nonDigitRegex, '');
      return digits.length >= 10
          ? digits.substring(digits.length - 10)
          : digits;
    }

    // 1. Check direct user ID / member ID
    if (advertisement.userId != null && advertisement.userId!.isNotEmpty) {
      if (currentUserId.isNotEmpty && advertisement.userId == currentUserId) {
        return true;
      }
      if (currentMemberId != null &&
          currentMemberId.isNotEmpty &&
          advertisement.userId == currentMemberId) {
        return true;
      }
    }

    // 2. Check if business ID matches any business in current user's business list
    final userBusinessDetails = memberData?.businessDetails ?? [];
    if (advertisement.id.isNotEmpty) {
      if (userBusinessDetails.any(
        (b) => b.businessId.isNotEmpty && b.businessId == advertisement.id,
      )) {
        return true;
      }
      if (allMyBusinesses.isNotEmpty) {
        if (allMyBusinesses.any((b) {
          final bId = (b is BusinessDetails)
              ? b.businessId
              : ((b is MemberBusinessDetail) ? b.businessId : '');
          return bId.isNotEmpty && bId == advertisement.id;
        })) {
          return true;
        }
      }
    }

    // 3. Compare mobile numbers (normalized last 10 digits)
    final userPhoneNormalized = normalizePhone(memberData?.phoneNumber);
    final adUserMobileNormalized = normalizePhone(advertisement.userMobile);
    final adPhoneNormalized = normalizePhone(advertisement.phone);
    final adWhatsappNormalized = normalizePhone(advertisement.whatsapp);

    if (userPhoneNormalized.isNotEmpty) {
      if (adUserMobileNormalized.isNotEmpty &&
          adUserMobileNormalized == userPhoneNormalized) {
        return true;
      }
      if (adPhoneNormalized.isNotEmpty &&
          adPhoneNormalized == userPhoneNormalized) {
        return true;
      }
      if (adWhatsappNormalized.isNotEmpty &&
          adWhatsappNormalized == userPhoneNormalized) {
        return true;
      }
    }

    // 4. Compare with each registered business phone and WhatsApp
    for (final b in userBusinessDetails) {
      final bPhoneNormalized = normalizePhone(b.phone);
      final bWhatsappNormalized = normalizePhone(b.whatsapp);
      if (bPhoneNormalized.isNotEmpty) {
        if (adPhoneNormalized.isNotEmpty &&
            adPhoneNormalized == bPhoneNormalized) {
          return true;
        }
        if (adUserMobileNormalized.isNotEmpty &&
            adUserMobileNormalized == bPhoneNormalized) {
          return true;
        }
      }
      if (bWhatsappNormalized.isNotEmpty) {
        if (adWhatsappNormalized.isNotEmpty &&
            adWhatsappNormalized == bWhatsappNormalized) {
          return true;
        }
      }

      // Check matching business names if both have non-empty and non-trivial names
      final bName = b.name.trim().toLowerCase();
      final adBizName = advertisement.businessName.trim().toLowerCase();
      final adName = advertisement.name.trim().toLowerCase();
      if (bName.isNotEmpty && (bName == adBizName || bName == adName)) {
        if (bPhoneNormalized == adPhoneNormalized ||
            bPhoneNormalized == adUserMobileNormalized ||
            (memberData?.name.trim().isNotEmpty == true &&
                adName.contains(memberData!.name.trim().toLowerCase()))) {
          return true;
        }
      }
    }

    // 5. Compare User Name if available
    final currentUserName = memberData?.name.trim().toLowerCase() ?? '';
    final currentUserSurname = memberData?.surName.trim().toLowerCase() ?? '';
    if (currentUserName.isNotEmpty && advertisement.name.trim().isNotEmpty) {
      final adOwnerName = advertisement.name.trim().toLowerCase();
      if (adOwnerName == currentUserName ||
          (currentUserSurname.isNotEmpty &&
              adOwnerName == '$currentUserName $currentUserSurname')) {
        if (userPhoneNormalized.isNotEmpty &&
            (adUserMobileNormalized == userPhoneNormalized ||
                adPhoneNormalized == userPhoneNormalized)) {
          return true;
        }
      }
    }

    return false;
  }

  /// Immediately removes a business from local state after it is reported or deleted,
  /// causing the UI on HomeScreen, BusinessScreen, etc., to reactively update without a reload.
  void removeBusinessById(String businessId) {
    if (businessId.trim().isEmpty) return;

    // 1. Remove from businessData
    if (businessData.value != null && businessData.value!.results != null) {
      final currentList = businessData.value!.results!.advertisements;
      final updatedList = currentList
          .where((ad) => ad.id != businessId)
          .toList();
      businessData.value = businessData.value!.copyWith(
        count: (businessData.value!.count > 0)
            ? businessData.value!.count - 1
            : 0,
        results: businessData.value!.results!.copyWith(
          advertisements: updatedList,
        ),
      );
      businessData.refresh();
    }

    // 2. Remove from filteredBusinessData
    if (filteredBusinessData.value != null &&
        filteredBusinessData.value!.results != null) {
      final currentFilteredList =
          filteredBusinessData.value!.results!.advertisements;
      final updatedFilteredList = currentFilteredList
          .where((ad) => ad.id != businessId)
          .toList();
      filteredBusinessData.value = filteredBusinessData.value!.copyWith(
        count: (filteredBusinessData.value!.count > 0)
            ? filteredBusinessData.value!.count - 1
            : 0,
        results: filteredBusinessData.value!.results!.copyWith(
          advertisements: updatedFilteredList,
        ),
      );
      filteredBusinessData.refresh();
    }
  }

  void applyFilters() {
    final businessId = selectedVillage.value ?? selectedBusinessType.value;
    final villageId = selectedRegisterVillage.value;

    filteredBusinessData.value = null;
    businessViewApi(
      businessId: businessId,
      villageId: villageId,
      searchQuery: searchController.text.isEmpty ? null : searchController.text,
      isRefresh: true,
    );

    Get.log(
      "✅ Applied filters via API (/api/business/): BusinessId=$businessId, RegisterVillage=$villageId",
    );
  }

  void resetFilters() {
    selectedBusinessType.value = null;
    selectedVillage.value = null;
    selectedRegisterVillage.value = null;
    subCategoryData.value = null;
    filteredBusinessData.value = null;
    businessViewApi(
      searchQuery: searchController.text.isEmpty ? null : searchController.text,
      isRefresh: true,
    );
    Get.log("✅ Filters reset, re-fetched all businesses from API");
  }

  // Member filtering methods & getters
  int get totalMembersCount {
    if (memberdata.value.count > 0) {
      return memberdata.value.count;
    }
    return allMembers.length;
  }

  int get totalBusinessCount {
    if (businessData.value?.count != null && businessData.value!.count > 0) {
      return businessData.value!.count;
    }
    if (_allServerBusinesses.isNotEmpty) {
      return _allServerBusinesses.length;
    }
    if (masterAdvertisements.isNotEmpty) {
      return masterAdvertisements.length;
    }
    return businessData.value?.results?.advertisements.length ?? 0;
  }

  int get uniqueVillagesCount {
    final Map<String, bool> villageMap = {};
    if (registerVillageData.value?.data != null) {
      for (final r in registerVillageData.value!.data!) {
        final v = (r.areaName ?? '').trim();
        final d = (r.districtName ?? '').trim();
        if (v.isNotEmpty) {
          villageMap['$d-$v'.toLowerCase()] = true;
        }
      }
    }
    final membersSource = masterMembers.isNotEmpty
        ? masterMembers
        : (allMembers.isNotEmpty ? allMembers : _allServerMembers);
    for (final m in membersSource) {
      final v = (m is UserData ? m.village : (m.village?.toString() ?? ''))
          .trim();
      final d = (m is UserData ? m.district : (m.district?.toString() ?? ''))
          .trim();
      if (v.isNotEmpty) {
        villageMap['$d-$v'.toLowerCase()] = true;
      }
    }
    if (villageMap.isNotEmpty) return villageMap.length;
    if (registerVillageData.value?.totalUniqueLocations != null &&
        registerVillageData.value!.totalUniqueLocations! > 0) {
      return registerVillageData.value!.totalUniqueLocations!;
    }
    if (villages.isNotEmpty) return villages.length;
    return 0;
  }

  int get totalDistrictsCount {
    final Set<String> districts = {};
    if (registerVillageData.value?.data != null) {
      for (final r in registerVillageData.value!.data!) {
        final d = (r.districtName ?? '').trim();
        if (d.isNotEmpty) districts.add(d.toLowerCase());
      }
    }
    final membersSource = masterMembers.isNotEmpty
        ? masterMembers
        : (allMembers.isNotEmpty ? allMembers : _allServerMembers);
    for (final m in membersSource) {
      final d = (m is UserData ? m.district : (m.district?.toString() ?? ''))
          .trim();
      if (d.isNotEmpty) districts.add(d.toLowerCase());
    }
    return districts.length;
  }

  int get activeMemberFilterCount {
    int count = 0;
    if (selectedMemberDistrictFilter.value != null &&
        selectedMemberDistrictFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedMemberSubDistrictFilter.value != null &&
        selectedMemberSubDistrictFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedMemberVillageFilter.value != null &&
        selectedMemberVillageFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedMemberBloodGroupFilter.value != null &&
        selectedMemberBloodGroupFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedMemberSurnameFilter.value != null &&
        selectedMemberSurnameFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedMemberBusinessCategoryFilter.value != null &&
        selectedMemberBusinessCategoryFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedMemberBusinessSubCategoryFilter.value != null &&
        selectedMemberBusinessSubCategoryFilter.value!.isNotEmpty) {
      count++;
    }
    return count;
  }

  String? get activeMemberBusinessFilterId {
    final sub = _normalizeParam(selectedMemberBusinessSubCategoryFilter.value);
    if (sub != null) return sub;
    return _normalizeParam(selectedMemberBusinessCategoryFilter.value);
  }

  List<String> get availableBloodGroups => [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  List<String> get availableSurnames {
    final set = <String>{};
    for (final m in allMembers) {
      final sn = (m is UserData ? m.surName : (m.surName?.toString() ?? ''))
          .trim();
      if (sn.isNotEmpty) set.add(sn);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> get availableVillages {
    final set = <String>{};
    for (final m in allMembers) {
      final v = (m is UserData ? m.village : (m.village?.toString() ?? ''))
          .trim();
      if (v.isNotEmpty) set.add(v);
    }
    final list = set.toList()..sort();
    return list;
  }

  void toggleSortOrder() {
    isAscendingSort.value = !isAscendingSort.value;
    filterMembersLocal();
  }

  void setBloodGroupFilter(String? bg) {
    if (selectedMemberBloodGroupFilter.value == bg) {
      selectedMemberBloodGroupFilter.value = null;
    } else {
      selectedMemberBloodGroupFilter.value = bg;
    }
    filterMembersLocal();
  }

  void setSurnameFilter(String? sn) {
    if (selectedMemberSurnameFilter.value == sn) {
      selectedMemberSurnameFilter.value = null;
    } else {
      selectedMemberSurnameFilter.value = sn;
    }
    filterMembersLocal();
  }

  void setVillageFilter(String? village) {
    if (selectedMemberVillageFilter.value == village) {
      selectedMemberVillageFilter.value = null;
    } else {
      selectedMemberVillageFilter.value = village;
    }
    filterMembersLocal();
  }

  void clearVillageFilter() {
    selectedMemberVillageFilter.value = null;
    filterMembersLocal();
  }

  void clearBloodGroupFilter() {
    selectedMemberBloodGroupFilter.value = null;
    filterMembersLocal();
  }

  void clearSurnameFilter() {
    selectedMemberSurnameFilter.value = null;
    filterMembersLocal();
  }

  void resetAllMemberFilters() {
    selectedMemberDistrictFilter.value = null;
    selectedMemberSubDistrictFilter.value = null;
    selectedMemberVillageFilter.value = null;
    selectedMemberBloodGroupFilter.value = null;
    selectedMemberSurnameFilter.value = null;
    selectedMemberBusinessCategoryFilter.value = null;
    selectedMemberBusinessSubCategoryFilter.value = null;
    if (searchController.text.isNotEmpty) {
      searchController.clear();
    }
    filterMembersLocal();
  }

  // Regular expressions are compiled once, not on every comparison.
  static final RegExp _nonDigitRegex = RegExp(r'\D');
  static final RegExp _whitespaceRegex = RegExp(r'\s+');
  static final RegExp _nonAlphanumericRegex = RegExp(r'[^a-zA-Z0-9]');
  static final RegExp _wordSeparatorRegex = RegExp(r'[\s\-_\/,\.]+');

  static UserData _asUserData(dynamic item) => item is UserData
      ? item
      : UserData.fromJson(item is Map<String, dynamic> ? item : {});

  static int _memberMatchRank(UserData u, String query) {
    final v = u.village.toLowerCase().trim();
    final n = u.name.toLowerCase().trim();
    final sn = u.surName.toLowerCase().trim();
    final fn = u.fatherName.toLowerCase().trim();
    final sd = u.subDivision.toLowerCase().trim();
    final fullName = '$n $fn $sn'.trim();

    // 1. Exact Name / Surname / Full Name / Village Match
    if (n == query || sn == query || fullName == query || v == query) {
      return 1;
    }

    // 2. StartsWith Name / Surname / Full Name / Village Match
    if (n.startsWith(query) ||
        sn.startsWith(query) ||
        fullName.startsWith(query) ||
        v.startsWith(query)) {
      return 2;
    }

    // 3. Word in Name starts with query
    final nWords = fullName.split(_whitespaceRegex);
    if (nWords.any((w) => w.startsWith(query))) {
      return 3;
    }

    // 4. Name / Surname / Full Name contains query
    if (n.contains(query) || sn.contains(query) || fullName.contains(query)) {
      return 4;
    }

    // 5. Village contains query
    if (v.contains(query)) {
      return 5;
    }

    // 6. SubDistrict starts with query
    if (sd.startsWith(query)) {
      return 6;
    }

    // 7. SubDistrict contains query
    if (sd.contains(query)) {
      return 7;
    }

    return 8;
  }

  void filterMembersLocal([String? customQuery]) {
    final bool hasServerScopedFilter =
        activeMemberBusinessFilterId != null ||
        (selectedMemberVillageFilter.value?.trim().isNotEmpty ?? false);
    final List<dynamic> sourceList =
        (!hasServerScopedFilter && masterMembers.isNotEmpty)
            ? masterMembers
            : (allMembers.isNotEmpty
                  ? allMembers
                  : (memberdata.value.results?.usersData ?? []));

    final query = (customQuery ?? searchController.text).trim().toLowerCase();
    final district = selectedMemberDistrictFilter.value?.trim().toLowerCase();
    final subDistrict = selectedMemberSubDistrictFilter.value
        ?.trim()
        .toLowerCase();
    final village = selectedMemberVillageFilter.value?.trim().toLowerCase();
    final bloodGroup = selectedMemberBloodGroupFilter.value
        ?.trim()
        .toLowerCase();
    final surname = selectedMemberSurnameFilter.value?.trim().toLowerCase();
    final cleanQuery = query.replaceAll(_nonDigitRegex, '');

    if (sourceList.isEmpty) {
      filteredMembers.value = [];
      return;
    }

    final matches = <UserData>[];
    for (final m in sourceList) {
      final UserData user = _asUserData(m);

      // 1. Search Query filter (matches name, surname, father name, village, subDivision, phone)
      if (query.isNotEmpty) {
        final nameMatch = user.name.toLowerCase().contains(query);
        final surnameMatch = user.surName.toLowerCase().contains(query);
        final fatherMatch = user.fatherName.toLowerCase().contains(query);
        final villageMatch = user.village.toLowerCase().contains(query);
        final subDistrictMatch = user.subDivision.toLowerCase().contains(query);
        final phoneMatch =
            cleanQuery.isNotEmpty &&
            user.phoneNumber.replaceAll(_nonDigitRegex, '').contains(cleanQuery);

        if (!nameMatch &&
            !surnameMatch &&
            !fatherMatch &&
            !villageMatch &&
            !subDistrictMatch &&
            !phoneMatch) {
          continue;
        }
      }

      // 2. Village filter (from Filter bottom sheet / village navigation)
      if (village != null &&
          village.isNotEmpty &&
          user.village.trim().toLowerCase() != village) {
        continue;
      }

      // 3. SubDistrict filter (from Filter bottom sheet)
      if (subDistrict != null &&
          subDistrict.isNotEmpty &&
          user.subDivision.trim().toLowerCase() != subDistrict) {
        continue;
      }

      // 4. District filter (from Filter bottom sheet)
      if (district != null &&
          district.isNotEmpty &&
          user.district.trim().toLowerCase() != district) {
        continue;
      }

      // 5. Blood Group filter
      if (bloodGroup != null && bloodGroup.isNotEmpty) {
        final cleanBg = user.bloodGroup.trim().toLowerCase().replaceAll(
          ' ',
          '',
        );
        if (cleanBg != bloodGroup.replaceAll(' ', '')) {
          continue;
        }
      }

      // 6. Surname filter
      if (surname != null &&
          surname.isNotEmpty &&
          user.surName.trim().toLowerCase() != surname) {
        continue;
      }

      matches.add(user);
    }

    // Sort results:
    // When searching (query.isNotEmpty), rank by match relevance:
    // 1. Exact village match
    // 2. Village starts with query
    // 3. Exact name / surname match
    // 4. Name / surname starts with query
    // 5. Village contains query
    // 6. SubDistrict starts with query
    // 7. SubDistrict / Name contains query
    // When not searching (query.isEmpty), sort alphabetically by Village, then by Name.
    // Sort keys are computed once per member, not once per comparison.
    final ascending = isAscendingSort.value;
    final keyed = [
      for (final u in matches)
        (
          user: u,
          rank: query.isNotEmpty ? _memberMatchRank(u, query) : 0,
          village: u.village.toLowerCase(),
          name: u.name.toLowerCase(),
        ),
    ];
    keyed.sort((a, b) {
      if (a.rank != b.rank) return a.rank.compareTo(b.rank);
      final villageCompare = a.village.compareTo(b.village);
      if (villageCompare != 0) {
        return ascending ? villageCompare : -villageCompare;
      }
      return ascending ? a.name.compareTo(b.name) : b.name.compareTo(a.name);
    });

    filteredMembers.value = [for (final k in keyed) k.user];
  }

  // Cache for [groupedMembersByVillage]; rebuilt only when the list changes.
  List<dynamic>? _groupedSource;
  int _groupedSourceLength = -1;
  Map<String, List<UserData>> _groupedCache = const {};

  Map<String, List<UserData>> get groupedMembersByVillage {
    // Reading `.value` keeps Obx subscribed to the list.
    // ignore: invalid_use_of_protected_member
    final source = filteredMembers.value;
    if (identical(source, _groupedSource) &&
        source.length == _groupedSourceLength) {
      return _groupedCache;
    }

    final Map<String, List<UserData>> grouped = {};
    for (final item in source) {
      final UserData user = _asUserData(item);
      final v = user.village.trim();
      final sd = user.subDivision.trim();
      String key;
      if (v.isNotEmpty && sd.isNotEmpty) {
        key = '${v.toUpperCase()} (${sd.toUpperCase()})';
      } else if (v.isNotEmpty) {
        key = v.toUpperCase();
      } else {
        key = 'OTHER';
      }
      grouped.putIfAbsent(key, () => []).add(user);
    }
    _groupedSource = source;
    _groupedSourceLength = source.length;
    _groupedCache = grouped;
    return grouped;
  }

  void applyMemberFilters({
    String? district,
    String? subDistrict,
    String? village,
  }) {
    selectedMemberDistrictFilter.value = district;
    selectedMemberSubDistrictFilter.value = subDistrict;
    selectedMemberVillageFilter.value = village;
    filterMembersLocal();
    Get.log(
      "✅ Applied member filters: District=$district, SubDistrict=$subDistrict, Village=$village, Results=${filteredMembers.length}",
    );
  }

  void applyMemberBusinessFilter({
    String? categoryId,
    String? subCategoryId,
  }) {
    final normalizedCat = _normalizeParam(categoryId);
    final normalizedSub = _normalizeParam(subCategoryId);
    selectedMemberBusinessCategoryFilter.value = normalizedCat;
    selectedMemberBusinessSubCategoryFilter.value = normalizedSub;

    final businessId = normalizedSub ?? normalizedCat;
    final query = _normalizeParam(searchController.text);

    memberApi(
      villageId: selectedMemberVillageFilter.value,
      businessId: businessId,
      categoryId: normalizedCat,
      subCategoryId: normalizedSub,
      searchQuery: query,
      isRefresh: true,
    );

    Get.log(
      "✅ Applied member business filter: Category=$normalizedCat, SubCategory=$normalizedSub",
    );
  }

  void resetMemberFilters() {
    final bool hadServerBusinessFilter =
        activeMemberBusinessFilterId != null || _activeMemberBusiness != null;
    resetAllMemberFilters();
    if (hadServerBusinessFilter) {
      memberApi(
        villageId: selectedMemberVillageFilter.value,
        isRefresh: true,
      );
    }
    Get.log("✅ Member filters reset, showing all members");
  }

  /// Immediately removes a member from local state after the member is blocked,
  /// causing the UI on All Members Screen to reactively update without needing a reload.
  void removeMemberById(dynamic memberId) {
    if (memberId == null) return;
    final id = memberId.toString().trim();
    if (id.isEmpty) return;

    // 1. Remove from allMembers & masterMembers
    allMembers.removeWhere((m) => m.id == id);
    masterMembers.removeWhere((m) => m.id == id);

    // 2. Remove from filteredMembers
    filteredMembers.removeWhere((m) => m.id == id);

    // 3. Remove from memberdata
    if (memberdata.value.results != null) {
      final currentList = memberdata.value.results!.usersData;
      final updatedList = currentList.where((m) => m.id != id).toList();
      memberdata.value = memberdata.value.copyWith(
        count: (memberdata.value.count > 0) ? memberdata.value.count - 1 : 0,
        results: memberdata.value.results!.copyWith(usersData: updatedList),
      );
    }
    Get.log("✅ Member $memberId removed from local state");
  }

  /// Calls block member API via ProfileRepository
  Future<Map<String, dynamic>> blockMember(dynamic memberId) async {
    return await ProfileRepository(
      apiClient: ApiClient(),
    ).blockMemberApi(memberId: memberId);
  }

  // Profile request state: callers share one request instead of sending
  // duplicates (splash, Home, Settings and My Business all ask for it).
  static const Duration _profileFreshFor = Duration(seconds: 30);
  Future<void>? _profileCompleteInFlight;
  DateTime? _profileCompleteFetchedAt;
  Future<void>? _userProfileInFlight;
  DateTime? _userProfileFetchedAt;

  /// `force: true` fetches even if the data was loaded moments ago. Use it
  /// after the user changed something, and on pull-to-refresh.
  Future<void> profileCompleteApi({bool force = false}) async {
    if (!SessionManager.hasSession) return;
    final inFlight = _profileCompleteInFlight;
    if (inFlight != null) {
      await inFlight;
      if (!force) return;
    }
    if (!force && _isFresh(_profileCompleteFetchedAt, _profileFreshFor)) {
      return;
    }
    final future = _fetchProfileComplete();
    _profileCompleteInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_profileCompleteInFlight, future)) {
        _profileCompleteInFlight = null;
      }
    }
  }

  Future<void> _fetchProfileComplete() async {
    try {
      isLoadingProfileComplete.value = true;
      ProfileCompleteModel profileComplete = await ProfileRepository(
        apiClient: ApiClient(),
      ).profileCompleteApi();
      if (profileComplete.status == true) {
        profileCompleteData.value = profileComplete;
        needsRefresh.value = false; // Reset refresh flag after successful fetch
        _profileCompleteFetchedAt = DateTime.now();
      }
    } catch (error) {
      Get.log("Error fetching profile completion data: $error");
      _handleApiError(
        error,
        AppStrings.T.lbl_failed_to_load_profile_completion,
      );
    } finally {
      isLoadingProfileComplete.value = false;
    }
  }

  /// `force: true` fetches even if the profile was loaded moments ago (and
  /// waits for a request that is already running, then fetches again). Use it
  /// after the user created, edited or deleted something.
  Future<void> userProfileApi({
    bool showSnackbarOnError = false,
    bool force = false,
  }) async {
    if (!SessionManager.hasSession) return;
    final inFlight = _userProfileInFlight;
    if (inFlight != null) {
      await inFlight;
      if (!force) return;
    }
    if (!force && _isFresh(_userProfileFetchedAt, _profileFreshFor)) return;
    final future = _fetchUserProfile(showSnackbarOnError);
    _userProfileInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_userProfileInFlight, future)) {
        _userProfileInFlight = null;
      }
    }
  }

  Future<void> _fetchUserProfile(bool showSnackbarOnError) async {
    try {
      isLoadingUserProfile.value = true;
      UserDataResponse userProfileModel = await ProfileRepository(
        apiClient: ApiClient(),
      ).userProfileApi();

      if (userProfileModel.status == true) {
        profileData.value = userProfileModel;
        if (userProfileModel.memberData != null) {
          if (userProfileModel.memberData!.id.isNotEmpty) {
            getIt<SharedPreferences>().userId = userProfileModel.memberData!.id;
          }
          initializeMyBusinesses(userProfileModel.memberData!.businessDetails);
        }
        _userProfileFetchedAt = DateTime.now();
      }
    } catch (e) {
      Get.log("Error fetching profile data: $e");
      if (showSnackbarOnError) {
        _handleApiError(e, AppStrings.T.lbl_failed_to_load_user_profile);
      }
    } finally {
      isLoadingUserProfile.value = false;
    }
  }

  /// Debounced member search - filters immediately locally and queries API after 250ms
  void debouncedMemberSearch(String searchQuery) {
    // Immediate local filter for instantaneous UI feedback
    filterMembersLocal(searchQuery);

    // Cancel previous timer if it exists
    _memberSearchDebounce?.cancel();

    // Create new timer - re-fetches if search cleared
    _memberSearchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (searchQuery.isEmpty) {
        memberApi(
          villageId: selectedMemberVillageFilter.value,
          businessId: activeMemberBusinessFilterId,
          categoryId: selectedMemberBusinessCategoryFilter.value,
          subCategoryId: selectedMemberBusinessSubCategoryFilter.value,
          searchQuery: null,
        );
      } else {
        filterMembersLocal(searchQuery);
      }
    });
  }

  /// Calculates relevance rank for business search:
  /// Lower rank number = higher relevance at top
  /// 1. Exact match on Business Name or Owner Name (regardless of case/spaces)
  /// 2. StartsWith on Business Name or Owner Name
  /// 3. Word in Business Name or Owner Name starts with query
  /// 4. Contains in Business Name or Owner Name
  /// 5. Multi-token query where all tokens match owner or business name
  /// 6. Category or SubCategory starts with query
  /// 7. Village starts with query
  /// 8. Phone number match
  /// 9. Category, SubCategory, Village, Address contains query
  int getBusinessMatchRank(Advertisement ad, String rawQuery) {
    final query = rawQuery.toLowerCase().replaceAll(_whitespaceRegex, ' ').trim();
    if (query.isEmpty) return 100;

    final queryAlpha = query.replaceAll(_nonAlphanumericRegex, '');

    final bizName = ad.businessName
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();
    final ownerName = ad.name
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();
    final category = ad.category
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();
    final subCategory = ad.subCategory
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();
    final village = ad.village
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();
    final address = ad.address
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();

    final bizAlpha = bizName.replaceAll(_nonAlphanumericRegex, '');
    final ownerAlpha = ownerName.replaceAll(_nonAlphanumericRegex, '');
    final villageAlpha = village.replaceAll(_nonAlphanumericRegex, '');

    final phone = ad.phone.replaceAll(_nonDigitRegex, '');
    final whatsapp = ad.whatsapp.replaceAll(_nonDigitRegex, '');
    final userMobile = ad.userMobile.replaceAll(_nonDigitRegex, '');
    final cleanPhoneQuery = query.replaceAll(_nonDigitRegex, '');

    // 1. Exact match on Business Name, Owner Name, or Village Name
    if (bizName == query ||
        ownerName == query ||
        village == query ||
        (queryAlpha.isNotEmpty &&
            (bizAlpha == queryAlpha ||
                ownerAlpha == queryAlpha ||
                villageAlpha == queryAlpha))) {
      return 1;
    }

    // 2. StartsWith on Business Name, Owner Name, or Village Name
    if (bizName.startsWith(query) ||
        ownerName.startsWith(query) ||
        village.startsWith(query) ||
        (queryAlpha.isNotEmpty &&
            (bizAlpha.startsWith(queryAlpha) ||
                ownerAlpha.startsWith(queryAlpha) ||
                villageAlpha.startsWith(queryAlpha)))) {
      return 2;
    }

    // 3. Word in Business Name, Owner Name, or Village Name starts with query
    final bizWords = bizName
        .split(_wordSeparatorRegex)
        .where((w) => w.isNotEmpty);
    final ownerWords = ownerName
        .split(_wordSeparatorRegex)
        .where((w) => w.isNotEmpty);
    final villageWords = village
        .split(_wordSeparatorRegex)
        .where((w) => w.isNotEmpty);

    if (bizWords.any(
          (w) =>
              w.startsWith(query) ||
              (queryAlpha.isNotEmpty &&
                  w
                      .replaceAll(_nonAlphanumericRegex, '')
                      .startsWith(queryAlpha)),
        ) ||
        ownerWords.any(
          (w) =>
              w.startsWith(query) ||
              (queryAlpha.isNotEmpty &&
                  w
                      .replaceAll(_nonAlphanumericRegex, '')
                      .startsWith(queryAlpha)),
        ) ||
        villageWords.any(
          (w) =>
              w.startsWith(query) ||
              (queryAlpha.isNotEmpty &&
                  w
                      .replaceAll(_nonAlphanumericRegex, '')
                      .startsWith(queryAlpha)),
        )) {
      return 3;
    }

    // 4. Contains query inside Business Name, Owner Name, or Village Name
    if (bizName.contains(query) ||
        ownerName.contains(query) ||
        village.contains(query) ||
        (queryAlpha.isNotEmpty &&
            (bizAlpha.contains(queryAlpha) ||
                ownerAlpha.contains(queryAlpha) ||
                villageAlpha.contains(queryAlpha)))) {
      return 4;
    }

    // 5. Multi-word query (e.g. "Teqhel Janak", "Sudip Suragpur")
    final queryTokens = query
        .split(_whitespaceRegex)
        .where((t) => t.isNotEmpty)
        .toList();
    if (queryTokens.length > 1) {
      final combinedName = '$bizName $ownerName $village';
      if (queryTokens.every((token) => combinedName.contains(token))) {
        return 5;
      }
    }

    // 6. Category or SubCategory starts with query
    if (category.startsWith(query) || subCategory.startsWith(query)) {
      return 6;
    }

    // 7. Phone number match
    if (cleanPhoneQuery.isNotEmpty && cleanPhoneQuery.length >= 4) {
      if (phone.contains(cleanPhoneQuery) ||
          whatsapp.contains(cleanPhoneQuery) ||
          userMobile.contains(cleanPhoneQuery)) {
        return 7;
      }
    }

    // 8. Category, SubCategory, Address contains query
    if (category.contains(query) ||
        subCategory.contains(query) ||
        address.contains(query)) {
      return 8;
    }

    return 10;
  }

  /// Debounced business search - filters immediately locally with relevance ranking and queries API after 350ms
  void debouncedBusinessSearch(String searchQuery) {
    final query = searchQuery
        .toLowerCase()
        .replaceAll(_whitespaceRegex, ' ')
        .trim();

    // Source ads from masterAdvertisements or businessData
    final sourceAds = masterAdvertisements.isNotEmpty
        ? masterAdvertisements.toList()
        : (businessData.value?.results?.advertisements ?? []);

    if (sourceAds.isNotEmpty) {
      if (query.isEmpty) {
        filteredBusinessData.value = null;
      } else {
        final queryTokens = query
            .split(_whitespaceRegex)
            .where((t) => t.isNotEmpty)
            .toList();
        final queryAlpha = query.replaceAll(_nonAlphanumericRegex, '');
        final cleanPhoneQuery = query.replaceAll(_nonDigitRegex, '');

        final filtered = sourceAds.where((ad) {
          final bizName = ad.businessName.toLowerCase();
          final ownerName = ad.name.toLowerCase();
          final village = ad.village.toLowerCase();
          final category = ad.category.toLowerCase();
          final subCategory = ad.subCategory.toLowerCase();
          final address = ad.address.toLowerCase();
          final phone = ad.phone.replaceAll(_nonDigitRegex, '');
          final whatsapp = ad.whatsapp.replaceAll(_nonDigitRegex, '');
          final userMobile = ad.userMobile.replaceAll(_nonDigitRegex, '');

          // Direct contains check (Business Name, Owner Name, Village, Category, Address)
          if (bizName.contains(query) ||
              ownerName.contains(query) ||
              village.contains(query) ||
              category.contains(query) ||
              subCategory.contains(query) ||
              address.contains(query)) {
            return true;
          }

          // Alphanumeric stripped check (handles dashes, symbols, extra spaces)
          if (queryAlpha.isNotEmpty) {
            final bizAlpha = bizName.replaceAll(_nonAlphanumericRegex, '');
            final ownerAlpha = ownerName.replaceAll(
              _nonAlphanumericRegex,
              '',
            );
            final villageAlpha = village.replaceAll(
              _nonAlphanumericRegex,
              '',
            );
            if (bizAlpha.contains(queryAlpha) ||
                ownerAlpha.contains(queryAlpha) ||
                villageAlpha.contains(queryAlpha)) {
              return true;
            }
          }

          // Phone check
          if (cleanPhoneQuery.isNotEmpty && cleanPhoneQuery.length >= 3) {
            if (phone.contains(cleanPhoneQuery) ||
                whatsapp.contains(cleanPhoneQuery) ||
                userMobile.contains(cleanPhoneQuery)) {
              return true;
            }
          }

          // Multi-word token check (e.g. "Sudip Suragpur" or "Teqhel Janak")
          if (queryTokens.length > 1) {
            final combined =
                '$bizName $ownerName $village $category $subCategory $address';
            if (queryTokens.every((token) => combined.contains(token))) {
              return true;
            }
          }

          return false;
        }).toList();

        // Sort results by relevance ranking so Business Name, Owner Name & Village Name matches appear on top
        final ranked = _rankAds(filtered, query);

        filteredBusinessData.value = BusinessAdvertisementResponse(
          count: ranked.length,
          next: null,
          previous: null,
          results: BusinessAdvertisementResult(
            status: true,
            message: 'Filtered results',
            advertisements: ranked,
          ),
        );
      }
    }

    // Cancel previous timer if it exists
    _businessSearchDebounce?.cancel();

    // Create new timer - queries API after 350ms of no typing
    _businessSearchDebounce = Timer(const Duration(milliseconds: 350), () {
      businessViewApi(
        businessId: selectedVillage.value ?? selectedBusinessType.value,
        villageId: selectedRegisterVillage.value,
        searchQuery: query.isEmpty ? null : query,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // List loading (members and businesses)
  //
  // Rules, so a slow or failed request can never freeze a screen:
  // - A new query cancels the request of the previous query ("latest wins").
  //   Before, the loading flag made the app drop every new call while an old
  //   one was pending.
  // - The same query already loading is shared instead of being sent twice.
  // - Responses from a superseded query are ignored (generation check).
  // - Page 2+ always uses the same query parameters as page 1.
  // - A failed page keeps `hasMore`, so scrolling retries after a short pause.
  // ---------------------------------------------------------------------------

  static const int _listPageSize = 10;
  static const Duration _listFreshFor = Duration(seconds: 60);
  static const Duration _loadMoreRetryPause = Duration(seconds: 5);

  static String? _normalizeParam(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static String _queryKey(List<String?> parts) =>
      parts.map((p) => p ?? '').join('\u0001');

  static bool _isCancelled(Object error) =>
      error is DioException && error.type == DioExceptionType.cancel;

  static bool _isFresh(DateTime? fetchedAt, Duration maxAge) =>
      fetchedAt != null && DateTime.now().difference(fetchedAt) < maxAge;

  // Members request state
  CancelToken? _memberCancelToken;
  int _memberGeneration = 0;
  Future<void>? _memberInFlight;
  String? _memberInFlightKey;
  String? _activeMemberVillage;
  String? _activeMemberSearch;
  String? _activeMemberBusiness;
  String? _activeMemberCategory;
  String? _activeMemberSubCategory;
  String? _membersFetchedKey;
  DateTime? _membersFetchedAt;
  bool _membersReconciled = false;
  DateTime? _memberLoadMoreBlockedUntil;

  /// Loads page 1 of the member list. `loadMore: true` loads the next page of
  /// the current query instead. `isRefresh` clears the list first and always
  /// fetches. `force` always fetches without clearing.
  Future<void> memberApi({
    String? villageId,
    String? searchQuery,
    String? businessId,
    String? categoryId,
    String? subCategoryId,
    int page = 1,
    bool loadMore = false,
    bool isRefresh = false,
    bool force = false,
  }) {
    if (!SessionManager.hasSession) return Future.value();
    if (loadMore) return _loadMoreMembersPage();

    final village = _normalizeParam(villageId);
    final search = _normalizeParam(searchQuery);
    final business = _normalizeParam(businessId);
    final category = _normalizeParam(categoryId);
    final subCategory = _normalizeParam(subCategoryId);
    final key = _queryKey([village, search, business, category, subCategory]);

    // Same query already loading: share it instead of sending it twice.
    final inFlight = _memberInFlight;
    if (inFlight != null && _memberInFlightKey == key) {
      if (isRefresh) {
        allMembers.clear();
        filteredMembers.clear();
        _allServerMembers.clear();
      }
      return inFlight;
    }

    // Same query loaded moments ago (tab switch, rebuild): nothing new to fetch.
    if (!isRefresh &&
        !force &&
        _membersFetchedKey == key &&
        _isFresh(_membersFetchedAt, _listFreshFor)) {
      return Future.value();
    }

    final future = _fetchMembersFirstPage(
      village,
      search,
      business,
      category,
      subCategory,
      key,
      isRefresh,
    );
    _memberInFlight = future;
    _memberInFlightKey = key;
    return future;
  }

  Future<void> _fetchMembersFirstPage(
    String? village,
    String? search,
    String? business,
    String? category,
    String? subCategory,
    String key,
    bool isRefresh,
  ) async {
    _memberCancelToken?.cancel('superseded by a newer member query');
    final token = _memberCancelToken = CancelToken();
    final generation = ++_memberGeneration;

    _activeMemberVillage = village;
    _activeMemberSearch = search;
    _activeMemberBusiness = business;
    _activeMemberCategory = category;
    _activeMemberSubCategory = subCategory;
    _membersReconciled = false;
    _memberLoadMoreBlockedUntil = null;

    if (isRefresh) {
      allMembers.clear();
      filteredMembers.clear();
      _allServerMembers.clear();
    }
    isLoadingMembers.value = true;
    isLoadingMoreMembers.value = false;
    currentMemberPage.value = 1;
    hasMoreMembers.value = true;

    try {
      final repository = ProfileRepository(apiClient: ApiClient());
      final memberProfileModel = await repository.profileApi(
        village,
        name: search,
        businessId: business,
        categoryId: category,
        subCategoryId: subCategory,
        page: 1,
        pageSize: _listPageSize,
        cancelToken: token,
      );
      if (generation != _memberGeneration) return;

      if (memberProfileModel.results != null &&
          memberProfileModel.results!.status == true) {
        final newUsers = _dedupeUsers(memberProfileModel.results!.usersData);

        if (newUsers.isEmpty) {
          hasMoreMembers.value = false;
        } else if (memberProfileModel.next != null &&
            memberProfileModel.next!.isNotEmpty) {
          hasMoreMembers.value = true;
        } else if (memberProfileModel.count > 0) {
          hasMoreMembers.value = newUsers.length < memberProfileModel.count;
        } else {
          hasMoreMembers.value = newUsers.length >= _listPageSize;
        }

        memberdata.value = memberProfileModel.copyWith(
          results: memberProfileModel.results!.copyWith(usersData: newUsers),
        );
        allMembers.value = newUsers;
        _allServerMembers.value = newUsers;
        if (search == null && business == null && village == null) {
          masterMembers.value = newUsers;
        }

        filterMembersLocal(); // Apply active filters and search
        Get.log(
          "✅ Members fetched (Page: 1, Shown: ${allMembers.length}, Total: ${memberProfileModel.count}, Has more: ${hasMoreMembers.value})",
        );
      } else {
        Get.log("⚠️ No data found or status false");
        memberdata.value = memberProfileModel;
        allMembers.value = [];
        filteredMembers.value = [];
        _allServerMembers.clear();
        hasMoreMembers.value = false;
      }
      _membersFetchedKey = key;
      _membersFetchedAt = DateTime.now();
    } catch (e) {
      if (generation != _memberGeneration || _isCancelled(e)) return;
      Get.log("Error fetching member data: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_load_member_data);
      // Nothing loaded for this query: pull-to-refresh retries it.
      hasMoreMembers.value = false;
    } finally {
      if (generation == _memberGeneration) {
        isLoadingMembers.value = false;
        _memberInFlight = null;
        _memberInFlightKey = null;
      }
    }
  }

  List<UserData> _dedupeUsers(List<UserData> rawUsers) {
    final Set<String> seenPageIds = {};
    return rawUsers.where((u) => u.id.isEmpty || seenPageIds.add(u.id)).toList();
  }

  Future<void> _loadMoreMembersPage() async {
    if (!hasMoreMembers.value ||
        isLoadingMoreMembers.value ||
        isLoadingMembers.value) {
      return;
    }
    final blockedUntil = _memberLoadMoreBlockedUntil;
    if (blockedUntil != null && DateTime.now().isBefore(blockedUntil)) return;

    final generation = _memberGeneration;
    final token = _memberCancelToken ??= CancelToken();
    final village = _activeMemberVillage;
    final search = _activeMemberSearch;
    final business = _activeMemberBusiness;
    final category = _activeMemberCategory;
    final subCategory = _activeMemberSubCategory;
    final nextPage = currentMemberPage.value + 1;

    isLoadingMoreMembers.value = true;
    try {
      final repository = ProfileRepository(apiClient: ApiClient());
      final memberProfileModel = await repository.profileApi(
        village,
        name: search,
        businessId: business,
        categoryId: category,
        subCategoryId: subCategory,
        page: nextPage,
        pageSize: _listPageSize,
        cancelToken: token,
      );
      if (generation != _memberGeneration) return;

      if (memberProfileModel.results == null ||
          memberProfileModel.results!.status != true) {
        Get.log("⚠️ No more member data or status false");
        hasMoreMembers.value = false;
        return;
      }

      final newUsers = _dedupeUsers(memberProfileModel.results!.usersData);
      final existingMembers =
          memberdata.value.results?.usersData ?? const <UserData>[];
      final existingIds = existingMembers
          .where((m) => m.id.isNotEmpty)
          .map((m) => m.id)
          .toSet();
      final uniqueNewUsers = newUsers
          .where((u) => u.id.isEmpty || !existingIds.contains(u.id))
          .toList();
      var updatedUsers = [...existingMembers, ...uniqueNewUsers];

      // Server Query Reconciliation:
      // Because backend /api/members/ query may not have deterministic ORDER BY,
      // LIMIT 10 OFFSET 10 can return rows with duplicate IDs across pages,
      // which drops the unique loaded count below memberProfileModel.count when next is null.
      // In that case, fetch the complete pool (using pageSize: memberProfileModel.count) to recover skipped items.
      // Runs at most once per query, so it cannot repeat on every scroll.
      if (!_membersReconciled &&
          (memberProfileModel.next == null ||
              memberProfileModel.next!.isEmpty ||
              newUsers.isEmpty) &&
          memberProfileModel.count > 0 &&
          updatedUsers.length < memberProfileModel.count) {
        _membersReconciled = true;
        try {
          final recoveryResponse = await repository.profileApi(
            village,
            name: search,
            businessId: business,
            categoryId: category,
            subCategoryId: subCategory,
            page: 1,
            pageSize: memberProfileModel.count,
            cancelToken: token,
          );
          if (generation != _memberGeneration) return;
          if (recoveryResponse.results != null &&
              recoveryResponse.results!.status == true) {
            final currentIds = updatedUsers
                .where((u) => u.id.isNotEmpty)
                .map((u) => u.id)
                .toSet();
            final missingUsers = recoveryResponse.results!.usersData
                .where((u) => u.id.isEmpty || !currentIds.contains(u.id))
                .toList();
            if (missingUsers.isNotEmpty) {
              updatedUsers = [...updatedUsers, ...missingUsers];
              Get.log(
                "✅ Reconciled ${missingUsers.length} missing members due to backend non-deterministic order. Total now: ${updatedUsers.length}",
              );
            }
          }
        } catch (e) {
          if (generation != _memberGeneration || _isCancelled(e)) return;
          Get.log("⚠️ Error reconciling missing members: $e");
        }
      }

      memberdata.value = memberProfileModel.copyWith(
        results: memberProfileModel.results!.copyWith(usersData: updatedUsers),
      );
      allMembers.value = updatedUsers;
      _allServerMembers.value = updatedUsers;
      if (search == null && business == null && village == null) {
        masterMembers.value = updatedUsers;
      }
      currentMemberPage.value = nextPage;

      if (newUsers.isEmpty && updatedUsers.length >= memberProfileModel.count) {
        hasMoreMembers.value = false;
      } else if (memberProfileModel.next != null &&
          memberProfileModel.next!.isNotEmpty) {
        hasMoreMembers.value = true;
      } else if (memberProfileModel.count > 0 &&
          updatedUsers.length < memberProfileModel.count &&
          newUsers.isNotEmpty) {
        hasMoreMembers.value = true;
      } else {
        hasMoreMembers.value = false;
      }

      filterMembersLocal(); // Apply active filters and search
      Get.log(
        "✅ Members fetched (Page: $nextPage, Shown: ${allMembers.length}, Total: ${memberProfileModel.count}, Has more: ${hasMoreMembers.value})",
      );
    } catch (e) {
      if (generation != _memberGeneration || _isCancelled(e)) return;
      // Keep hasMore: the next scroll retries after a short pause.
      Get.log("Error fetching more members: $e");
      _memberLoadMoreBlockedUntil = DateTime.now().add(_loadMoreRetryPause);
    } finally {
      if (generation == _memberGeneration) {
        isLoadingMoreMembers.value = false;
      }
    }
  }

  /// Loads the next page of the current member query. The arguments are kept
  /// for existing callers; the page always uses page 1's query, so pages of
  /// different queries are never mixed in one list.
  Future<void> loadMoreMembers({String? villageId, String? searchQuery}) {
    return _loadMoreMembersPage();
  }

  // Businesses request state
  CancelToken? _businessCancelToken;
  int _businessGeneration = 0;
  Future<void>? _businessInFlight;
  String? _businessInFlightKey;
  String? _activeBusinessId;
  String? _activeBusinessVillage;
  String? _activeBusinessSearch;
  String? _businessFetchedKey;
  DateTime? _businessFetchedAt;
  bool _businessReconciled = false;
  DateTime? _businessLoadMoreBlockedUntil;

  /// Loads page 1 of the business list. `loadMore: true` loads the next page
  /// of the current query instead. `isRefresh` clears the list first and
  /// always fetches. `force` always fetches without clearing.
  Future<void> businessViewApi({
    String? businessId,
    String? villageId,
    String? searchQuery,
    int page = 1,
    bool loadMore = false,
    bool isRefresh = false,
    bool force = false,
  }) {
    if (!SessionManager.hasSession) return Future.value();
    if (loadMore) return _loadMoreBusinessPage();

    final category = _normalizeParam(businessId);
    final village = _normalizeParam(villageId);
    final search = _normalizeParam(searchQuery);
    final key = _queryKey([category, village, search]);

    final inFlight = _businessInFlight;
    if (inFlight != null && _businessInFlightKey == key) {
      if (isRefresh) {
        businessData.value = null;
        filteredBusinessData.value = null;
        masterAdvertisements.clear();
        _allServerBusinesses.clear();
      }
      return inFlight;
    }

    // Freshness skip only for plain listing. A search result must always come
    // from the server, so the local quick-filter is replaced by it.
    if (!isRefresh &&
        !force &&
        search == null &&
        _businessFetchedKey == key &&
        _isFresh(_businessFetchedAt, _listFreshFor)) {
      return Future.value();
    }

    final future = _fetchBusinessFirstPage(
      category,
      village,
      search,
      key,
      isRefresh,
    );
    _businessInFlight = future;
    _businessInFlightKey = key;
    return future;
  }

  List<Advertisement> _dedupeAds(List<Advertisement> ads) {
    final Set<String> seenPageIds = {};
    return ads.where((ad) => ad.id.isEmpty || seenPageIds.add(ad.id)).toList();
  }

  /// Sorts by search relevance, computing each item's rank once.
  List<Advertisement> _rankAds(List<Advertisement> ads, String query) {
    final ranked = [
      for (final ad in ads)
        (
          ad: ad,
          rank: getBusinessMatchRank(ad, query),
          name: ad.businessName.toLowerCase(),
        ),
    ];
    ranked.sort((a, b) {
      if (a.rank != b.rank) return a.rank.compareTo(b.rank);
      return a.name.compareTo(b.name);
    });
    return [for (final r in ranked) r.ad];
  }

  Future<void> _fetchBusinessFirstPage(
    String? category,
    String? village,
    String? search,
    String key,
    bool isRefresh,
  ) async {
    _businessCancelToken?.cancel('superseded by a newer business query');
    final token = _businessCancelToken = CancelToken();
    final generation = ++_businessGeneration;

    _activeBusinessId = category;
    _activeBusinessVillage = village;
    _activeBusinessSearch = search;
    _businessReconciled = false;
    _businessLoadMoreBlockedUntil = null;

    if (isRefresh) {
      businessData.value = null;
      filteredBusinessData.value = null;
      masterAdvertisements.clear();
      _allServerBusinesses.clear();
    }
    isLoadingBusiness.value = true;
    isLoadingMoreBusinesses.value = false;
    currentBusinessPage.value = 1;
    hasMoreBusinesses.value = true;

    try {
      final response = await BusinessRepository(
        apiClient: ApiClient(),
      ).advertisementApi(
        businessId: category,
        villageId: village,
        name: search,
        page: 1,
        pageSize: _listPageSize,
        cancelToken: token,
      );
      if (generation != _businessGeneration) return;

      if (response.results != null && response.results!.status == true) {
        var ads = _dedupeAds(response.results!.advertisements);

        // If a search query was applied, rank API response so Business Name & Owner Name matches appear on top
        if (search != null) {
          ads = _rankAds(ads, search);
        }

        businessData.value = response.copyWith(
          results: response.results!.copyWith(advertisements: ads),
        );
        filteredBusinessData.value = null;
        if (search == null) {
          masterAdvertisements.value = ads;
        }

        if (ads.isEmpty) {
          hasMoreBusinesses.value = false;
        } else if (response.next != null && response.next!.isNotEmpty) {
          hasMoreBusinesses.value = true;
        } else if (response.count > 0) {
          hasMoreBusinesses.value = ads.length < response.count;
        } else {
          hasMoreBusinesses.value = ads.length >= _listPageSize;
        }

        Get.log(
          "✅ Business advertisements fetched (Page: 1, Total count: ${response.count}, Shown: ${ads.length}, Has more: ${hasMoreBusinesses.value})",
        );
      } else {
        Get.log("⚠️ No data found or status false");
        businessData.value = response;
        filteredBusinessData.value = null;
        _allServerBusinesses.clear();
        hasMoreBusinesses.value = false;
      }
      _businessFetchedKey = key;
      _businessFetchedAt = DateTime.now();
    } catch (e) {
      if (generation != _businessGeneration || _isCancelled(e)) return;
      Get.log("❌ Error fetching business advertisements: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_load_business_data);
      hasMoreBusinesses.value = false;
    } finally {
      if (generation == _businessGeneration) {
        isLoadingBusiness.value = false;
        _businessInFlight = null;
        _businessInFlightKey = null;
      }
    }
  }

  Future<void> _loadMoreBusinessPage() async {
    if (!hasMoreBusinesses.value ||
        isLoadingMoreBusinesses.value ||
        isLoadingBusiness.value) {
      return;
    }
    final blockedUntil = _businessLoadMoreBlockedUntil;
    if (blockedUntil != null && DateTime.now().isBefore(blockedUntil)) return;

    final generation = _businessGeneration;
    final token = _businessCancelToken ??= CancelToken();
    final category = _activeBusinessId;
    final village = _activeBusinessVillage;
    final search = _activeBusinessSearch;
    final nextPage = currentBusinessPage.value + 1;

    isLoadingMoreBusinesses.value = true;
    try {
      final repository = BusinessRepository(apiClient: ApiClient());
      final response = await repository.advertisementApi(
        businessId: category,
        villageId: village,
        name: search,
        page: nextPage,
        pageSize: _listPageSize,
        cancelToken: token,
      );
      if (generation != _businessGeneration) return;

      if (response.results == null || response.results!.status != true) {
        Get.log("⚠️ No more business data or status false");
        hasMoreBusinesses.value = false;
        return;
      }

      var ads = _dedupeAds(response.results!.advertisements);
      if (search != null) {
        ads = _rankAds(ads, search);
      }

      final existingAds =
          businessData.value?.results?.advertisements ?? <Advertisement>[];
      final existingIds = existingAds
          .where((a) => a.id.isNotEmpty)
          .map((a) => a.id)
          .toSet();
      final newAds = ads
          .where((a) => a.id.isEmpty || !existingIds.contains(a.id))
          .toList();
      var updatedList = [...existingAds, ...newAds];

      // Server Query Reconciliation:
      // Because backend /api/business/ query does not have deterministic ORDER BY,
      // LIMIT 10 OFFSET 10 can return rows with duplicate IDs across pages,
      // which drops the unique loaded count below response.count when response.next is null.
      // In that case, fetch the complete pool (using pageSize: response.count) to recover the skipped items.
      // Runs at most once per query, so it cannot repeat on every scroll.
      if (!_businessReconciled &&
          (response.next == null || response.next!.isEmpty || ads.isEmpty) &&
          response.count > 0 &&
          updatedList.length < response.count) {
        _businessReconciled = true;
        try {
          final recoveryResponse = await repository.advertisementApi(
            businessId: category,
            villageId: village,
            name: search,
            page: 1,
            pageSize: response.count,
            cancelToken: token,
          );
          if (generation != _businessGeneration) return;
          if (recoveryResponse.results != null &&
              recoveryResponse.results!.status == true) {
            final currentIds = updatedList
                .where((a) => a.id.isNotEmpty)
                .map((a) => a.id)
                .toSet();
            final missingAds = recoveryResponse.results!.advertisements
                .where((a) => a.id.isEmpty || !currentIds.contains(a.id))
                .toList();
            if (missingAds.isNotEmpty) {
              updatedList = [...updatedList, ...missingAds];
              Get.log(
                "✅ Reconciled ${missingAds.length} missing businesses due to backend non-deterministic order. Total now: ${updatedList.length}",
              );
            }
          }
        } catch (e) {
          if (generation != _businessGeneration || _isCancelled(e)) return;
          Get.log("⚠️ Error reconciling missing businesses: $e");
        }
      }

      businessData.value = response.copyWith(
        results: response.results!.copyWith(advertisements: updatedList),
      );
      if (search == null) {
        masterAdvertisements.value = updatedList;
      }
      currentBusinessPage.value = nextPage;

      if (ads.isEmpty && updatedList.length >= response.count) {
        hasMoreBusinesses.value = false;
      } else if (response.next != null && response.next!.isNotEmpty) {
        hasMoreBusinesses.value = true;
      } else if (response.count > 0 &&
          updatedList.length < response.count &&
          ads.isNotEmpty) {
        hasMoreBusinesses.value = true;
      } else {
        hasMoreBusinesses.value = false;
      }

      Get.log(
        "✅ Business advertisements fetched (Page: $nextPage, Total count: ${response.count}, Shown: ${updatedList.length}, Has more: ${hasMoreBusinesses.value})",
      );
    } catch (e) {
      if (generation != _businessGeneration || _isCancelled(e)) return;
      // Keep hasMore: the next scroll retries after a short pause.
      Get.log("❌ Error fetching more businesses: $e");
      _businessLoadMoreBlockedUntil = DateTime.now().add(_loadMoreRetryPause);
    } finally {
      if (generation == _businessGeneration) {
        isLoadingMoreBusinesses.value = false;
      }
    }
  }

  /// Loads the next page of the current business query. The arguments are
  /// kept for existing callers; the page always uses page 1's query.
  Future<void> loadMoreBusinesses({
    String? businessId,
    String? villageId,
    String? searchQuery,
  }) {
    return _loadMoreBusinessPage();
  }

  /// Cancels requests and timers. Called when the session ends.
  void cancelPendingWork() {
    _memberSearchDebounce?.cancel();
    _businessSearchDebounce?.cancel();
    _memberCancelToken?.cancel('session ended');
    _businessCancelToken?.cancel('session ended');
    _memberGeneration++;
    _businessGeneration++;
    _memberInFlight = null;
    _memberInFlightKey = null;
    _businessInFlight = null;
    _businessInFlightKey = null;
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

    AppSnackbar.showError(title: AppStrings.T.lbl_error, message: message);
  }

  Future<void> copyToClipboard(String text) async {
    if (text.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: text));
      copiedText.value = text;
    }
  }

  // Categories change rarely: load once and reuse for a while.
  static const Duration _categoriesFreshFor = Duration(minutes: 10);
  Future<void>? _mainCategoryInFlight;
  DateTime? _mainCategoryFetchedAt;

  Future<void> mainCategoryApi({bool force = false}) async {
    final inFlight = _mainCategoryInFlight;
    if (inFlight != null) return inFlight;
    if (!force &&
        (mainCategoryData.value?.data?.isNotEmpty ?? false) &&
        _isFresh(_mainCategoryFetchedAt, _categoriesFreshFor)) {
      return;
    }
    final future = _fetchMainCategories();
    _mainCategoryInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_mainCategoryInFlight, future)) {
        _mainCategoryInFlight = null;
      }
    }
  }

  Future<void> _fetchMainCategories() async {
    try {
      isLoadingMainCategory.value = true;
      final response = await BusinessRepository(
        apiClient: ApiClient(),
      ).mainCategoryApi();
      if (response.status == true) {
        mainCategoryData.value = response;
        _mainCategoryFetchedAt = DateTime.now();
      } else {
        Get.log("⚠️ No data found or status false");
      }
    } catch (e) {
      Get.log("❌ Error fetching main category: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_load_main_category);
    } finally {
      isLoadingMainCategory.value = false;
    }
  }

  int _subCategoryRequestId = 0;

  Future<void> subCategoryApi({required String id}) async {
    // Only the latest category tap may update the list. Before, a slow
    // response for an earlier category could overwrite the current one.
    final requestId = ++_subCategoryRequestId;
    try {
      isLoadingSubCategory.value = true;
      final response = await BusinessRepository(
        apiClient: ApiClient(),
      ).subCategoryApi(id: id);
      if (requestId != _subCategoryRequestId) return;
      if (response.status == true) {
        subCategoryData.value = response;
        Get.log("✅ Sub-categories loaded successfully for category ID: $id");
      } else {
        // Status is false but it's not an error, just no data
        Get.log("⚠️ No sub-categories found for category ID: $id");
        subCategoryData.value = SubCategoryResponse(
          status: false,
          message: response.message,
          data: [],
        );
      }
    } catch (e) {
      if (requestId != _subCategoryRequestId) return;
      Get.log("❌ Error fetching sub category for ID $id: $e");
      // Only show error for actual exceptions, not for empty responses
      if (e is DioException) {
        _handleApiError(e, AppStrings.T.lbl_failed_to_load_sub_category);
      } else {
        // For other errors, just log and set empty data
        Get.log("Error details: $e");
        subCategoryData.value = SubCategoryResponse(
          status: false,
          message: 'Error loading data',
          data: [],
        );
      }
    } finally {
      if (requestId == _subCategoryRequestId) {
        isLoadingSubCategory.value = false;
      }
    }
  }

  // Registered villages: an aggregate over all members, so reuse it briefly.
  static const Duration _registerVillageFreshFor = Duration(minutes: 2);
  Future<void>? _registerVillageInFlight;
  DateTime? _registerVillageFetchedAt;

  Future<void> registerVillageApi({bool isRefresh = false}) async {
    if (!SessionManager.hasSession) return;
    final inFlight = _registerVillageInFlight;
    if (inFlight != null) {
      if (!isRefresh) return inFlight;
      await inFlight;
    }
    if (!isRefresh &&
        registerVillageData.value != null &&
        _isFresh(_registerVillageFetchedAt, _registerVillageFreshFor)) {
      return;
    }
    final future = _fetchRegisterVillages(isRefresh);
    _registerVillageInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_registerVillageInFlight, future)) {
        _registerVillageInFlight = null;
      }
    }
  }

  Future<void> _fetchRegisterVillages(bool isRefresh) async {
    try {
      if (isRefresh) {
        registerVillageData.value = null;
      }
      isLoadingRegisterVillage.value = true;
      final response = await VillageRepository(
        apiClient: ApiClient(),
      ).registerVillageApi();
      if (response.status == true) {
        registerVillageData.value = response;
        _registerVillageFetchedAt = DateTime.now();
      } else {
        Get.log("⚠️ No data found or status false");
      }
    } catch (e) {
      Get.log("❌ Error fetching register village: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_load_register_village);
    } finally {
      isLoadingRegisterVillage.value = false;
    }
  }

  // Member details
  var isLoadingMemberDetails = false.obs;
  var memberDetailsData = Rxn<MemberDetailsResponse>();
  int _memberDetailsRequestId = 0;

  Future<void> memberDetailsByIdApi(String memberId) async {
    // Only the latest opened member may update the screen. Before, opening
    // member A then B quickly could show A's details on B's screen.
    final requestId = ++_memberDetailsRequestId;
    try {
      isLoadingMemberDetails.value = true;
      MemberDetailsResponse response = await ProfileRepository(
        apiClient: ApiClient(),
      ).memberDetailsByIdApi(memberId);
      if (requestId != _memberDetailsRequestId) return;

      if (response.status == true) {
        memberDetailsData.value = response;
        Get.log("✅ Member details fetched successfully for ID: $memberId");
      } else {
        Get.log("⚠️ No data found or status false for member ID: $memberId");
      }
    } catch (e) {
      if (requestId != _memberDetailsRequestId) return;
      Get.log("❌ Error fetching member details: $e");
      _handleApiError(e, AppStrings.T.lbl_failed_to_load_member_data);
    } finally {
      if (requestId == _memberDetailsRequestId) {
        isLoadingMemberDetails.value = false;
      }
    }
  }

  // App version: checked at most once per 10 minutes unless forced. Home
  // asked for it on every visit before.
  static const Duration _appVersionCheckEvery = Duration(minutes: 10);
  var isLoadingAppVersion = false.obs;
  DateTime? _appVersionCheckedAt;

  Future<void> checkAppVersion({bool forceCheck = false}) async {
    if (isLoadingAppVersion.value) return;
    if (!forceCheck && _isFresh(_appVersionCheckedAt, _appVersionCheckEvery)) {
      return;
    }
    try {
      isLoadingAppVersion.value = true;
      await AppVersionService.checkAndShowUpdateDialog(forceCheck: forceCheck);
      _appVersionCheckedAt = DateTime.now();
    } catch (e) {
      Get.log("❌ Error checking app version: $e");
    } finally {
      isLoadingAppVersion.value = false;
    }
  }

  // OneSignal ID
  var isLoadingOneSignalId = false.obs;

  Future<void> sendOneSignalIdApi({required String oneSignalId}) async {
    try {
      isLoadingOneSignalId.value = true;
      final response = await AuthRepository(
        apiClient: ApiClient(),
      ).oneSignalIdApi(oneSignalId: oneSignalId);

      if (response.status == true) {
        Get.log("✅ OneSignal ID sent successfully: ${response.message}");
      } else {
        Get.log(
          "⚠️ OneSignal ID API returned false status: ${response.message}",
        );
      }
    } catch (e) {
      Get.log("❌ Error sending OneSignal ID: $e");
      // Silent failure - don't show error to user for background operations
    } finally {
      isLoadingOneSignalId.value = false;
    }
  }

  @override
  void onClose() {
    cancelPendingWork();
    searchController.dispose();
    myBusinessSearchController.dispose();
    super.onClose();
  }
}
