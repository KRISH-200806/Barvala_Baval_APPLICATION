import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

/// Helper function to show the Material 3 confirmation dialog for blocking a user.
Future<void> showBlockUserDialog({
  required BuildContext context,
  required dynamic memberId,
  VoidCallback? onSuccess,
}) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return BlockUserDialog(memberId: memberId, onSuccess: onSuccess);
    },
  );
}

class BlockUserDialog extends StatefulWidget {
  final dynamic memberId;
  final VoidCallback? onSuccess;

  const BlockUserDialog({super.key, required this.memberId, this.onSuccess});

  @override
  State<BlockUserDialog> createState() => _BlockUserDialogState();
}

class _BlockUserDialogState extends State<BlockUserDialog> {
  bool _isLoading = false;

  Future<void> _handleBlockMember() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final homeController = getIt<HomeController>();
      final response = await homeController.blockMember(widget.memberId);

      // Check success from API response
      final status = response['status'];
      final isSuccess =
          status == true ||
          status == 'true' ||
          status == 1 ||
          (response.containsKey('data') && status != false) ||
          (response.containsKey('message') && status != false);

      if (isSuccess) {
        // 1. Immediately remove member from state so list updates reactively without reloading
        try {
          homeController.removeMemberById(widget.memberId);
        } catch (e) {
          debugPrint('Error removing member from local state: $e');
        }

        // 2. Close the confirmation dialog
        if (mounted) {
          Navigator.of(context).pop();
        }

        // 3. Trigger optional success callback (e.g. pop details screen)
        widget.onSuccess?.call();

        // 4. Show success Snackbar
        Get.snackbar(
          'Success',
          'Member blocked successfully.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor:
              Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8),
          colorText: Get.theme.customColors.white ?? Colors.white,
          margin: EdgeInsets.all(16.w),
          borderRadius: 8.r,
          duration: const Duration(seconds: 3),
        );
      } else {
        final errorMsg =
            response['message']?.toString() ??
            response['detail']?.toString() ??
            'Failed to block member. Please try again.';
        _showError(errorMsg);
      }
    } catch (e) {
      Get.log("❌ Error blocking member: $e");
      String errorMessage = 'Failed to block member. Please try again.';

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

      _showError(errorMessage);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.customColors.red ?? const Color(0xFFDC2626),
      colorText: Get.theme.customColors.white ?? Colors.white,
      margin: EdgeInsets.all(16.w),
      borderRadius: 8.r,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    final greyTextColor = Get.theme.customColors.greyTextColor ?? Colors.grey;

    return PopScope(
      canPop: !_isLoading,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        backgroundColor: Get.theme.customColors.white ?? Colors.white,
        surfaceTintColor: Colors.transparent,
        titlePadding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 12.h),
        contentPadding: EdgeInsets.symmetric(horizontal: 24.w),
        actionsPadding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: (Get.theme.customColors.red ?? const Color(0xFFDC2626))
                  .withValues(alpha: 0.1),
              child: Icon(
                Icons.block_rounded,
                color: Get.theme.customColors.red ?? const Color(0xFFDC2626),
                size: 20.sp,
              ),
            ),
            Gap(12.w),
            Expanded(
              child: Text(
                'Block User',
                style: Get.theme.textTheme.titleMedium?.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: Get.theme.customColors.black ?? Colors.black,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to block this member? You will no longer see this member\'s profile or interactions.',
          style: Get.theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14.sp,
            color: greyTextColor,
            height: 1.4,
          ),
        ),
        actions: [
          // Cancel Button: Closes dialog without API call
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Cancel',
              style: Get.theme.textTheme.labelMedium?.copyWith(
                color: greyTextColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Block Button: Shows loading indicator & calls API
          ElevatedButton(
            onPressed: _isLoading ? null : _handleBlockMember,
            style: ElevatedButton.styleFrom(
              backgroundColor: Get.theme.customColors.red ?? const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? SizedBox(
                    width: 18.w,
                    height: 18.h,
                    child: const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Block',
                    style: Get.theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
