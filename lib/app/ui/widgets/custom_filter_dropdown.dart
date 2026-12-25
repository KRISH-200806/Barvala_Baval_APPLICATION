// ignore_for_file: deprecated_member_use

import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class CustomFilterDropdown extends StatefulWidget {
  final List<String> items;
  final String hintText;
  final Rxn<String> selectedValue;
  final String? validator;
  final ValueChanged<String?> onChange;
  final Map<String, String>? itemNamesMap;

  const CustomFilterDropdown({
    super.key,
    required this.items,
    required this.hintText,
    required this.selectedValue,
    required this.onChange,
    this.itemNamesMap,
    this.validator,
  });

  @override
  CustomFilterDropdownState createState() => CustomFilterDropdownState();
}

class CustomFilterDropdownState extends State<CustomFilterDropdown>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
                if (_isExpanded) {
                  _animationController.forward();
                } else {
                  _animationController.reverse();
                }
              });
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                  bottomLeft: Radius.circular(_isExpanded ? 0 : 20.r),
                  bottomRight: Radius.circular(_isExpanded ? 0 : 20.r),
                ),
                border: Border.all(
                  width: 1.5.w,
                  color:
                      widget.selectedValue.value != null &&
                          widget.selectedValue.value!.isNotEmpty
                      ? Get.theme.customColors.primaryColor!
                      : Get.theme.customColors.greyBorder!,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        widget.selectedValue.value != null &&
                                widget.selectedValue.value!.isNotEmpty
                            ? (widget.itemNamesMap != null
                                  ? (widget.itemNamesMap![widget
                                            .selectedValue
                                            .value!] ??
                                        widget.selectedValue.value!)
                                  : widget.selectedValue.value!)
                            : widget.hintText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 16.sp,
                          color: Get.theme.customColors.black,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Gap(8.w),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 24.sp,
                        color: _isExpanded
                            ? (Get.theme.customColors.primaryColor ??
                                const Color(0xFF0646A8))
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? Container(
                    constraints: BoxConstraints(
                      maxHeight: widget.items.length > 4
                          ? 200.h
                          : widget.items.length * 50.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color:
                              widget.selectedValue.value != null &&
                                  widget.selectedValue.value!.isNotEmpty
                              ? Get.theme.customColors.primaryColor!
                              : Get.theme.customColors.greyBorder!,
                          width: 1.5.w,
                        ),
                        right: BorderSide(
                          color:
                              widget.selectedValue.value != null &&
                                  widget.selectedValue.value!.isNotEmpty
                              ? Get.theme.customColors.primaryColor!
                              : Get.theme.customColors.greyBorder!,
                          width: 1.5.w,
                        ),
                        bottom: BorderSide(
                          color:
                              widget.selectedValue.value != null &&
                                  widget.selectedValue.value!.isNotEmpty
                              ? Get.theme.customColors.primaryColor!
                              : Get.theme.customColors.greyBorder!,
                          width: 1.5.w,
                        ),
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(20.r),
                        bottomRight: Radius.circular(20.r),
                      ),
                      color: Get.theme.customColors.white,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const ClampingScrollPhysics(),
                      itemCount: widget.items.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: Get.theme.customColors.greyBorder!.withOpacity(
                          0.3,
                        ),
                      ),
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        final displayName = widget.itemNamesMap != null
                            ? (widget.itemNamesMap![item] ?? item)
                            : item;

                        return InkWell(
                          onTap: () {
                            widget.selectedValue.value = item;
                            widget.onChange(item);
                            setState(() {
                              _isExpanded = false;
                              _animationController.reverse();
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            child: Text(
                              displayName,
                              style: Theme.of(context).textTheme.bodyMedium!
                                  .copyWith(
                                    fontSize: 16.sp,
                                    color: Get.theme.customColors.black,
                                    fontWeight: FontWeight.w400,
                                  ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
