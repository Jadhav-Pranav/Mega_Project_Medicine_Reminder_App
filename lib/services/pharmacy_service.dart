import 'package:url_launcher/url_launcher.dart';
import '../services/database_service.dart';

class PharmacyService {
  static const String medplusPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.medplus.mobile.android';
  static const String zenoHealthPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.zenohealth.android';

  static Future<bool> launchMedPlusMart() async {
    final Uri uri = Uri.parse(medplusPlayStoreUrl);
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> launchZenoHealth() async {
    final Uri uri = Uri.parse(zenoHealthPlayStoreUrl);
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> sendPharmacyMessage({
    required String pharmacyName,
    required String medicineName,
    required int quantity,
    String? customMessage,
    String? mobileNumber, // Add mobile number parameter
  }) async {
    // This would integrate with messaging apps like WhatsApp
    // For now, we'll create a generic message that can be shared

    final message = _createOrderMessage(
      pharmacyName: pharmacyName,
      medicineName: medicineName,
      quantity: quantity,
      customMessage: customMessage,
    );

    // Use provided mobile number or default
    final phoneNumber =
        mobileNumber?.replaceAll(RegExp(r'[^\d+]'), '') ?? '919876543210';

    final Uri uri = Uri(
      scheme: 'https',
      host: 'wa.me', // WhatsApp
      path: '/$phoneNumber', // Use provided number
      queryParameters: {'text': message},
    );

    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static String _createOrderMessage({
    required String pharmacyName,
    required String medicineName,
    required int quantity,
    String? customMessage,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('Medicine Order Request');
    buffer.writeln('Pharmacy: $pharmacyName');
    buffer.writeln('');
    buffer.writeln('Medicine Details:');
    buffer.writeln('- Medicine Name: $medicineName');
    buffer.writeln('- Quantity: $quantity tablets/strips');
    buffer.writeln('');

    if (customMessage != null && customMessage.isNotEmpty) {
      buffer.writeln('Additional Notes:');
      buffer.writeln(customMessage);
      buffer.writeln('');
    }

    buffer.writeln('Please confirm availability and total cost.');
    buffer.writeln('Thank you!');

    return buffer.toString();
  }

  static Future<void> updateMedicineStockAfterOrder({
    required int medicineId,
    required int addedQuantity,
  }) async {
    try {
      final medicine = await DatabaseService.getMedicineById(medicineId);
      if (medicine != null) {
        final newCount = medicine.tabletCount + addedQuantity;
        await DatabaseService.updateMedicineStock(medicineId, newCount);
      }
    } catch (e) {
      throw Exception('Failed to update medicine stock: $e');
    }
  }

  static List<PharmacyOption> getAvailablePharmacies() {
    return [
      PharmacyOption(
        name: 'MedPlus Mart',
        playStoreUrl: medplusPlayStoreUrl,
        icon: 'assets/icons/medplus.png',
        description: 'Order medicines online with delivery',
      ),
      PharmacyOption(
        name: 'Zeno Health',
        playStoreUrl: zenoHealthPlayStoreUrl,
        icon: 'assets/icons/zeno.png',
        description: 'Healthcare and medicine delivery service',
      ),
    ];
  }
}

class PharmacyOption {
  final String name;
  final String playStoreUrl;
  final String icon;
  final String description;

  PharmacyOption({
    required this.name,
    required this.playStoreUrl,
    required this.icon,
    required this.description,
  });
}
