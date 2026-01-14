import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gymfit/config/theme_config.dart';
import 'package:gymfit/providers/auth_provider.dart';
import 'package:gymfit/services/api_service.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  final ApiService _apiService = ApiService();
  String _selectedFilter = 'all';
  bool _isLoading = true;
  Map<String, dynamic>? _attendanceData;
  Map<String, dynamic>? _statsData;
  bool _hasRequestedToday = false;
  String? _todayRequestStatus;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load attendance history
      final history = await _apiService.get('/progress/attendance/history/?filter=$_selectedFilter');
      
      // Load stats
      final stats = await _apiService.get('/attendance/');
      
      // Check if requested today
      final today = DateTime.now().toIso8601String().split('T')[0];
      final requests = await _apiService.get('/progress/attendance-requests/');
      final todayRequest = (requests.data as List).firstWhere(
        (r) => r['date'] == today,
        orElse: () => null,
      );
      
      setState(() {
        _attendanceData = history.data;
        _statsData = stats.data;
        _hasRequestedToday = todayRequest != null;
        _todayRequestStatus = todayRequest?['status'];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading attendance: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _requestAttendance() async {
    try {
      await _apiService.post('/progress/attendance-requests/request_today/');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Attendance request sent to trainer!'),
          backgroundColor: Colors.green,
        ),
      );
      
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final records = _attendanceData?['records'] as List? ?? [];
    final summary = _attendanceData?['summary'] ?? {};
    final targetDays = _statsData?['target_days'] ?? 90;
    final completedDays = _statsData?['workout_days_completed'] ?? 0;
    final percentage = _statsData?['attendance_percentage'] ?? 0.0;
    final joiningDate = DateTime.now().subtract(const Duration(days: 10)); // Approximate
    final targetDate = joiningDate.add(Duration(days: targetDays));
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header with stats
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [ThemeConfig.primaryColor, ThemeConfig.primaryColor.withOpacity(0.8)],
              ),
            ),
            child: Column(
              children: [
                const Icon(Icons.calendar_month, size: 48, color: Colors.white),
                const SizedBox(height: 12),
                const Text(
                  'Your Attendance Record',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn('$completedDays', 'Days Present'),
                    _buildStatColumn('${summary['total_hours'] ?? 0}h ${((summary['total_hours'] ?? 0) * 60 % 60).toInt()}m', 'Total Hours'),
                    _buildStatColumn('$percentage%', 'Rate'),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Target: ${joiningDate.toString().split(' ')[0]} → ${targetDate.toString().split(' ')[0]} ($targetDays days)',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          // Request Attendance Button
          if (!_hasRequestedToday)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: _requestAttendance,
                icon: const Icon(Icons.how_to_reg),
                label: const Text('Request Today\'s Attendance'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.green,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _todayRequestStatus == 'APPROVED' 
                      ? Colors.green.withOpacity(0.1)
                      : _todayRequestStatus == 'REJECTED'
                      ? Colors.red.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _todayRequestStatus == 'APPROVED'
                        ? Colors.green
                        : _todayRequestStatus == 'REJECTED'
                        ? Colors.red
                        : Colors.orange,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _todayRequestStatus == 'APPROVED'
                          ? Icons.check_circle
                          : _todayRequestStatus == 'REJECTED'
                          ? Icons.cancel
                          : Icons.pending,
                      color: _todayRequestStatus == 'APPROVED'
                          ? Colors.green
                          : _todayRequestStatus == 'REJECTED'
                          ? Colors.red
                          : Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _todayRequestStatus == 'APPROVED'
                            ? '✓ Today\'s attendance approved!'
                            : _todayRequestStatus == 'REJECTED'
                            ? '✗ Request rejected by trainer'
                            : '⏳ Waiting for trainer approval...',
                        style: TextStyle(
                          color: _todayRequestStatus == 'APPROVED'
                              ? Colors.green
                              : _todayRequestStatus == 'REJECTED'
                              ? Colors.red
                              : Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All', 'all'),
                  _buildFilterChip('This Week', 'this_week'),
                  _buildFilterChip('This Month', 'this_month'),
                  _buildFilterChip('Last 3 Months', 'last_3_months'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Attendance list
          Expanded(
            child: records.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No attendance records yet',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      final date = DateTime.parse(record['date']);
                      final isToday = date.year == DateTime.now().year &&
                          date.month == DateTime.now().month &&
                          date.day == DateTime.now().day;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: ThemeConfig.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: ThemeConfig.primaryColor,
                                  ),
                                ),
                                Text(
                                  _getMonthName(date.month),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: ThemeConfig.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          title: Text(
                            _getDayName(date.weekday),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (record['check_in_formatted'] != null)
                                Text('⏰ ${record['check_in_formatted']} - ${record['check_out_formatted'] ?? 'In Progress'}'),
                              if (record['duration_formatted'] != null)
                                Text('⏱️ Duration: ${record['duration_formatted']}'),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle, size: 16, color: Colors.green),
                                SizedBox(width: 4),
                                Text('Present', style: TextStyle(color: Colors.green)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = value;
          });
          _loadData();
        },
        selectedColor: ThemeConfig.primaryColor.withOpacity(0.2),
        checkmarkColor: ThemeConfig.primaryColor,
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}
