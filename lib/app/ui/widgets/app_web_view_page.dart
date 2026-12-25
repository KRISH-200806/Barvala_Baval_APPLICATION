import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';
import 'package:baravala_baval/app/utils/themes/button_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Shared WebView page that renders natively on mobile when a
/// [WebViewPlatform] is registered and falls back cleanly on Web/unsupported
/// platforms instead of throwing a [WebViewPlatform.instance] assertion.
class AppWebViewPage extends StatefulWidget {
  const AppWebViewPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final String title;
  final String subtitle;
  final String url;

  @override
  State<AppWebViewPage> createState() => _AppWebViewPageState();
}

class _AppWebViewPageState extends State<AppWebViewPage> {
  WebViewController? _controller;
  bool _isLoading = true;
  int _loadingProgress = 0;
  Uri? _parsedUri;

  @override
  void initState() {
    super.initState();
    _parsedUri = _parseHttpUri(widget.url);
    _initWebViewIfSupported();
  }

  Uri? _parseHttpUri(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    return uri;
  }

  void _initWebViewIfSupported() {
    final uri = _parsedUri;
    if (kIsWeb || WebViewPlatform.instance == null || uri == null) {
      _isLoading = false;
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                _loadingProgress = progress;
              });
            }
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
              });
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            Get.log('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(uri);
  }

  Future<void> _openInBrowser(Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
      if (!launched && mounted) {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: AppStrings.T.lbl_page_unavailable,
        );
      }
    } catch (e) {
      Get.log('External browser launch error: $e');
      if (mounted) {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: AppStrings.T.lbl_page_unavailable,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = theme.customColors;
    final bgColor = customColors.bgColor ?? theme.scaffoldBackgroundColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: StatusBarStyle.getSystemUiOverlayStyle(
        isDark: theme.brightness == Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: _buildAppBar(context),
        body: _controller != null
            ? Stack(
                children: [
                  WebViewWidget(controller: _controller!),
                  if (_isLoading)
                    LinearProgressIndicator(
                      value: _loadingProgress / 100,
                      backgroundColor:
                          customColors.greyBg ?? const Color(0xFFF8FAFC),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        customColors.primaryColor ?? const Color(0xFF0646A8),
                      ),
                    ),
                ],
              )
            : _buildFallbackBody(context),
      ),
    );
  }

  Widget _buildFallbackBody(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = theme.customColors;
    final uri = _parsedUri;
    final primary = customColors.primaryColor ?? const Color(0xFF0646A8);
    final titleColor = customColors.black ?? const Color(0xFF202938);
    final subtitleColor =
        customColors.greyTextColor ?? const Color(0xFF64748B);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: customColors.greyContainerBg ?? Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: customColors.greyBorder ?? const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    uri != null
                        ? Icons.open_in_browser_rounded
                        : Icons.info_outline_rounded,
                    color: primary,
                    size: 28.sp,
                  ),
                ),
                Gap(16.h),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Gap(8.h),
                Text(
                  uri != null
                      ? AppStrings.T.lbl_open_external_hint
                      : AppStrings.T.lbl_page_unavailable,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 14.sp,
                    height: 1.4,
                  ),
                ),
                if (uri != null) ...[
                  Gap(20.h),
                  CustomElevatedButton(
                    text: AppStrings.T.lbl_open_in_browser,
                    buttonStyle: ButtonThemeHelper.primaryButtonStyleR(context),
                    buttonTextStyle: theme.textTheme.labelSmall?.copyWith(
                      color: customColors.white ?? Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    onPressed: () => _openInBrowser(uri),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = theme.customColors;
    final titleColor = customColors.black ?? const Color(0xFF202938);
    final subtitleColor =
        customColors.greyTextColor ?? const Color(0xFF64748B);

    return AppBar(
      backgroundColor: customColors.bgColor ?? Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: StatusBarStyle.getSystemUiOverlayStyle(
        isDark: theme.brightness == Brightness.dark,
      ),
      automaticallyImplyLeading: false,
      toolbarHeight: 70.h,
      titleSpacing: 20.w,
      title: Row(
        children: [
          if (Navigator.canPop(context)) ...[
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                if (Get.isRegistered<NavigationService>()) {
                  NavigationService.to.back();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.w, top: 4.h, bottom: 4.h),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 25.sp,
                  color: titleColor,
                ),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Text(
                  widget.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
