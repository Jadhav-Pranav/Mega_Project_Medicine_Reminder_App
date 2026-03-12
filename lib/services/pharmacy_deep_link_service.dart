import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/database_service.dart';

class PharmacyDeepLinkService {
  static final PharmacyDeepLinkService _instance =
      PharmacyDeepLinkService._internal();
  factory PharmacyDeepLinkService() => _instance;
  PharmacyDeepLinkService._internal();

  AppLinks? _appLinks;
  StreamSubscription<Uri>? _linksStream;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void initialize() {
    // Handle deep links when app is already running
    try {
      _appLinks = AppLinks();
      _linksStream = _appLinks!.uriLinkStream.listen(
        (Uri uri) {
          if (kDebugMode) {
            print('Deep link received: $uri');
          }
          _handlePharmacyDeepLink(uri);
        },
        onError: (err) {
          if (kDebugMode) {
            print('Deep link stream error: $err');
          }
          // Handle stream errors gracefully
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Failed to initialize deep link stream: $e');
      }
    }

    // Handle deep links when app is launched from cold start
    _handleInitialDeepLink();
  }

  Future<void> _handleInitialDeepLink() async {
    try {
      _appLinks = _appLinks ?? AppLinks();
      final Uri? initialUri = await _appLinks!.getInitialLink();
      if (initialUri != null) {
        if (kDebugMode) {
          print('Initial deep link: $initialUri');
        }
        _handlePharmacyDeepLink(initialUri);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error handling initial deep link: $e');
      }
      // Handle deep link initialization errors silently
    }
  }

  void _handlePharmacyDeepLink(Uri uri) {
    try {
      if (kDebugMode) {
        print('Handling deep link: ${uri.path}');
      }

      switch (uri.path) {
        case '/pharmacy/order':
          _navigateToPharmacyOrder(uri);
          break;
        case '/pharmacy/search':
          _navigateToPharmacySearch(uri);
          break;
        case '/medicine/order':
          _navigateToMedicineOrder(uri);
          break;
        default:
          if (uri.path.contains('/pharmacy') ||
              uri.path.contains('/medicine')) {
            _navigateToPharmacy(uri);
          }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error handling deep link: $e');
      }
      _showError('Failed to process deep link');
    }
  }

  void _navigateToPharmacyOrder(Uri uri) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    // Extract parameters
    final medicineName = uri.queryParameters['medicine'];
    final quantity = uri.queryParameters['quantity'];
    final pharmacy = uri.queryParameters['pharmacy'];

    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/pharmacy',
      (route) => false,
      arguments: {
        'mode': 'order',
        'medicineName': medicineName,
        'quantity': quantity != null ? int.tryParse(quantity) : null,
        'pharmacy': pharmacy,
      },
    );
  }

  void _navigateToPharmacySearch(Uri uri) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final query = uri.queryParameters['q'];

    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/pharmacy',
      (route) => false,
      arguments: {'mode': 'search', 'query': query},
    );
  }

  void _navigateToMedicineOrder(Uri uri) async {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final medicineId = uri.queryParameters['id'];
    if (medicineId == null) {
      _navigateToPharmacy(uri);
      return;
    }

    try {
      final medicine = await DatabaseService.getMedicineById(
        int.parse(medicineId),
      );
      if (medicine != null) {
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/pharmacy',
          (route) => false,
          arguments: {'mode': 'medicine-order', 'medicine': medicine},
        );
      } else {
        _showError('Medicine not found');
        _navigateToPharmacy(uri);
      }
    } catch (e) {
      _showError('Error loading medicine');
      _navigateToPharmacy(uri);
    }
  }

  void _navigateToPharmacy(Uri uri) {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/pharmacy',
      (route) => false,
      arguments: {'mode': 'general'},
    );
  }

  void _showError(String message) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void dispose() {
    _linksStream?.cancel();
    _linksStream = null;
  }
}

// Utility class for generating pharmacy deep links
class PharmacyDeepLinkGenerator {
  static const String baseUrl = 'https://medimate.app';

  static String orderMedicine({
    required String medicineName,
    int? quantity,
    String? pharmacy,
  }) {
    final params = <String, String>{'medicine': medicineName};
    if (quantity != null) params['quantity'] = quantity.toString();
    if (pharmacy != null) params['pharmacy'] = pharmacy;

    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return '$baseUrl/pharmacy/order?$queryString';
  }

  static String orderMedicineById(int medicineId) {
    return '$baseUrl/medicine/order?id=$medicineId';
  }

  static String searchPharmacy(String query) {
    return '$baseUrl/pharmacy/search?q=${Uri.encodeComponent(query)}';
  }

  static String pharmacy() => '$baseUrl/pharmacy';

  // Launch URL in browser (for web fallback)
  static Future<void> launchUrlExternally(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (kDebugMode) {
          print('Could not launch URL: $url');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error launching URL: $e');
      }
    }
  }
}
