import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';

enum CalendarFilter { today, week, month, all }

class CalendarHistoryScreen extends StatefulWidget {
  const CalendarHistoryScreen({super.key});

  @override
  State<CalendarHistoryScreen> createState() => _CalendarHistoryScreenState();
}

class _CalendarHistoryScreenState extends State<CalendarHistoryScreen> {
  DateTime _selectedDate = DateTime.now();
  List<DoseHistory> _doseHistory = [];
  bool _isLoading = true;
  CalendarFilter _selectedFilter = CalendarFilter.today;

  @override
  void initState() {
    super.initState();
    _loadDoseHistory();
    _addSampleDataIfNeeded();
  }

  Future<void> _addSampleDataIfNeeded() async {
    try {
      final existingHistory = await DatabaseService.getDoseHistory();

      if (existingHistory.isEmpty) {
        debugPrint('No existing history found, adding sample data...');

        final medicines = await DatabaseService.getAllMedicines();

        if (medicines.isNotEmpty) {
          final now = DateTime.now();

          // Add sample data for today and yesterday
          for (int i = 0; i < 2; i++) {
            final date = now.subtract(Duration(days: i));

            // Morning dose
            final morningDose = DoseHistory(
              medicineId: medicines.first.id!,
              medicineName: medicines.first.name,
              scheduledTime: DateTime(date.year, date.month, date.day, 8, 0),
              actionTime: DateTime(date.year, date.month, date.day, 8, 5),
              status: i == 0 ? DoseStatus.taken : DoseStatus.missed,
            );

            // Afternoon dose
            final afternoonDose = DoseHistory(
              medicineId: medicines.first.id!,
              medicineName: medicines.first.name,
              scheduledTime: DateTime(date.year, date.month, date.day, 14, 0),
              actionTime: DateTime(date.year, date.month, date.day, 14, 5),
              status: DoseStatus.taken,
            );

            // Evening dose
            final eveningDose = DoseHistory(
              medicineId: medicines.first.id!,
              medicineName: medicines.first.name,
              scheduledTime: DateTime(date.year, date.month, date.day, 20, 0),
              actionTime: i == 0
                  ? null
                  : DateTime(date.year, date.month, date.day, 20, 10),
              status: i == 0 ? DoseStatus.pending : DoseStatus.taken,
            );

            await DatabaseService.insertDoseHistory(morningDose);
            await DatabaseService.insertDoseHistory(afternoonDose);
            await DatabaseService.insertDoseHistory(eveningDose);
          }

          debugPrint('Added sample dose history records');
          _loadDoseHistory();
        }
      }
    } catch (e) {
      debugPrint('Error adding sample data: $e');
    }
  }

  Future<void> _loadDoseHistory() async {
    setState(() => _isLoading = true);

    try {
      DateTime? startDate;
      DateTime? endDate;

      switch (_selectedFilter) {
        case CalendarFilter.today:
          startDate = DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
          );
          endDate = startDate.add(const Duration(days: 1));
          break;
        case CalendarFilter.week:
          startDate = _selectedDate.subtract(
            Duration(days: _selectedDate.weekday - 1),
          );
          endDate = startDate.add(const Duration(days: 7));
          break;
        case CalendarFilter.month:
          startDate = DateTime(_selectedDate.year, _selectedDate.month, 1);
          endDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
          break;
        case CalendarFilter.all:
          startDate = null;
          endDate = null;
          break;
      }

      final history = await DatabaseService.getDoseHistory(
        startDate: startDate,
        endDate: endDate,
      );

      setState(() {
        _doseHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading dose history: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        title: Text(
          'Calendar',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildCalendarHeader(),
          _buildCalendarGrid(),
          const SizedBox(height: 20),
          _buildDoseList(),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = DateTime(
                  _selectedDate.year,
                  _selectedDate.month - 1,
                );
              });
              _loadDoseHistory();
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.chevron_left, color: Colors.black),
            ),
          ),
          Text(
            DateFormat('MMMM yyyy').format(_selectedDate),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = DateTime(
                  _selectedDate.year,
                  _selectedDate.month + 1,
                );
              });
              _loadDoseHistory();
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.chevron_right, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildWeekdayHeaders(),
          const SizedBox(height: 10),
          _buildCalendarDays(),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: weekdays.map((day) {
        return Text(
          day,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarDays() {
    final firstDayOfMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      1,
    );
    final startDate = firstDayOfMonth.subtract(
      Duration(days: firstDayOfMonth.weekday - 1),
    );

    final days = <DateTime>[];
    for (int i = 0; i < 42; i++) {
      days.add(startDate.add(Duration(days: i)));
    }

    return Column(
      children: List.generate(6, (weekIndex) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (dayIndex) {
              final date = days[weekIndex * 7 + dayIndex];
              final isCurrentMonth = date.month == _selectedDate.month;
              final isSelected = isSameDay(date, _selectedDate);
              final isToday = isSameDay(date, DateTime.now());

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = date;
                  });
                  _loadDoseHistory();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF4A90E2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: isToday && !isSelected
                        ? Border.all(color: const Color(0xFF4A90E2), width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '${date.day}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : isCurrentMonth
                            ? Colors.black
                            : Colors.grey[400],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildDoseList() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dose History',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<CalendarFilter>(
                      value: _selectedFilter,
                      onChanged: (CalendarFilter? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedFilter = newValue;
                          });
                          _loadDoseHistory();
                        }
                      },
                      items: CalendarFilter.values.map((CalendarFilter filter) {
                        String text;
                        switch (filter) {
                          case CalendarFilter.today:
                            text = "Today";
                            break;
                          case CalendarFilter.week:
                            text = "This Week";
                            break;
                          case CalendarFilter.month:
                            text = "This Month";
                            break;
                          case CalendarFilter.all:
                            text = "All";
                            break;
                        }
                        return DropdownMenuItem<CalendarFilter>(
                          value: filter,
                          child: Text(
                            text,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[700],
                            ),
                          ),
                        );
                      }).toList(),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Colors.grey[600],
                      ),
                      style: GoogleFonts.poppins(color: Colors.grey[700]),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _doseHistory.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: _doseHistory.length,
                      itemBuilder: (context, index) {
                        return _buildDoseCard(_doseHistory[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF4A90E2).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.medication,
              size: 40,
              color: const Color(0xFF4A90E2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No medicine\ntaken today',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoseCard(DoseHistory dose) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (dose.status) {
      case DoseStatus.taken:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'Taken';
        break;
      case DoseStatus.missed:
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = 'Missed';
        break;
      case DoseStatus.skipped:
        statusColor = Colors.orange;
        statusIcon = Icons.remove_circle;
        statusText = 'Skipped';
        break;
      case DoseStatus.snoozed:
        statusColor = Colors.blue;
        statusIcon = Icons.snooze;
        statusText = 'Snoozed';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.schedule;
        statusText = 'Pending';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dose.medicineName,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('h:mm a').format(dose.scheduledTime),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
