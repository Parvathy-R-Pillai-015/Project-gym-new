import 'package:gymfit/services/api_service.dart';

class AttendanceService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getAttendanceStats() async {
    try {
      final response = await _apiService.get('/attendance/');
      return response.data;
    } catch (e) {
      print('Error fetching attendance stats: $e');
      rethrow;
    }
  }
}
