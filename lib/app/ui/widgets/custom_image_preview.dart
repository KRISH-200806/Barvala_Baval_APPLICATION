import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

/// Enum to define the shape of the image preview
enum ImagePreviewShape {
  /// No shape - displays full image without clipping
  none,

  /// Circle shape - displays image in a circular frame
  circle,

  /// Square shape with rounded corners
  square,
}

class CustomImagePreview extends StatelessWidget {
  final String imagePath;
  final Widget? customWidget;
  final ImagePreviewShape shape;
  final String? heroTag;
  final bool isPrimaryBorder;

  const CustomImagePreview({
    super.key,
    this.imagePath = '',
    this.customWidget,
    this.heroTag,
    this.shape = ImagePreviewShape.none,
    this.isPrimaryBorder = false,
  });

  /// Legacy constructor for backward compatibility
  @Deprecated(
    'Use shape parameter instead. Use ImagePreviewShape.circle for isCircle: true',
  )
  factory CustomImagePreview.legacy({
    Key? key,
    required String imagePath,
    String? heroTag,
    bool isCircle = false,
  }) {
    return CustomImagePreview(
      key: key,
      imagePath: imagePath,
      heroTag: heroTag,
      shape: isCircle ? ImagePreviewShape.circle : ImagePreviewShape.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasHero = heroTag != null && heroTag!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w, top: 4.h),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white),
              ),
              onPressed: () => Get.back(),
            ),
          ),
        ],
        elevation: 0,
      ),
      body: Container(
        color: Colors.black,
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 5.0,
            child: hasHero
                ? Hero(tag: heroTag!, child: _buildImage())
                : _buildImage(),
          ),
        ),
      ),
    );
  }

  /// Builds the image widget based on the shape
  Widget _buildImage() {
    switch (shape) {
      case ImagePreviewShape.circle:
        return _buildCircleImage();
      case ImagePreviewShape.square:
        return _buildSquareImage();
      case ImagePreviewShape.none:
        return customWidget ??
            CustomImageView(
              imagePath: imagePath,
              width: double.infinity,
              fit: BoxFit.contain,
            );
    }
  }

  /// Builds circular image preview
  Widget _buildCircleImage() {
    return Container(
      width: 280.w,
      height: 280.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: isPrimaryBorder
              ? Get.theme.customColors.primaryColor!
              : Get.theme.customColors.orange!,
          width: 3.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipOval(
        child:
            customWidget ??
            CustomImageView(imagePath: imagePath, fit: BoxFit.cover),
      ),
    );
  }

  /// Builds square image preview with rounded corners
  Widget _buildSquareImage() {
    return Container(
      width: 280.w,
      height: 280.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Get.theme.customColors.primaryColor!,
          width: 3.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          18.r,
        ), // Slightly smaller to account for border
        child:
            customWidget ??
            CustomImageView(imagePath: imagePath, fit: BoxFit.cover),
      ),
    );
  }

  /// Show circular image preview
  static void showCircle({
    String imagePath = '',
    Widget? customWidget,
    String? heroTag,
    bool isPrimaryBorder = false,
  }) {
    Get.to(
      () => CustomImagePreview(
        imagePath: imagePath,
        customWidget: customWidget,
        heroTag: heroTag,
        shape: ImagePreviewShape.circle,
        isPrimaryBorder: isPrimaryBorder,
      ),
      transition: Transition.fadeIn,
      fullscreenDialog: true,
      opaque: false,
    );
  }

  /// Show square image preview with rounded corners
  static void showSquare({required String imagePath, String? heroTag}) {
    Get.to(
      () => CustomImagePreview(
        imagePath: imagePath,
        heroTag: heroTag,
        shape: ImagePreviewShape.square,
      ),
      transition: Transition.fadeIn,
      fullscreenDialog: true,
      opaque: false,
    );
  }

  /// Show full image preview without shape (default)
  static void showFull({required String imagePath, String? heroTag}) {
    Get.to(
      () => CustomImagePreview(
        imagePath: imagePath,
        heroTag: heroTag,
        shape: ImagePreviewShape.none,
      ),
      transition: Transition.fadeIn,
      fullscreenDialog: true,
      opaque: false,
    );
  }

  /// Legacy show method for backward compatibility
  static void show({
    required String imagePath,
    String? heroTag,
    bool isCircle = false,
  }) {
    Get.to(
      () => CustomImagePreview(
        imagePath: imagePath,
        heroTag: heroTag,
        shape: isCircle ? ImagePreviewShape.circle : ImagePreviewShape.none,
      ),
      transition: Transition.fadeIn,
      fullscreenDialog: true,
      opaque: false,
    );
  }
}
