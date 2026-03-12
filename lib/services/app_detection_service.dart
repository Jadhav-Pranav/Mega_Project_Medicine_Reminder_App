import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class AppDetectionService {
  static const String _medplusMartScheme = 'medplusmart';
  static const String _zenoHealthScheme = 'zenohealth';
  static const String _pharmEasyScheme = 'pharmeasy';

  // App package names for Play Store
  static const String _medplusMartPackage = 'com.medplusmart.app';
  static const String _zenoHealthPackage = 'com.zenohealth.app';
  static const String _pharmEasyPackage = 'com.pharmeasy.app';

  static Future<bool> isAppInstalled(String packageName) async {
    try {
      // This is a simplified check - in production, you'd use
      // package_info_plus or other methods to detect installed apps
      // For now, we'll use url_launcher which can detect apps
      final uri = Uri.parse('$packageName://test');
      return await canLaunchUrl(uri);
    } catch (e) {
      debugPrint('Error checking app installation: $e');
      return false;
    }
  }

  static Future<void> launchPharmacyApp(String pharmacyName) async {
    String scheme;
    String packageName;
    String webUrl;

    switch (pharmacyName.toLowerCase()) {
      case 'medplus mart':
        scheme = _medplusMartScheme;
        packageName = _medplusMartPackage;
        webUrl = 'https://www.medplusmart.com';
        break;
      case 'zeno health':
        scheme = _zenoHealthScheme;
        packageName = _zenoHealthPackage;
        webUrl = 'https://www.zenohealth.com';
        break;
      case 'pharmeasy':
        scheme = _pharmEasyScheme;
        packageName = _pharmEasyPackage;
        webUrl = 'https://www.pharmeasy.in';
        break;
      default:
        // Default to web browser
        await _launchWeb(
          'https://www.google.com/search?q=pharmacy+$pharmacyName',
        );
        return;
    }

    // Try to launch app first
    final appUri = Uri.parse('$scheme://home');
    try {
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalApplication);
        debugPrint('Launched $pharmacyName app');
        return;
      }
    } catch (e) {
      debugPrint('Could not launch $pharmacyName app: $e');
    }

    // Fallback to Play Store
    final playStoreUri = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    try {
      if (await canLaunchUrl(playStoreUri)) {
        await launchUrl(playStoreUri, mode: LaunchMode.externalApplication);
        debugPrint('Opened Play Store for $pharmacyName');
        return;
      }
    } catch (e) {
      debugPrint('Could not open Play Store: $e');
    }

    // Final fallback to website
    await _launchWeb(webUrl);
  }

  static Future<void> _launchWeb(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      debugPrint('Launched web browser: $url');
    }
  }

  static Future<void> launchMedicineOrder(
    String pharmacyName,
    List<String> medicines,
  ) async {
    String orderUrl;

    switch (pharmacyName.toLowerCase()) {
      case 'medplus mart':
        orderUrl =
            'https://www.medplusmart.com/search?q=${medicines.join('%20')}';
        break;
      case 'zeno health':
        orderUrl =
            'https://www.zenohealth.com/search?q=${medicines.join('%20')}';
        break;
      case 'pharmeasy':
        orderUrl = 'https://www.pharmeasy.in/search?q=${medicines.join('%20')}';
        break;
      default:
        orderUrl =
            'https://www.google.com/search?q=${medicines.join('%20')}+pharmacy';
        break;
    }

    await _launchWeb(orderUrl);
  }
}
