import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

Widget textFormField({
  TextEditingController? controller,
  InputDecoration? decoration,
  Widget? prefixIcon,
  Widget? suffixIcon,
  required BuildContext context,
  String? hintText,
  void Function(String)? onChanged,
  String? Function(String?)? validator,
  TextInputType? keyboardType,
  int? errorMaxLines,
  List<TextInputFormatter>? inputFormatters,
  bool? obscureText,
  void Function()? onTap,
  bool? readOnly,
  int? maxLines,
  int? maxlength,
  TextInputAction? textInputAction,
  TextCapitalization? textCapitalization,
  TextStyle? style,
}) {
  final customColors = Get.theme.customColors;
  return SizedBox(
    child: TextFormField(
      onTap: onTap,
      validator: validator,
      readOnly: readOnly ?? false,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textInputAction: textInputAction ?? TextInputAction.done,
      textCapitalization: textCapitalization ?? TextCapitalization.words,
      cursorColor: customColors.primaryColor,
      textAlignVertical: TextAlignVertical.center,
      controller: controller,
      minLines: maxLines ?? 1,
      maxLength: maxlength ?? 50,
      maxLines: maxLines ?? 1,
      obscureText: obscureText ?? false,
      inputFormatters:
          inputFormatters ??
          ((obscureText == true ||
                  keyboardType == TextInputType.emailAddress ||
                  keyboardType == TextInputType.number ||
                  keyboardType == TextInputType.phone ||
                  keyboardType == TextInputType.visiblePassword ||
                  textCapitalization == TextCapitalization.none)
              ? null
              : [TitleCaseTextInputFormatter()]),
      style:
          style ??
          Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontSize: 16.sp,
            color: customColors.black,
            fontWeight: FontWeight.w500,
          ),
      decoration: InputDecoration(
        errorMaxLines: errorMaxLines,
        hintText: hintText,
        counterText: "",
        filled: true,
        fillColor: customColors.white,
        hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 15.sp,
          color: customColors.black!.withValues(alpha: 0.4),
          fontWeight: FontWeight.w400,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
        alignLabelWithHint: true,
        prefixIcon: prefixIcon == null
            ? null
            : Padding(
                padding: EdgeInsets.only(right: 4.w),
                child: SizedBox(
                  width: 48.w,
                  height: 48.h,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Get.isDarkMode
                            ? Colors.white
                            : (customColors.primaryColor ??
                                  AppColors.primaryBlue),
                        BlendMode.srcIn,
                      ),
                      child: prefixIcon,
                    ),
                  ),
                ),
              ),
        prefixIconConstraints: BoxConstraints(minWidth: 48.w, minHeight: 48.h),
        suffixIcon: suffixIcon == null
            ? null
            : Padding(
                padding: EdgeInsets.only(left: 4.w),
                child: SizedBox(
                  width: 48.w,
                  height: 48.h,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Get.isDarkMode
                            ? Colors.white
                            : (customColors.black ?? AppColors.primaryText)
                                  .withValues(alpha: 0.6),
                        BlendMode.srcIn,
                      ),
                      child: suffixIcon,
                    ),
                  ),
                ),
              ),
        suffixIconConstraints: BoxConstraints(minWidth: 48.w, minHeight: 48.h),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: customColors.greyBorder ?? AppColors.defaultBorder,
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: customColors.primaryColor!,
            width: 1.5.w,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: customColors.greyBorder ?? AppColors.defaultBorder,
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        errorStyle: TextStyle(
          fontSize: 12.sp,
          color: AppColors.error,
          fontWeight: FontWeight.w500,
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 1.w),
          borderRadius: BorderRadius.circular(12.r),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 1.5.w),
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    ),
  );
}
