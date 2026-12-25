import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:shimmer/shimmer.dart';

/// Centralized, modular Shimmer Loading System for Baravala Baval Application.
class CommonShimmer extends StatelessWidget {
  final Widget child;

  const CommonShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE2E8F0),
      highlightColor: Colors.white,
      period: const Duration(milliseconds: 1400),
      child: child,
    );
  }
}

/// Shimmer Box / Container Placeholder
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadiusGeometry? borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: borderRadius ?? BorderRadius.circular(8.r),
      ),
    );
  }
}

/// Shimmer Circle Placeholder (Avatars, Badge Icons)
class ShimmerCircle extends StatelessWidget {
  final double size;

  const ShimmerCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFE2E8F0),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Shimmer User Card matching sleek rounded card design
class ShimmerUserCard extends StatelessWidget {
  const ShimmerUserCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Row(
          children: [
            ShimmerCircle(size: 46.w),
            Gap(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShimmerBox(width: 140.w, height: 14.h),
                  Gap(6.h),
                  ShimmerBox(width: 90.w, height: 11.h),
                ],
              ),
            ),
            Gap(8.w),
            ShimmerBox(
              width: 24.w,
              height: 24.h,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer Business Card matching sleek rounded card design
class ShimmerBusinessCard extends StatelessWidget {
  const ShimmerBusinessCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Banner Area
            Container(
              height: 130.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              ),
            ),
            // Bottom Info Area
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ShimmerCircle(size: 36.w),
                      Gap(10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(width: 150.w, height: 14.h),
                            Gap(4.h),
                            ShimmerBox(width: 100.w, height: 11.h),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(12.h),
                  Row(
                    children: [
                      ShimmerBox(width: 80.w, height: 12.h),
                      const Spacer(),
                      ShimmerBox(width: 90.w, height: 12.h),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer My Business Card matching sleek rounded card design
class ShimmerMyBusinessCard extends StatelessWidget {
  const ShimmerMyBusinessCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Banner Image
            Container(
              height: 120.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerBox(width: 160.w, height: 15.h),
                      ShimmerBox(
                        width: 65.w,
                        height: 22.h,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ],
                  ),
                  Gap(8.h),
                  ShimmerBox(width: 120.w, height: 12.h),
                  Gap(6.h),
                  ShimmerBox(width: 90.w, height: 11.h),
                  Gap(12.h),
                  Row(
                    children: [
                      Expanded(
                        child: ShimmerBox(
                          width: double.infinity,
                          height: 34.h,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: ShimmerBox(
                          width: double.infinity,
                          height: 34.h,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer Horizontal Business Card for Home screen
class ShimmerHorizontalBusinessCard extends StatelessWidget {
  const ShimmerHorizontalBusinessCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320.w,
      margin: EdgeInsets.only(right: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 130.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 160.w, height: 14.h),
                  Gap(6.h),
                  ShimmerBox(width: 110.w, height: 11.h),
                  Gap(8.h),
                  ShimmerBox(width: 90.w, height: 11.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer Village Card matching sleek rounded card design
class ShimmerVillageCard extends StatelessWidget {
  const ShimmerVillageCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Row(
          children: [
            ShimmerCircle(size: 44.w),
            Gap(14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 120.w, height: 14.h),
                  Gap(4.h),
                  ShimmerBox(width: 70.w, height: 11.h),
                ],
              ),
            ),
            ShimmerBox(
              width: 32.w,
              height: 16.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer Announcement Card matching exact screenshot rounded card layout
class ShimmerAnnouncementCard extends StatelessWidget {
  const ShimmerAnnouncementCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 140.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 200.w, height: 14.h),
                  Gap(8.h),
                  Row(
                    children: [
                      ShimmerBox(
                        width: 14.w,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                      Gap(6.w),
                      ShimmerBox(width: 80.w, height: 11.h),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer Profile Header Skeleton
class ShimmerProfileHeader extends StatelessWidget {
  const ShimmerProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160.h,
      padding: EdgeInsets.fromLTRB(16.w, 40.h, 16.w, 24.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0646A8),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
      ),
      child: CommonShimmer(
        child: Row(
          children: [
            ShimmerCircle(size: 64.w),
            Gap(16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShimmerBox(width: 150.w, height: 16.h),
                  Gap(8.h),
                  ShimmerBox(width: 100.w, height: 12.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Complete Shimmer Profile Skeleton for ViewProfileScreen & MemberDetailsScreen
class ShimmerProfileSkeleton extends StatelessWidget {
  const ShimmerProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerProfileHeader(),
          Gap(16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardSkeleton(titleWidth: 120.w, rows: 4),
                Gap(16.h),
                _buildCardSkeleton(titleWidth: 100.w, rows: 3),
                Gap(16.h),
                _buildCardSkeleton(titleWidth: 110.w, rows: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardSkeleton({required double titleWidth, required int rows}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
      ),
      child: CommonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: titleWidth, height: 14.h),
            Gap(12.h),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF8FAFC)),
            Gap(12.h),
            ...List.generate(rows, (index) {
              return Padding(
                padding: EdgeInsets.only(bottom: index == rows - 1 ? 0 : 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: 80.w, height: 12.h),
                    ShimmerBox(width: 120.w, height: 12.h),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Reusable Shimmer List Container
class ShimmerList extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int)? itemBuilder;
  final Widget? itemWidget;
  final EdgeInsetsGeometry? padding;
  final Axis scrollDirection;

  const ShimmerList({
    super.key,
    this.itemCount = 6,
    this.itemBuilder,
    this.itemWidget,
    this.padding,
    this.scrollDirection = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: padding ?? EdgeInsets.all(16.w),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      scrollDirection: scrollDirection,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (itemBuilder != null) {
          return itemBuilder!(context, index);
        }
        return itemWidget ?? const ShimmerUserCard();
      },
    );
  }
}

/// Shimmer placeholder list for bottom sheet selection dialogs (village, district, taluka, etc.)
class ShimmerBottomSheetList extends StatelessWidget {
  final int itemCount;
  const ShimmerBottomSheetList({super.key, this.itemCount = 8});

  @override
  Widget build(BuildContext context) {
    return CommonShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          thickness: 0.5,
          color: Color(0xFFF8FAFC),
        ),
        itemBuilder: (context, index) {
          final widthFactor = (index % 4 == 0)
              ? 0.65
              : (index % 4 == 1)
                  ? 0.42
                  : (index % 4 == 2)
                      ? 0.72
                      : 0.55;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
            child: Row(
              children: [
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2E8F0),
                    shape: BoxShape.circle,
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ShimmerBox(
                      width: MediaQuery.of(context).size.width * widthFactor,
                      height: 15.h,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
