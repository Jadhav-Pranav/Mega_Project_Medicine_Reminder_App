import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import 'add_medicine_screen.dart';
import 'medicine_list_screen.dart';
import 'calendar_history_screen.dart';
import 'pharmacy_screen.dart';

enum DoseFilter { today, tomorrow, every }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  List<Medicine> _medicines = [];
  List<Dose> _upcomingDoses = [];
  DoseFilter _selectedFilter = DoseFilter.today;

  final List<Widget> _screens = [
    const MedicineListScreen(),
    const CalendarHistoryScreen(),
    const PharmacyScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData(); // Refresh data when app resumes
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when screen becomes visible again
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final medicines = await DatabaseService.getAllMedicines();
      List<Dose> upcomingDoses;

      // Get doses based on selected filter
      switch (_selectedFilter) {
        case DoseFilter.today:
          upcomingDoses = await DatabaseService.getTodayDoses();
          break;
        case DoseFilter.tomorrow:
          upcomingDoses = await DatabaseService.getTomorrowDoses();
          break;
        case DoseFilter.every:
          upcomingDoses = await DatabaseService.getAllPendingDoses();
          break;
      }

      // Filter only active medicines and their doses
      final activeMedicines = medicines.where((m) => m.isActive).toList();
      final activeMedicineIds = activeMedicines.map((m) => m.id).toSet();
      final activeUpcomingDoses = upcomingDoses
          .where((d) => activeMedicineIds.contains(d.medicineId))
          .toList();

      setState(() {
        _medicines = activeMedicines;
        _upcomingDoses = activeUpcomingDoses;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Medicine Reminder',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _currentIndex == 0
            ? _buildHomeContent()
            : _screens[_currentIndex - 1],
      ),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddMedicineScreen(),
                  ),
                );
                if (result == true) {
                  _loadData(); // Refresh data when medicine is added
                }
              },
              backgroundColor: Colors.blue[600],
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          // Refresh data when switching tabs
          _loadData();
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue[600],
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.white,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: 'Medicines',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_pharmacy),
            label: 'Pharmacy',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 20),
            _buildQuickStats(),
            const SizedBox(height: 20),
            _buildUpcomingDoses(),
            const SizedBox(height: 20),
            _buildLowStockAlerts(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[400]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MediMate',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Stay on track with your medications',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    final displayedDosesCount = _upcomingDoses.length > 5
        ? 5
        : _upcomingDoses.length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Medicines',
            _medicines.length.toString(),
            Icons.medication,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Upcoming Doses',
            displayedDosesCount.toString(),
            Icons.alarm,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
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
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingDoses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Upcoming Doses',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                child: DropdownButton<DoseFilter>(
                  value: _selectedFilter,
                  onChanged: (DoseFilter? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedFilter = newValue;
                      });
                      _loadData(); // Reload data with new filter
                    }
                  },
                  items: DoseFilter.values.map((DoseFilter filter) {
                    String text;
                    switch (filter) {
                      case DoseFilter.today:
                        text = "Today's";
                        break;
                      case DoseFilter.tomorrow:
                        text = "Tomorrow's";
                        break;
                      case DoseFilter.every:
                        text = "Every";
                        break;
                    }
                    return DropdownMenuItem<DoseFilter>(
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
                  icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                  style: GoogleFonts.poppins(color: Colors.grey[700]),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_upcomingDoses.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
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
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.alarm_off, color: Colors.grey[400], size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'No upcoming doses',
                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _upcomingDoses.length > 5 ? 5 : _upcomingDoses.length,
            itemBuilder: (context, index) {
              final dose = _upcomingDoses[index];
              return FutureBuilder<Medicine?>(
                future: DatabaseService.getMedicineById(dose.medicineId),
                builder: (context, snapshot) {
                  final medicine = snapshot.data;
                  if (medicine == null) return const SizedBox.shrink();

                  return _buildDoseCard(medicine, dose);
                },
              );
            },
          ),
        if (_upcomingDoses.length > 5)
          TextButton(
            onPressed: () {
              setState(() => _currentIndex = 1);
            },
            child: Text('View all doses'),
          ),
      ],
    );
  }

  Widget _buildDoseCard(Medicine medicine, Dose dose) {
    final now = DateTime.now();
    final difference = dose.scheduledTime.difference(now);
    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.medication, color: Colors.blue[600]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                Text(
                  'In ${hours}h ${minutes}m',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${dose.scheduledTime.hour.toString().padLeft(2, '0')}:${dose.scheduledTime.minute.toString().padLeft(2, '0')}',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: Colors.blue[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockAlerts() {
    final lowStockMedicines = _medicines
        .where((m) => m.tabletCount <= 5)
        .toList();

    if (lowStockMedicines.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Low Stock Alert',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.red[600],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.warning, color: Colors.red[600], size: 32),
                  IconButton(
                    onPressed: () {
                      // Navigate to pharmacy tab
                      setState(() {
                        _currentIndex = 3; // Pharmacy tab index
                      });
                    },
                    icon: Icon(Icons.close, color: Colors.red[600]),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Some medicines are running low',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.red[800],
                ),
              ),
              const SizedBox(height: 8),
              ...lowStockMedicines.map(
                (medicine) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(medicine.name),
                      Text(
                        '${medicine.tabletCount} tablets',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Colors.red[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to pharmacy tab
                    setState(() {
                      _currentIndex = 3; // Pharmacy tab index
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    'Order Medicines',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
