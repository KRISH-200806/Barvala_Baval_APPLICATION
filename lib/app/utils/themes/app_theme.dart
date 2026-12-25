import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class SpAppTheme {
  SpAppTheme._();

  static const String appFontFamily = 'Montserrat';

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: appFontFamily,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryBlue,
      onPrimary: AppColors.whiteText,
      primaryContainer: AppColors.lightBlueBg,
      secondary: AppColors.agricultureGreen,
      onSecondary: AppColors.whiteText,
      secondaryContainer: AppColors.lightGreenBg,
      error: AppColors.error,
      onError: AppColors.whiteText,
      surface: AppColors.mainBg,
      onSurface: AppColors.primaryText,
      outline: AppColors.defaultBorder,
    ),
    extensions: const <ThemeExtension<dynamic>>[CustomColors.light],
    dividerTheme: const DividerThemeData(
      color: AppColors.defaultBorder,
      thickness: 1,
    ),
    scaffoldBackgroundColor: CustomColors.light.bgColor,
    datePickerTheme: DatePickerThemeData(
      cancelButtonStyle: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: appFontFamily,
            color: CustomColors.light.primaryColor,
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      confirmButtonStyle: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: appFontFamily,
            color: CustomColors.light.primaryColor,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      headerHelpStyle: TextStyle(
        fontFamily: appFontFamily,
        color: AppColors.primaryText,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
      headerHeadlineStyle: TextStyle(
        fontFamily: appFontFamily,
        color: AppColors.primaryText,
        fontSize: 24.sp,
        fontWeight: FontWeight.w500,
      ),
      weekdayStyle: TextStyle(
        fontFamily: appFontFamily,
        color: AppColors.primaryText,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
      dayStyle: TextStyle(
        fontFamily: appFontFamily,
        color: AppColors.primaryText,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.primaryBlue.withValues(alpha: 0.5);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.hoverBlue;
          }
          return AppColors.primaryBlue;
        }),
        foregroundColor: const WidgetStatePropertyAll(AppColors.whiteText),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
          ),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryBlue,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return CustomColors.light.white;
        }
        return CustomColors.light.red;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return CustomColors.light.greyTextColor?.withValues(alpha: 0.5);
        }
        return CustomColors.light.red?.withValues(alpha: 0.5);
      }),
      thumbIcon: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Icon(Icons.done, color: CustomColors.light.primaryColor);
        }
        return null;
      }),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: CustomColors.light.white,
      surfaceTintColor: CustomColors.light.transparent,
      titleTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: CustomColors.light.black,
      ),
      iconTheme: IconThemeData(color: CustomColors.light.black),
    ),
    checkboxTheme: CheckboxThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      visualDensity: VisualDensity.compact,
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return CustomColors.light.primaryColor;
        }
        return CustomColors.light.greyBg;
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CustomColors.light.textfieldFillColor,
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.defaultBorder),
        borderRadius: BorderRadius.circular(20.r),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.defaultBorder),
        borderRadius: BorderRadius.circular(20.r),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.primaryBlue),
        borderRadius: BorderRadius.circular(20.r),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(20.r),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.r),
        borderSide: BorderSide(color: CustomColors.light.red!),
      ),
      contentPadding: const EdgeInsets.all(16),
      errorStyle: TextStyle(
        fontFamily: appFontFamily,
        color: CustomColors.light.red,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
      hintStyle: WidgetStateTextStyle.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return TextStyle(
            fontFamily: appFontFamily,
            color: CustomColors.light.red,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          );
        }
        return TextStyle(
          fontFamily: appFontFamily,
          color: CustomColors.light.greyTextColor,
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
        );
      }),
      floatingLabelBehavior: FloatingLabelBehavior.never,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: CustomColors.light.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    ),
    dividerColor: CustomColors.light.bgOneColor,
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: CustomColors.light.primaryColor,
    ),
    textTheme: TextTheme(
      labelSmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
      titleLarge: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w500,
      ),
      displayMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
      ),
      displaySmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
      headlineSmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: appFontFamily,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryBlue,
      onPrimary: AppColors.whiteText,
      primaryContainer: CustomColors.dark.bgOneColor,
      secondary: AppColors.freshGreen,
      onSecondary: AppColors.primaryText,
      secondaryContainer: CustomColors.dark.greyTextColor,
      error: AppColors.error,
      onError: AppColors.whiteText,
      surface: const Color(0xff111C33),
      onSurface: AppColors.whiteText,
      outline: CustomColors.dark.primaryColor,
    ),
    extensions: const <ThemeExtension<dynamic>>[CustomColors.dark],
    scaffoldBackgroundColor: CustomColors.dark.bgColor,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.primaryBlue.withValues(alpha: 0.5);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.hoverBlue;
          }
          return AppColors.primaryBlue;
        }),
        foregroundColor: const WidgetStatePropertyAll(AppColors.whiteText),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
          ),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return CustomColors.dark.white;
        }
        return CustomColors.dark.red;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return CustomColors.dark.greyTextColor?.withValues(alpha: 0.5);
        }
        return CustomColors.dark.red?.withValues(alpha: 0.5);
      }),
      thumbIcon: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Icon(Icons.done, color: CustomColors.dark.primaryColor);
        }
        return null;
      }),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: CustomColors.dark.primaryColor,
      titleTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: CustomColors.dark.white,
      ),
      iconTheme: IconThemeData(color: CustomColors.dark.white),
    ),
    checkboxTheme: CheckboxThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      visualDensity: VisualDensity.compact,
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return CustomColors.dark.primaryColor;
        }
        return CustomColors.dark.greyBg;
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CustomColors.dark.textfieldFillColor,
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xff334155)),
        borderRadius: BorderRadius.circular(20.r),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xff334155)),
        borderRadius: BorderRadius.circular(20.r),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.primaryBlue),
        borderRadius: BorderRadius.circular(20.r),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(20.r),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.r),
        borderSide: BorderSide(color: CustomColors.dark.red!),
      ),
      errorStyle: TextStyle(
        fontFamily: appFontFamily,
        color: CustomColors.dark.red,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
      hintStyle: WidgetStateTextStyle.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return TextStyle(
            fontFamily: appFontFamily,
            color: CustomColors.dark.red,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          );
        }
        return TextStyle(
          fontFamily: appFontFamily,
          color: CustomColors.dark.greyTextColor,
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
        );
      }),
      floatingLabelBehavior: FloatingLabelBehavior.never,
    ),
    textTheme: TextTheme(
      labelSmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
      titleLarge: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w500,
      ),
      displayMedium: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
      ),
      displaySmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
      headlineSmall: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
      ),
    ),
  );
}
