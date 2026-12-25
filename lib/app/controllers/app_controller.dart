import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:injectable/injectable.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

@lazySingleton
class AppController extends GetxController {
  bool _hasNavigated = false;

  Future<void> onSplash([BuildContext? context]) async {
    if (_hasNavigated) return;

    // Start precaching assets in parallel (non-blocking)
    if (context != null) {
      unawaited(_preCacheAssets(context).catchError((e, stack) {
        if (kDebugMode) {
          print("Error precaching assets: $e");
        }
      }));
    }

    try {
      final bool isLoggedIn = getIt.isRegistered<SharedPreferences>()
          ? (getIt<SharedPreferences>().isLoggedIn)
          : false;

      if (isLoggedIn) {
        // Pre-fetch home data in background so home screen is instant
        unawaited(_preFetchHomeData().catchError((e) {
          if (kDebugMode) {
            print("Background home prefetch: $e");
          }
        }));
      }

      // Smooth display duration for animated gradient loading line
      await Future.delayed(const Duration(milliseconds: 1800));

      if (!_hasNavigated) {
        _hasNavigated = true;
        if (isLoggedIn) {
          Get.offAllNamed(AppRoutes.navigationMenu);
        } else {
          Get.offAllNamed(AppRoutes.signIn);
        }
      }
    } catch (e, stack) {
      if (kDebugMode) {
        print("Splash navigation fallback: $e\n$stack");
      }
      if (!_hasNavigated) {
        _hasNavigated = true;
        Get.offAllNamed(AppRoutes.signIn);
      }
    }
  }

  Future<void> _preFetchHomeData() async {
    try {
      if (!getIt.isRegistered<HomeController>()) return;
      final homeController = getIt<HomeController>();
      
      // 1. Check App Version FIRST
      await homeController.checkAppVersion().catchError((e) {
        if (kDebugMode) print("App version check error: $e");
      });

      // 2. Then prefetch other home data
      await Future.wait([
        Future<void>.sync(() => homeController.profileCompleteApi()).catchError((e) {
          if (kDebugMode) print("Splash profileCompleteApi error: $e");
        }),
        Future<void>.sync(() => homeController.userProfileApi(showSnackbarOnError: false)).catchError((e) {
          if (kDebugMode) print("Splash userProfileApi error: $e");
        }),
        Future<void>.sync(() => homeController.businessViewApi()).catchError((e) {
          if (kDebugMode) print("Splash businessViewApi error: $e");
        }),
        Future<void>.sync(() => homeController.memberApi()).catchError((e) {
          if (kDebugMode) print("Splash memberApi error: $e");
        }),
        Future<void>.sync(() => homeController.registerVillageApi()).catchError((e) {
          if (kDebugMode) print("Splash registerVillageApi error: $e");
        }),
      ]).timeout(
        const Duration(milliseconds: 3000),
        onTimeout: () => [],
      );
    } catch (e) {
      if (kDebugMode) {
        print("Home data prefetch safe fallback: $e");
      }
    }
  }

  Future<void> _preCacheAssets(BuildContext context) async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets();

      // Only precache assets belonging to the app, not package assets
      final localAssets = assets.where(
        (element) => element.startsWith('assets/'),
      );

      final listOfPng = localAssets
          .where((element) => element.endsWith('.png'))
          .map(
            (e) => precacheImage(AssetImage(e), context, onError: _onError)
                .catchError((err, stack) {
                  if (kDebugMode) {
                    print("Failed to precache PNG asset $e: $err");
                  }
                }),
          );

      final listOfSvg = localAssets
          .where((element) => element.endsWith('.svg'))
          .map((e) {
            final loader = SvgAssetLoader(e);
            return loader
                .loadBytes(context)
                .then((_) {
                  if (context.mounted) {
                    loader.cacheKey(context);
                  }
                })
                .catchError((err, stack) {
                  if (kDebugMode) {
                    print("Failed to precache SVG asset $e: $err");
                  }
                });
          });

      await Future.wait([...listOfPng, ...listOfSvg]);
    } catch (e, stack) {
      if (kDebugMode) {
        print("Failed to load and precache assets: $e\n$stack");
      }
    }
  }

  void _onError(Object exception, StackTrace? stackTrace) {
    if (kDebugMode) {
      exception.logWithName('precacheImageError');
    }
  }
}
