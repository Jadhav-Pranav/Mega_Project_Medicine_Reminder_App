import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../alarms/alarm_service.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _tabletCountController = TextEditingController();
  final _tabletThresholdController = TextEditingController(text: '5');
  final _dosesPerDayController = TextEditingController();

  final List<TimeOfDay> _doseTimes = [TimeOfDay.now()];
  int _dosesPerDay = 1;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _tabletCountController.dispose();
    _tabletThresholdController.dispose();
    _dosesPerDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Add Medicine',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : TextButton(
                  onPressed: _saveMedicine,
                  child: Text(
                    'Save',
                    style: GoogleFonts.poppins(
                      color: Colors.blue[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Medicine Details'),
              const SizedBox(height: 16),
              _buildNameField(),
              const SizedBox(height: 16),
              _buildTabletCountField(),
              const SizedBox(height: 16),
              _buildTabletThresholdField(),
              const SizedBox(height: 16),
              _buildDosesPerDayField(),
              const SizedBox(height: 24),

              _buildSectionTitle('Dose Times'),
              const SizedBox(height: 16),
              _buildDoseTimesList(),
              const SizedBox(height: 16),
              _buildAddDoseTimeButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildNameField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _nameController,
        decoration: InputDecoration(
          labelText: 'Medicine Name',
          hintText: 'Enter medicine name',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter medicine name';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildTabletCountField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _tabletCountController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Number of Tablets',
          hintText: 'Enter total tablets available',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter tablet count';
          }
          final count = int.tryParse(value);
          if (count == null || count <= 0) {
            return 'Please enter a valid number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildTabletThresholdField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _tabletThresholdController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Low Stock Alert Threshold',
          hintText: 'Alert when tablets reach this number',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
          helperText:
              'You will receive an alert when tablet count reaches this number',
          helperStyle: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter threshold value';
          }
          final threshold = int.tryParse(value);
          if (threshold == null || threshold <= 0) {
            return 'Please enter a valid number greater than 0';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDosesPerDayField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _dosesPerDayController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Doses Per Day',
          hintText: 'Enter number of doses per day',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter doses per day';
          }
          final doses = int.tryParse(value);
          if (doses == null || doses <= 0 || doses > 10) {
            return 'Please enter a number between 1 and 10';
          }
          return null;
        },
        onChanged: (value) {
          final doses = int.tryParse(value);
          if (doses != null && doses != _dosesPerDay) {
            setState(() {
              _dosesPerDay = doses;
              _adjustDoseTimes();
            });
          }
        },
      ),
    );
  }

  Widget _buildDoseTimesList() {
    return Column(
      children: List.generate(_doseTimes.length, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildDoseTimeItem(index),
        );
      }),
    );
  }

  Widget _buildDoseTimeItem(int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.access_time, color: Colors.blue[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Dose ${index + 1}: ${_doseTimes[index].format(context)}',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit, color: Colors.blue[600]),
            onPressed: () => _selectTime(index),
          ),
          if (_doseTimes.length > 1)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red[600]),
              onPressed: () => _removeDoseTime(index),
            ),
        ],
      ),
    );
  }

  Widget _buildAddDoseTimeButton() {
    if (_doseTimes.length >= _dosesPerDay) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _addDoseTime,
        icon: const Icon(Icons.add),
        label: Text('Add Dose Time', style: GoogleFonts.poppins()),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: Colors.blue[600]!),
        ),
      ),
    );
  }

  void _adjustDoseTimes() {
    while (_doseTimes.length < _dosesPerDay) {
      _doseTimes.add(TimeOfDay(hour: 9 + _doseTimes.length * 4, minute: 0));
    }
    while (_doseTimes.length > _dosesPerDay) {
      _doseTimes.removeLast();
    }
  }

  Future<void> _selectTime(int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _doseTimes[index],
    );

    if (picked != null && picked != _doseTimes[index]) {
      setState(() {
        _doseTimes[index] = picked;
      });
    }
  }

  void _addDoseTime() {
    if (_doseTimes.length < _dosesPerDay) {
      setState(() {
        _doseTimes.add(TimeOfDay(hour: 9 + _doseTimes.length * 4, minute: 0));
      });
    }
  }

  void _removeDoseTime(int index) {
    setState(() {
      _doseTimes.removeAt(index);
    });
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate dose times
    if (_doseTimes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add at least one dose time'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final medicine = Medicine(
        name: _nameController.text.trim(),
        tabletCount: int.parse(_tabletCountController.text),
        tabletThreshold: int.parse(_tabletThresholdController.text),
        dosesPerDay: _doseTimes.length, // Use actual dose times count
        doseTimes: _doseTimes,
        createdAt: DateTime.now(),
        isActive: true, // Ensure medicine is active
      );

      // Insert into database first
      await DatabaseService.insertMedicine(medicine);

      // Get the medicine with ID from database
      final savedMedicines = await DatabaseService.getAllMedicines();
      final savedMedicine = savedMedicines.firstWhere(
        (m) =>
            m.name == medicine.name &&
            m.createdAt.difference(medicine.createdAt).inSeconds < 5,
      );

      // Schedule alarms for the new medicine
      final alarmService = AlarmService();
      await alarmService.scheduleMedicineAlarms(savedMedicine);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicine added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving medicine: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
