import 'package:supabase_flutter/supabase_flutter.dart';

class SickLeavesService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch sick leave requests with filtering by status
  Future<List<Map<String, dynamic>>> getSickLeaves({String? status}) async {
    try {
      var request = _supabase.from('sick_leaves').select('''
        id,
        reason,
        start_date,
        end_date,
        attachment_url,
        status,
        admin_notes,
        users (id, name)
      ''');

      if (status != null && status.isNotEmpty) {
        request = request.eq('status', status);
      }

      final response = await request.order('submitted_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);

    } catch (e) {
      throw 'Failed to fetch sick leaves: ${e.toString()}';
    }
  }

  // Update the status of a sick leave request
  Future<void> updateSickLeaveStatus(int leaveId, String newStatus, String? adminNotes) async {
    try {
      final adminUserId = _supabase.auth.currentUser!.id;
      await _supabase
          .from('sick_leaves')
          .update({
            'status': newStatus,
            'admin_notes': adminNotes,
            'reviewed_at': DateTime.now().toIso8601String(),
            'reviewed_by': adminUserId,
          })
          .eq('id', leaveId);
    } catch (e) {
      throw 'Failed to update sick leave status: ${e.toString()}';
    }
  }
}