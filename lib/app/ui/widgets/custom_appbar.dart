import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppbar({
    super.key,
    this.title,
    this.titleText,
    this.hasLeadingIcon = true,
    this.actions,
    this.onLeadingTap,
    this.appbarBgColor,
    this.backArroBgColor,
    this.leadingIcon,
    this.centerTitle = false,
  });

  final Widget? title;
  final String? titleText;
  final bool hasLeadingIcon;
  final List<Widget>? actions;
  final VoidCallback? onLeadingTap;
  final Color? appbarBgColor;
  final Color? backArroBgColor;
  final Widget? leadingIcon;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final effectiveTitle = title ??
        (titleText != null
            ? Text(
                titleText!,
                style: TextStyle(
                  color: Get.theme.customColors.black ?? AppColors.primaryText,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null);

    final bgColor = appbarBgColor ?? AppColors.mainBg;

    return AppBar(
      backgroundColor: bgColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      titleSpacing: hasLeadingIcon ? 8.w : 20.w,
      toolbarHeight: 52.h,
      leadingWidth: hasLeadingIcon ? 44.w : 0,
      leading: hasLeadingIcon
          ? Padding(
              padding: EdgeInsets.only(left: 20.w),
              child: GestureDetector(
                onTap: onLeadingTap ??
                    () {
                      FocusScope.of(context).unfocus();
                      NavigationService.to.back();
                    },
                child: leadingIcon ??
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 25.sp,
                        color: Get.theme.customColors.black ??
                            AppColors.primaryText,
                      ),
                    ),
              ),
            )
          : null,
      title: effectiveTitle,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(52.h);
}
