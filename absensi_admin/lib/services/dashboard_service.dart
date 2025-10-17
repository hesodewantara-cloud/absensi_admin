import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final totalUsers = await _getTotalTeachers();
      final totalRooms = await _getTotalRooms();
      final todayAttendance = await _getTodayAttendanceCount();
      final pendingLeaves = await _getPendingSickLeavesCount();
      final weeklyAttendance = await _getWeeklyAttendanceData();

      return {
        'totalUsers': totalUsers,
        'totalRooms': totalRooms,
        'todayAttendance': todayAttendance,
        'pendingLeaves': pendingLeaves,
        'weeklyAttendance': weeklyAttendance,
      };
    } catch (e) {
      throw 'Failed to load dashboard data: ${e.toString()}';
    }
  }

  Future<int> _getTotalTeachers() async {
    final response = await _supabase
        .from('users')
        .select('id')
        .eq('role', 'teacher')
        .count();
    return response.count;
  }

  Future<int> _getTotalRooms() async {
    final response = await _supabase
        .from('rooms')
        .select('id')
        .count();
    return response.count;
  }

  Future<int> _getTodayAttendanceCount() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final response = await _supabase
        .from('attendance')
        .select('id')
        .gte('timestamp', startOfDay.toIso8601String())
        .lte('timestamp', endOfDay.toIso8601String())
        .count();

    return response.count;
  }

  Future<int> _getPendingSickLeavesCount() async {
    final response = await _supabase
        .from('sick_leaves')
        .select('id')
        .eq('status', 'Menunggu')
        .count();
    return response.count;
  }

  Future<Map<int, int>> _getWeeklyAttendanceData() async {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 6));
    final startDate = DateTime(sevenDaysAgo.year, sevenDaysAgo.month, sevenDaysAgo.day);

    final response = await _supabase
        .from('attendance')
        .select('timestamp')
        .gte('timestamp', startDate.toIso8601String());

    final Map<int, int> dailyCounts = { for (var i = 0; i < 7; i++) now.subtract(Duration(days: i)).weekday : 0 };

    for (var record in response) {
      final timestamp = DateTime.parse(record['timestamp'] as String);
      final day = timestamp.weekday;
      dailyCounts[day] = (dailyCounts[day] ?? 0) + 1;
    }

    return dailyCounts;
  }
}