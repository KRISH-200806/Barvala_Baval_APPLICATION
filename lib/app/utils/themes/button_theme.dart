import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class ButtonThemeHelper {
  // Primary Button Theme
  static ButtonStyle primaryButtonStyle(BuildContext context) {
    return ButtonStyle(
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
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(100.r)),
      ),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    );
  }

  // Secondary Button Theme
  static ButtonStyle secondaryButtonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(100.r),
        side: const BorderSide(color: AppColors.primaryBlue, width: 1.0),
      ),
      padding: EdgeInsets.zero,
      elevation: 0,
      backgroundColor: AppColors.mainBg,
      foregroundColor: AppColors.primaryBlue,
    );
  }

  // Primary Button Theme
  static ButtonStyle primaryButtonStyleR(BuildContext context) {
    return ButtonStyle(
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
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    );
  }

  // Secondary Button Theme
  static ButtonStyle secondaryButtonStyleR(BuildContext context) {
    return ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: const BorderSide(color: AppColors.primaryBlue, width: 1.0),
      ),
      padding: EdgeInsets.zero,
      elevation: 0,
      backgroundColor: AppColors.mainBg,
      foregroundColor: AppColors.primaryBlue,
    );
  }
}
