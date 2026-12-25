// ignore_for_file: deprecated_member_use

import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class CustomDropdown extends StatefulWidget {
  final List<String> items;
  final String hintText;
  final Widget? prefixIcon;
  final RxString selectedValue;
  final String? validator;
  final ValueChanged<String?> onChange;
  final Map<String, String> itemNamesMap;

  const CustomDropdown({
    super.key,
    required this.items,
    required this.hintText,
    required this.selectedValue,
    required this.onChange,
    required this.itemNamesMap,
    this.validator,
    this.prefixIcon,
  });

  @override
  CustomDropdownState createState() => CustomDropdownState();
}

class CustomDropdownState extends State<CustomDropdown>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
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
    return Obx(() {
      final String currentSelected = widget.selectedValue.value;
      final bool hasSelection = currentSelected.isNotEmpty;
      final String displayText = hasSelection
          ? (widget.itemNamesMap[currentSelected] ??
                widget.itemNamesMap[currentSelected.toLowerCase()] ??
                currentSelected)
          : widget.hintText;

      final primaryColor =
          Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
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
            child: InputDecorator(
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
                prefixIcon: widget.prefixIcon != null
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: widget.prefixIcon,
                      )
                    : null,
                prefixIconConstraints: widget.prefixIcon != null
                    ? BoxConstraints(minWidth: 48.w, minHeight: 48.h)
                    : null,
                border: OutlineInputBorder(
                  borderRadius: _isExpanded
                      ? BorderRadius.vertical(top: Radius.circular(16.r))
                      : BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: _isExpanded ? primaryColor : const Color(0xFFE2E8F0),
                    width: _isExpanded ? 1.5 : 1.2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: _isExpanded
                      ? BorderRadius.vertical(top: Radius.circular(16.r))
                      : BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: _isExpanded ? primaryColor : const Color(0xFFE2E8F0),
                    width: _isExpanded ? 1.5 : 1.2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: _isExpanded
                      ? BorderRadius.vertical(top: Radius.circular(16.r))
                      : BorderRadius.circular(16.r),
                  borderSide: BorderSide(color: primaryColor, width: 1.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      displayText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: hasSelection
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: hasSelection
                            ? const Color(0xFF202938)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  Gap(8.w),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _isExpanded
                          ? primaryColor
                          : const Color(0xFF64748B),
                      size: 22.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Container(
              constraints: BoxConstraints(
                maxHeight: widget.items.length > 4
                    ? 260.h
                    : widget.items.length * 54.h,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16.r),
                ),
                border: Border(
                  left: BorderSide(color: primaryColor, width: 1.5),
                  right: BorderSide(color: primaryColor, width: 1.5),
                  bottom: BorderSide(color: primaryColor, width: 1.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const ClampingScrollPhysics(),
                itemCount: widget.items.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF8FAFC),
                ),
                itemBuilder: (context, index) {
                  final id = widget.items[index];
                  final name =
                      widget.itemNamesMap[id] ??
                      widget.itemNamesMap[id.toLowerCase()] ??
                      id;
                  final bool isSelected = currentSelected == id;

                  return InkWell(
                    onTap: () {
                      widget.selectedValue.value = id;
                      widget.onChange(id);
                      setState(() {
                        _isExpanded = false;
                        _animationController.reverse();
                      });
                    },
                    child: Container(
                      color: isSelected
                          ? primaryColor.withValues(alpha: 0.05)
                          : Colors.transparent,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                color: isSelected
                                    ? primaryColor
                                    : const Color(0xFF202938),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (isSelected) ...[
                            Gap(8.w),
                            Icon(
                              Icons.check_rounded,
                              color: primaryColor,
                              size: 18.sp,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    });
  }
}
