import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../alarms/alarm_service.dart';

class EditMedicineScreen extends StatefulWidget {
  final Medicine medicine;

  const EditMedicineScreen({super.key, required this.medicine});

  @override
  State<EditMedicineScreen> createState() => _EditMedicineScreenState();
}

class _EditMedicineScreenState extends State<EditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _tabletCountController;
  late final TextEditingController _dosesPerDayController;

  List<TimeOfDay> _doseTimes = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medicine.name);
    _tabletCountController = TextEditingController(
      text: widget.medicine.tabletCount.toString(),
    );
    _dosesPerDayController = TextEditingController(
      text: widget.medicine.dosesPerDay.toString(),
    );
    _doseTimes = List.from(widget.medicine.doseTimes);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tabletCountController.dispose();
    _dosesPerDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Edit Medicine',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveMedicine,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    'Save',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[600],
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameField(),
              const SizedBox(height: 16),
              _buildTabletCountField(),
              const SizedBox(height: 16),
              _buildDosesPerDayField(),
              const SizedBox(height: 24),
              _buildDoseTimesSection(),
              const SizedBox(height: 32),
              _buildSaveButton(),
            ],
          ),
        ),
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
          labelText: 'Tablet Count',
          hintText: 'Enter number of tablets',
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
          if (doses != null) {
            _adjustDoseTimes(doses);
          }
        },
      ),
    );
  }

  Widget _buildDoseTimesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dose Times',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        ..._doseTimes.asMap().entries.map((entry) {
          final index = entry.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildDoseTimeItem(index),
          );
        }),
        if (_doseTimes.length < 10)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: _addDoseTime,
              icon: const Icon(Icons.add),
              label: const Text('Add Dose Time'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.blue[600]!),
                foregroundColor: Colors.blue[600],
              ),
            ),
          ),
      ],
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
          Icon(Icons.access_time, color: Colors.blue[600], size: 20),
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
            onPressed: () => _selectTime(index),
            icon: Icon(Icons.edit, color: Colors.blue[600]),
          ),
          if (_doseTimes.length > 1)
            IconButton(
              onPressed: () => _removeDoseTime(index),
              icon: Icon(Icons.delete, color: Colors.red[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveMedicine,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Update Medicine',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  void _adjustDoseTimes(int newDosesPerDay) {
    setState(() {
      while (_doseTimes.length < newDosesPerDay) {
        _doseTimes.add(TimeOfDay(hour: 9 + _doseTimes.length * 4, minute: 0));
      }
      while (_doseTimes.length > newDosesPerDay) {
        _doseTimes.removeLast();
      }
    });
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
    if (_doseTimes.length < 10) {
      setState(() {
        _doseTimes.add(TimeOfDay(hour: 9 + _doseTimes.length * 4, minute: 0));
        _dosesPerDayController.text = _doseTimes.length.toString();
      });
    }
  }

  void _removeDoseTime(int index) {
    setState(() {
      _doseTimes.removeAt(index);
      _dosesPerDayController.text = _doseTimes.length.toString();
    });
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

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
      final updatedMedicine = widget.medicine.copyWith(
        name: _nameController.text.trim(),
        tabletCount: int.parse(_tabletCountController.text),
        dosesPerDay: _doseTimes.length,
        doseTimes: _doseTimes,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateMedicine(updatedMedicine);

      // Regenerate future doses for the updated medicine
      await DatabaseService.generateDosesForMedicine(updatedMedicine);

      // Reschedule alarms with updated medicine
      final alarmService = AlarmService();
      await alarmService.scheduleMedicineAlarms(updatedMedicine);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicine updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating medicine: $e'),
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
