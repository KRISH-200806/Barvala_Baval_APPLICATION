import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class MapLauncher {
  MapLauncher._();

  /// Formats the geo URI for Android
  static Uri buildGeoUri(String address) {
    final encoded = Uri.encodeComponent(address.trim());
    return Uri.parse('geo:0,0?q=$encoded');
  }

  /// Formats the iOS Google Maps app URI
  static Uri buildGoogleMapsIosUri(String address) {
    final encoded = Uri.encodeComponent(address.trim());
    return Uri.parse('comgooglemaps://?q=$encoded');
  }

  /// Formats the Apple Maps URI
  static Uri buildAppleMapsUri(String address) {
    final encoded = Uri.encodeComponent(address.trim());
    return Uri.parse('maps://?q=$encoded');
  }

  /// Formats the web fallback URI
  static Uri buildWebMapsUri(String address) {
    final encoded = Uri.encodeComponent(address.trim());
    return Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );
  }

  /// Launches Google Maps application directly with address query
  static Future<bool> launchMap(String address) async {
    final query = address.trim();
    if (query.isEmpty) return false;

    // 1. Android: Use native geo: scheme to directly trigger Google Maps app
    if (!kIsWeb && Platform.isAndroid) {
      final geoUri = buildGeoUri(query);
      try {
        if (await canLaunchUrl(geoUri)) {
          final launched = await launchUrl(
            geoUri,
            mode: LaunchMode.externalNonBrowserApplication,
          );
          if (launched) return true;
        }
      } catch (_) {}

      try {
        if (await canLaunchUrl(geoUri)) {
          final launched = await launchUrl(
            geoUri,
            mode: LaunchMode.externalApplication,
          );
          if (launched) return true;
        }
      } catch (_) {}

      // Fallback to google.navigation intent
      final navUri = Uri.parse(
        'google.navigation:q=${Uri.encodeComponent(query)}',
      );
      try {
        if (await canLaunchUrl(navUri)) {
          final launched = await launchUrl(
            navUri,
            mode: LaunchMode.externalNonBrowserApplication,
          );
          if (launched) return true;
        }
      } catch (_) {}
    }

    // 2. iOS: Try Google Maps app first, then Apple Maps
    if (!kIsWeb && Platform.isIOS) {
      final googleMapsIos = buildGoogleMapsIosUri(query);
      try {
        if (await canLaunchUrl(googleMapsIos)) {
          final launched = await launchUrl(
            googleMapsIos,
            mode: LaunchMode.externalNonBrowserApplication,
          );
          if (launched) return true;
        }
      } catch (_) {}

      final appleMaps = buildAppleMapsUri(query);
      try {
        if (await canLaunchUrl(appleMaps)) {
          final launched = await launchUrl(
            appleMaps,
            mode: LaunchMode.externalApplication,
          );
          if (launched) return true;
        }
      } catch (_) {}
    }

    // 3. Web or Fallback: Launch Google Maps URL in external browser/app
    final webUri = buildWebMapsUri(query);
    try {
      if (await canLaunchUrl(webUri)) {
        return await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    try {
      return await launchUrl(webUri, mode: LaunchMode.platformDefault);
    } catch (e) {
      Get.log("❌ Could not launch Map for address: $query, error: $e");
      return false;
    }
  }
}
