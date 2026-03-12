import 'package:flutter/foundation.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';

class MedicineProvider extends ChangeNotifier {
  List<Medicine> _medicines = [];
  bool _isLoading = false;
  
  List<Medicine> get medicines => _medicines;
  bool get isLoading => _isLoading;
  
  Future<void> loadMedicines() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _medicines = await DatabaseService.getAllMedicines();
    } catch (e) {
      debugPrint('Error loading medicines: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addMedicine(Medicine medicine) async {
    try {
      await DatabaseService.insertMedicine(medicine);
      await loadMedicines();
    } catch (e) {
      debugPrint('Error adding medicine: $e');
    }
  }
  
  Future<void> updateMedicine(Medicine medicine) async {
    try {
      await DatabaseService.updateMedicine(medicine);
      await loadMedicines();
    } catch (e) {
      debugPrint('Error updating medicine: $e');
    }
  }
  
  Future<void> deleteMedicine(int medicineId) async {
    try {
      await DatabaseService.deleteMedicine(medicineId);
      await loadMedicines();
    } catch (e) {
      debugPrint('Error deleting medicine: $e');
    }
  }
  
  Future<void> refreshMedicines() async {
    await loadMedicines();
  }
  
  int getLowStockCount() {
    return _medicines.where((m) => m.tabletCount <= m.tabletThreshold).length;
  }
  
  List<Medicine> getLowStockMedicines() {
    return _medicines.where((m) => m.tabletCount <= m.tabletThreshold).toList();
  }
}
