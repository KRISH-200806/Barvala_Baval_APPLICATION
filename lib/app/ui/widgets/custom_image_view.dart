// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lottie/lottie.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:shimmer/shimmer.dart';

class CustomImageView extends StatelessWidget {
  ///[imagePath] is required parameter for showing image

  final String? imagePath;
  final double? height;
  final double? width;
  final Color? color;
  final BoxFit? fit;
  final Alignment? alignment;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? radius;
  final BoxBorder? border;
  final BlendMode? colorBlendMode;
  final Widget? errorWidget;
  final Widget? placeholder;

  const CustomImageView({
    super.key,
    this.imagePath,
    this.height,
    this.width,
    this.color,
    this.fit,
    this.alignment,
    this.onTap,
    this.radius,
    this.margin,
    this.border,
    this.colorBlendMode,
    this.errorWidget,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return alignment != null
        ? Align(alignment: alignment!, child: _buildWidget())
        : _buildWidget();
  }

  Widget _buildWidget() {
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: _buildCircleImage(),
        ),
      ),
    );
  }

  Widget _buildCircleImage() {
    if (radius != null) {
      return ClipRRect(
        borderRadius: radius ?? BorderRadius.zero,
        child: _buildImageWithBorder(),
      );
    } else {
      return _buildImageWithBorder();
    }
  }

  Widget _buildImageWithBorder() {
    if (border != null) {
      return Container(
        decoration: BoxDecoration(border: border, borderRadius: radius),
        child: _buildImageView(),
      );
    } else {
      return _buildImageView();
    }
  }

  Widget _buildImageView() {
    if (imagePath != null && imagePath!.trim().isNotEmpty) {
      final path = imagePath!.trim();
      switch (path.imageType) {
        case ImageType.svg:
          return SizedBox(
            height: height,
            width: width,
            child: SvgPicture.asset(
              path,
              height: height,
              width: width,
              fit: fit ?? BoxFit.contain,
              colorFilter: color != null
                  ? ColorFilter.mode(color!, colorBlendMode ?? BlendMode.srcIn)
                  : null,
              placeholderBuilder: (context) =>
                  SizedBox(height: height, width: width),
            ),
          );
        case ImageType.file:
          return Image.file(
            File(path),
            height: height,
            width: width,
            fit: fit ?? BoxFit.cover,
            color: color,
            errorBuilder: (context, error, stackTrace) =>
                errorWidget ??
                Container(
                  height: height,
                  width: width,
                  color: Colors.grey.shade100,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey.shade400,
                    size: 24,
                  ),
                ),
          );
        case ImageType.network:
          return Builder(
            builder: (context) => _buildNetworkImage(
              path,
              MediaQuery.devicePixelRatioOf(context),
            ),
          );
        case ImageType.lottie:
          return Lottie.asset(
            path,
            height: height,
            width: width,
            fit: fit ?? BoxFit.cover,
          );
        case ImageType.png:
        default:
          return Image.asset(
            path,
            height: height,
            width: width,
            fit: fit ?? BoxFit.cover,
            color: color,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) =>
                errorWidget ??
                Container(
                  height: height,
                  width: width,
                  color: Colors.grey.shade100,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey.shade400,
                    size: 24,
                  ),
                ),
          );
      }
    }
    return const SizedBox.shrink();
  }

  /// Width to decode network images at: twice the larger displayed side, so
  /// BoxFit.cover stays sharp for portrait and landscape photos.
  int? _decodeWidth(double devicePixelRatio) {
    double side = 0;
    final w = width;
    final h = height;
    if (w != null && w.isFinite && w > side) side = w;
    if (h != null && h.isFinite && h > side) side = h;
    if (side <= 0) return null;
    return (side * devicePixelRatio * 2).round().clamp(64, 2048).toInt();
  }

  Widget _buildNetworkImage(String path, double devicePixelRatio) {
    return CachedNetworkImage(
      height: height,
      width: width,
      fit: fit ?? BoxFit.cover,
      imageUrl: path,
      filterQuality: FilterQuality.medium,
      // Decode near the shown size. A 3000 px photo shown as a 48 px
      // avatar used to be decoded at full size (tens of MB each).
      memCacheWidth: _decodeWidth(devicePixelRatio),
      color: color,
      colorBlendMode: color != null
          ? (colorBlendMode ?? BlendMode.srcIn)
          : null,
      repeat: ImageRepeat.noRepeat,
      placeholder: (context, url) =>
          placeholder ??
          Shimmer.fromColors(
            baseColor: Colors.grey.shade200,
            highlightColor: Colors.grey.shade50,
            child: Container(
              height: height,
              width: width ?? double.infinity,
              color: Colors.grey.shade200,
            ),
          ),
      errorWidget: (context, url, error) =>
          errorWidget ??
          Container(
            height: height,
            width: width,
            color: Colors.grey.shade100,
            alignment: Alignment.center,
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.grey.shade400,
              size: 24,
            ),
          ),
    );
  }
}

extension ImageTypeExtension on String {
  ImageType get imageType {
    final clean = trim();
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return ImageType.network;
    } else if (clean.endsWith('.svg')) {
      return ImageType.svg;
    } else if (clean.endsWith('.json')) {
      return ImageType.lottie;
    } else if (clean.startsWith('/data') ||
        clean.startsWith('/storage') ||
        clean.startsWith('file://') ||
        clean.startsWith('content://')) {
      return ImageType.file;
    } else {
      return ImageType.png;
    }
  }
}

enum ImageType { svg, png, network, file, lottie, unknown }
