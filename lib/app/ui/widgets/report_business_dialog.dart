import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/controllers/business_controller.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

/// Shows the Business Report flow starting from the Report Dialog to Confirm Dialog.
void showReportBusinessDialog(
  BuildContext context, {
  required String businessId,
  bool isOwner = false,
  VoidCallback? onSuccess,
}) {
  if (isOwner) {
    Get.snackbar(
      AppStrings.T.lbl_error,
      'You cannot report your own business.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.customColors.red ?? const Color(0xFFDC2626),
      colorText: Get.theme.customColors.white ?? Colors.white,
      margin: EdgeInsets.all(16.w),
      borderRadius: 8.r,
      duration: const Duration(seconds: 4),
    );
    return;
  }

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) =>
        ReportBusinessDialog(businessId: businessId, onSuccess: onSuccess),
  );
}

class ReportBusinessDialog extends StatefulWidget {
  final String businessId;
  final VoidCallback? onSuccess;

  const ReportBusinessDialog({
    super.key,
    required this.businessId,
    this.onSuccess,
  });

  @override
  State<ReportBusinessDialog> createState() => _ReportBusinessDialogState();
}

class _ReportBusinessDialogState extends State<ReportBusinessDialog> {
  final TextEditingController _descriptionController = TextEditingController();
  String? _selectedReason;

  final List<String> _reportReasons = [
    'Inappropriate content',
    'Fraud or scam',
    'Incorrect or misleading information',
    'Closed or duplicate business',
    'Harassment or offensive behavior',
    'Other',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _onProceedToConfirm() {
    if (_selectedReason == null || _selectedReason!.isEmpty) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        'Please select a reason for reporting.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red ?? const Color(0xFFDC2626),
        colorText: Get.theme.customColors.white ?? Colors.white,
        margin: EdgeInsets.all(16.w),
        borderRadius: 8.r,
      );
      return;
    }

