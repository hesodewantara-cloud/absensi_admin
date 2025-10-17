import 'package:supabase_flutter/supabase_flutter.dart';

class AttendanceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch attendance records with filtering
  Future<List<Map<String, dynamic>>> getAttendanceRecords({
    String? userId,
    int? roomId,
    DateTime? date,
  }) async {
    try {
      var request = _supabase.from('attendance').select('''
        id,
        photo_url,
        latitude,
        longitude,
        timestamp,
        status,
        users (id, name),
        rooms (id, name)
      ''');

      if (userId != null && userId.isNotEmpty) {
        request = request.eq('user_id', userId);
      }
      if (roomId != null) {
        request = request.eq('room_id', roomId);
      }
      if (date != null) {
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
        request = request
            .gte('timestamp', startOfDay.toIso8601String())
            .lte('timestamp', endOfDay.toIso8601String());
      }

      final response = await request.order('timestamp', ascending: false);
      return List<Map<String, dynamic>>.from(response);

    } catch (e) {
      throw 'Failed to fetch attendance records: ${e.toString()}';
    }
  }

  // Update the status of an attendance record
  Future<void> updateAttendanceStatus(int attendanceId, String newStatus) async {
    try {
      await _supabase
          .from('attendance')
          .update({'status': newStatus})
          .eq('id', attendanceId);
    } catch (e) {
      throw 'Failed to update attendance status: ${e.toString()}';
    }
  }
}