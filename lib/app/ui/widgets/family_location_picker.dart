import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/sub_district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/village_list_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

/// Shared family origin location card with searchable District, Taluka,
/// and Village dropdown pickers.
class FamilyLocationPicker extends StatelessWidget {
  const FamilyLocationPicker({
    super.key,
    required this.controller,
    required this.districtLabel,
    required this.talukaLabel,
    required this.villageLabel,
    this.externalError,
    this.errorText,
    this.onChanged,
  });

  final AuthController controller;
  final String districtLabel;
  final String talukaLabel;
  final String villageLabel;
  final RxString? externalError;
  final String? errorText;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    if (externalError != null) {
      return Obx(() => _buildCardWithError(context, externalError!.value));
    }
    return _buildCardWithError(context, errorText ?? '');
  }

  Widget _buildCardWithError(BuildContext context, String errText) {
    final hasError = errText.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: hasError ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0),
              width: hasError ? 1.5 : 1.2,
            ),
          ),
          child: Column(
            children: [
              _buildDistrictRow(context),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF8FAFC),
              ),
              _buildTalukaRow(context),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF8FAFC),
              ),
              _buildVillageRow(context),
            ],
          ),
        ),
        if (hasError) ...[
          Gap(6.h),
          Padding(
            padding: EdgeInsetsDirectional.only(start: 4.w),
            child: Text(
              errText,
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFFDC2626),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDistrictRow(BuildContext context) {
    return Obx(() {
      final selectedId = controller.selectedDistrict.value;
      final district = controller.districtList.value.firstWhereOrNull(
        (d) => d.id?.toString() == selectedId,
      );
      return _buildLocationRow(
        label: districtLabel,
        value: district?.districtName,
        placeholder: AppStrings.T.lbl_select_district,
        isFirst: true,
        onTap: () {
          externalError?.value = '';
          _openDistrictPicker(context);
          onChanged?.call();
        },
      );
    });
  }

  Widget _buildTalukaRow(BuildContext context) {
    return Obx(() {
      final selectedId = controller.selectedSubDistrict.value;
      final subDistrict = controller.subDistrictList.value.firstWhereOrNull(
        (sd) => sd.id?.toString() == selectedId,
      );
      return _buildLocationRow(
        label: talukaLabel,
        value: subDistrict?.subDistrictName,
        placeholder: AppStrings.T.lbl_select_taluka,
        onTap: () {
          externalError?.value = '';
          _openSubDistrictPicker(context);
          onChanged?.call();
        },
      );
    });
  }

  Widget _buildVillageRow(BuildContext context) {
    return Obx(() {
      final selectedId = controller.selectedVillage.value;
      final village = controller.villageList.value.firstWhereOrNull(
        (v) => v.id?.toString() == selectedId,
      );
      return _buildLocationRow(
        label: villageLabel,
        value: village?.villageName,
        placeholder: AppStrings.T.lbl_select_village,
        isLast: true,
        onTap: () {
          externalError?.value = '';
          _openVillagePicker(context);
          onChanged?.call();
        },
      );
    });
  }

  Widget _buildLocationRow({
    required String label,
    required String? value,
    required String placeholder,
    required VoidCallback onTap,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final hasValue = value != null && value.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.vertical(
          top: isFirst ? Radius.circular(15.r) : Radius.zero,
          bottom: isLast ? Radius.circular(15.r) : Radius.zero,
        ),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
              Gap(12.w),
              Expanded(
                child: Text(
                  hasValue ? value : placeholder,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                    color: hasValue
                        ? const Color(0xFF202938)
                        : const Color(0xFF94A3B8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Gap(8.w),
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
  }

  void _openDistrictPicker(BuildContext context) {
    if (controller.districtList.value.isEmpty) {
      controller.fetchDistrictList();
    }
    _showLocationPickerBottomSheet<Districts>(
      context: context,
      title: '$districtLabel · ${AppStrings.T.lbl_select_district}',
      itemsRx: controller.districtList,
      isLoading: controller.isLoadingDistrict,
      idSelector: (d) => d.id?.toString() ?? '',
      nameSelector: (d) => d.districtName ?? '',
      currentSelectedId: controller.selectedDistrict.value,
      onSelected: (id) {
        controller.selectedDistrict.value = id;
        controller.selectedSubDistrict.value = '';
        controller.selectedVillage.value = '';
        controller.subDistrictList.value = [];
        controller.villageList.value = [];
        if (id.isNotEmpty) {
          controller.fetchSubDistrictList(id);
        }
        onChanged?.call();
      },
    );
  }

  void _openSubDistrictPicker(BuildContext context) {
    if (controller.selectedDistrict.value.isEmpty) {
      AppSnackbar.showError(message: AppStrings.T.lbl_please_select_a_district);
      return;
    }
    if (controller.subDistrictList.value.isEmpty) {
      controller.fetchSubDistrictList(controller.selectedDistrict.value);
    }
    _showLocationPickerBottomSheet<SubDistrict>(
      context: context,
      title: '$talukaLabel · ${AppStrings.T.lbl_select_taluka}',
      itemsRx: controller.subDistrictList,
      isLoading: controller.isLoadingSubDistrict,
      idSelector: (sd) => sd.id?.toString() ?? '',
      nameSelector: (sd) => sd.subDistrictName ?? '',
      currentSelectedId: controller.selectedSubDistrict.value,
      onSelected: (id) {
        controller.selectedSubDistrict.value = id;
        controller.selectedVillage.value = '';
        controller.villageList.value = [];
        if (id.isNotEmpty) {
          controller.fetchVillageList(id);
        }
        onChanged?.call();
      },
    );
  }

  void _openVillagePicker(BuildContext context) {
    if (controller.selectedDistrict.value.isEmpty) {
      AppSnackbar.showError(message: AppStrings.T.lbl_please_select_a_district);
      return;
    }
    if (controller.selectedSubDistrict.value.isEmpty) {
      AppSnackbar.showError(
        message: AppStrings.T.lbl_please_select_a_sub_district,
      );
      return;
    }
    if (controller.villageList.value.isEmpty) {
      controller.fetchVillageList(controller.selectedSubDistrict.value);
    }
    _showLocationPickerBottomSheet<Village>(
      context: context,
      title: '$villageLabel · ${AppStrings.T.lbl_select_village}',
      itemsRx: controller.villageList,
      isLoading: controller.isLoadingVillage,
      idSelector: (v) => v.id?.toString() ?? '',
      nameSelector: (v) => v.villageName ?? '',
      currentSelectedId: controller.selectedVillage.value,
      onSelected: (id) {
        controller.selectedVillage.value = id;
        onChanged?.call();
      },
    );
  }

  void _showLocationPickerBottomSheet<T>({
    required BuildContext context,
    required String title,
    required Rx<List<T>> itemsRx,
    required RxBool isLoading,
    required String Function(T) idSelector,
    required String Function(T) nameSelector,
    required String currentSelectedId,
    required ValueChanged<String> onSelected,
  }) {
    final searchController = TextEditingController();
    final hasSearchText = false.obs;
    final searchQuery = ''.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          clipBehavior: Clip.antiAlias,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              children: [
                Gap(12.h),
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 12.w, 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF202938),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: (val) {
                      hasSearchText.value = val.trim().isNotEmpty;
                      searchQuery.value = val.trim().toLowerCase();
                    },
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      color: const Color(0xFF202938),
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: AppStrings.T.lbl_search,
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF94A3B8),
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF94A3B8),
                        size: 20,
                      ),
                      suffixIcon: Obx(() {
                        return hasSearchText.value
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  size: 18,
                                  color: Color(0xFF94A3B8),
                                ),
                                onPressed: () {
                                  searchController.clear();
                                  hasSearchText.value = false;
                                  searchQuery.value = '';
                                },
                              )
                            : const SizedBox.shrink();
                      }),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(
                          color: Color(0xFF0646A8),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const Divider(
                  height: 12,
                  thickness: 1,
                  color: Color(0xFFF8FAFC),
                ),
                Expanded(
                  child: Obx(() {
                    if (isLoading.value && itemsRx.value.isEmpty) {
                      return const ShimmerBottomSheetList(itemCount: 8);
                    }

                    final rawItems = itemsRx.value;
                    final q = searchQuery.value;
                    final list = q.isEmpty
                        ? rawItems
                        : rawItems.where((item) {
                            final name = nameSelector(item).toLowerCase();
                            return name.contains(q);
                          }).toList();

                    if (list.isEmpty) {
                      if (isLoading.value) {
                        return const ShimmerBottomSheetList(itemCount: 8);
                      }
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Text(
                            AppStrings.T.lbl_no_search_results,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: const Color(0xFF94A3B8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        thickness: 0.5,
                        color: Color(0xFFF8FAFC),
                      ),
                      itemBuilder: (context, index) {
                        final item = list[index];
                        final itemId = idSelector(item);
                        final itemName = nameSelector(item);
                        final isSelected = itemId == currentSelectedId;

                        return Material(
                          color: isSelected
                              ? const Color(0xFF0646A8).withValues(alpha: 0.08)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10.r),
                            onTap: () {
                              onSelected(itemId);
                              Navigator.of(ctx).pop();
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 14.h,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      itemName,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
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
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(searchController.dispose);
  }
}
