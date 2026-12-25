import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class TermsAndConditionsWidget extends StatefulWidget {
  final bool isAccepted;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;

  const TermsAndConditionsWidget({
    super.key,
    required this.isAccepted,
    required this.onChanged,
    this.onTermsTap,
    this.onPrivacyTap,
  });

  @override
  State<TermsAndConditionsWidget> createState() =>
      _TermsAndConditionsWidgetState();
}

class _TermsAndConditionsWidgetState extends State<TermsAndConditionsWidget> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        if (widget.onTermsTap != null) {
          widget.onTermsTap!();
        } else {
          Get.toNamed(AppRoutes.termsAndConditionsScreen);
        }
      };
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        if (widget.onPrivacyTap != null) {
          widget.onPrivacyTap!();
        } else {
          Get.toNamed(AppRoutes.privacyPolicyScreen);
        }
      };
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 24.w,
          height: 24.h,
          child: Checkbox(
            value: widget.isAccepted,
            activeColor: const Color(0xFF0646A8),
            checkColor: Colors.white,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
            side: BorderSide(
              color: widget.isAccepted
                  ? const Color(0xFF0646A8)
                  : const Color(0xFFCBD5E1),
              width: 1.5,
            ),
            onChanged: (bool? value) {
              widget.onChanged(value ?? false);
            },
          ),
        ),
        Gap(10.w),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: 'I agree to the ',
              style: Get.textTheme.bodySmall?.copyWith(
                color: Get.theme.customColors.black,
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: 'Terms & Conditions',
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF0646A8),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: const Color(0xFF0646A8),
                    height: 1.4,
                  ),
                  recognizer: _termsRecognizer,
                ),
                TextSpan(
                  text: ' and ',
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: Get.theme.customColors.black,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
                TextSpan(
                  text: 'Privacy Policy.',
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF0646A8),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: const Color(0xFF0646A8),
                    height: 1.4,
                  ),
                  recognizer: _privacyRecognizer,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
