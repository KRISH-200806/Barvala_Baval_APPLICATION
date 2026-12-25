import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/themes/custom_color_extension.dart';

/// Reusable pagination bottom loading indicator.
/// Displays a shimmer placeholder or smooth CupertinoActivityIndicator at the bottom of a paginated list
/// while fetching next page data. Automatically hides when loading completes.
class PaginationBottomLoader extends StatelessWidget {
  final bool isLoading;
  final Widget? shimmer;
  final double? verticalPadding;
  final double radius;
  final Color? color;

  const PaginationBottomLoader({
    super.key,
    required this.isLoading,
    this.shimmer,
    this.verticalPadding,
    this.radius = 14.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return SizedBox(height: verticalPadding ?? 16.h);
    }

    if (shimmer != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding ?? 8.h),
        child: shimmer!,
      );
    }

    final Color indicatorColor =
        color ??
        Get.theme.customColors.primaryColor ??
        Theme.of(context).primaryColor;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding ?? 16.h),
      child: Center(
        child: CupertinoActivityIndicator(
          radius: radius.r,
          color: indicatorColor,
        ),
      ),
    );
  }
}