    _showConfirmReportDialog();
  }

  void _showConfirmReportDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (confirmContext) {
        return _ConfirmReportDialogContent(
          businessId: widget.businessId,
          selectedReason: _selectedReason!,
          customDescription: _descriptionController.text.trim(),
          onReportSuccess: () {
            // Immediately remove the business from HomeController state for instant UI update without reloading
            try {
              getIt<HomeController>().removeBusinessById(widget.businessId);
            } catch (e) {
              debugPrint('Error removing business from state: $e');
            }

            // Close Confirm Dialog
            Navigator.of(confirmContext).pop();
            // Close Report Dialog
            if (mounted) {
              Navigator.of(context).pop();
            }
            // Trigger refresh callback if provided
            widget.onSuccess?.call();
            // Show Success Snackbar
            Get.snackbar(
              'Success',
              'Business reported successfully.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor:
                  Get.theme.customColors.primaryColor ??
                  const Color(0xFF0646A8),
              colorText: Get.theme.customColors.white ?? Colors.white,
              margin: EdgeInsets.all(16.w),
              borderRadius: 8.r,
              duration: const Duration(seconds: 3),
            );
          },
          onReportError: (String errorMessage) {
            // Close only Confirm Dialog (keep Report Dialog open)
            Navigator.of(confirmContext).pop();
            // Show Error in Snackbar
            Get.snackbar(
              AppStrings.T.lbl_error,
              errorMessage,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Get.theme.customColors.red ?? const Color(0xFFDC2626),
              colorText: Get.theme.customColors.white ?? Colors.white,
              margin: EdgeInsets.all(16.w),
              borderRadius: 8.r,
              duration: const Duration(seconds: 4),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor =
        Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8);
    final greyTextColor = Get.theme.customColors.greyTextColor ?? Colors.grey;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      backgroundColor: Get.theme.customColors.white ?? Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.report_problem_rounded,
                        color: primaryColor,
                        size: 24.sp,
                      ),
                      Gap(8.w),
                      Text(
                        'Report Business',
                        style: Get.theme.textTheme.titleMedium?.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Get.theme.customColors.black ?? Colors.black,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: greyTextColor, size: 20.sp),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              Gap(8.h),
              Text(
                'Please select a reason for reporting this business:',
                style: Get.theme.textTheme.bodySmall?.copyWith(
                  color: greyTextColor,
                  fontSize: 13.sp,
                ),
              ),
              Gap(12.h),

              // Reason List (Scrollable)
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._reportReasons.map((reason) {
                        final isSelected = _selectedReason == reason;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedReason = reason;
                            });
                          },
                          borderRadius: BorderRadius.circular(8.r),
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 4.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryColor.withValues(alpha: 0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: isSelected
                                    ? primaryColor
                                    : (Get.theme.customColors.greyBorder ??
                                              Colors.grey.shade300)
                                          .withValues(alpha: 0.5),
                                width: isSelected ? 1.5.w : 1.w,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: isSelected
                                      ? primaryColor
                                      : greyTextColor,
                                  size: 18.sp,
                                ),
                                Gap(10.w),
                                Expanded(
                                  child: Text(
                                    reason,
                                    style: Get.theme.textTheme.bodyMedium
                                        ?.copyWith(
                                          fontSize: 14.sp,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: isSelected
                                              ? primaryColor
                                              : (Get.theme.customColors.black ??
                                                    Colors.black),
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      Gap(12.h),

                      // Description Field
                      Text(
                        'Description (Optional)',
                        style: Get.theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Get.theme.customColors.black ?? Colors.black,
                        ),
                      ),
                      Gap(6.h),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        style: Get.theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter additional details...',
                          hintStyle: Get.theme.textTheme.bodySmall?.copyWith(
                            color: greyTextColor,
                            fontSize: 13.sp,
                          ),
                          contentPadding: EdgeInsets.all(12.w),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide(
                              color:
                                  Get.theme.customColors.greyBorder ??
                                  Colors.grey.shade300,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide(
                              color:
                                  (Get.theme.customColors.greyBorder ??
                                          Colors.grey.shade300)
                                      .withValues(alpha: 0.8),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide(
                              color: primaryColor,
                              width: 1.5.w,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Gap(16.h),

              // Action Button (Full Width Report Button)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onProceedToConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Report',
                    style: Get.theme.textTheme.labelSmall?.copyWith(
                      color: Get.theme.customColors.white ?? Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confirmation Dialog with non-dismissible loading state and API call
class _ConfirmReportDialogContent extends StatefulWidget {
  final String businessId;
  final String selectedReason;
  final String customDescription;
  final VoidCallback onReportSuccess;
  final ValueChanged<String> onReportError;

  const _ConfirmReportDialogContent({
    required this.businessId,
    required this.selectedReason,
    required this.customDescription,
    required this.onReportSuccess,
    required this.onReportError,
  });

  @override
  State<_ConfirmReportDialogContent> createState() =>
      _ConfirmReportDialogContentState();
}

class _ConfirmReportDialogContentState
    extends State<_ConfirmReportDialogContent> {
  bool _isLoading = false;

  Future<void> _handleConfirmReport() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final businessController = getIt<BusinessController>();
      final response = await businessController.reportBusiness(
        businessId: widget.businessId,
        reason: widget.selectedReason,
        description: widget.customDescription,
      );

      // Check success from response
      final status = response['status'];
      final isSuccess =
          status == true ||
          status == 'true' ||
          status == 1 ||
          (response.containsKey('data') && status != false);

      if (isSuccess) {
        widget.onReportSuccess();
      } else {
        final errorMsg =
            response['message']?.toString() ??
            'Failed to report business. Please try again.';
        widget.onReportError(errorMsg);
      }
    } catch (e) {
      Get.log("❌ Error submitting business report: $e");
      String errorMessage = 'Failed to report business. Please try again.';

      if (e is DioException) {
        if (e.response?.data is Map<String, dynamic>) {
          final resData = e.response!.data as Map<String, dynamic>;
          errorMessage =
              resData['message']?.toString() ??
              resData['detail']?.toString() ??
              resData['error']?.toString() ??
              errorMessage;
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          errorMessage = AppStrings.T.lbl_connection_timeout_msg;
        } else if (e.type == DioExceptionType.connectionError) {
          errorMessage = AppStrings.T.lbl_no_internet_msg;
        } else if (e.message != null && e.message!.isNotEmpty) {
          errorMessage = e.message!;
        }
      } else if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      widget.onReportError(errorMessage);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor =
        Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8);
    final greyTextColor = Get.theme.customColors.greyTextColor ?? Colors.grey;

    return PopScope(
      canPop: !_isLoading,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        backgroundColor: Get.theme.customColors.white ?? Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: _isLoading
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Gap(12.h),
                    Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                        strokeWidth: 3.w,
                      ),
                    ),
                    Gap(20.h),
                    Text(
                      'Submitting report...',
                      style: Get.theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Get.theme.customColors.black ?? Colors.black,
                      ),
                    ),
                    Gap(12.h),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon Header
                    CircleAvatar(
                      radius: 28.r,
                      backgroundColor: primaryColor.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.help_outline_rounded,
                        color: primaryColor,
                        size: 30.sp,
                      ),
                    ),
                    Gap(16.h),

                    // Title
                    Text(
                      'Confirm Report',
                      style: Get.theme.textTheme.titleMedium?.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: Get.theme.customColors.black ?? Colors.black,
                      ),
                    ),
                    Gap(8.h),

                    // Subtitle / Prompt
                    Text(
                      'Are you sure you want to report this business?',
                      textAlign: TextAlign.center,
                      style: Get.theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: greyTextColor,
                      ),
                    ),
                    Gap(24.h),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              side: BorderSide(
                                color:
                                    Get.theme.customColors.greyBorder ??
                                    Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              AppStrings.T.lbl_cancel,
                              style: Get.theme.textTheme.labelSmall?.copyWith(
                                color: greyTextColor,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        Gap(12.w),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleConfirmReport,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'OK',
                              style: Get.theme.textTheme.labelSmall?.copyWith(
                                color:
                                    Get.theme.customColors.white ??
                                    Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
