import 'package:supabase_flutter/supabase_flutter.dart';

class UsersService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch all users with optional search query
  Future<List<Map<String, dynamic>>> getUsers({String? query}) async {
    try {
      var request = _supabase.from('users').select();

      if (query != null && query.isNotEmpty) {
        request = request.ilike('name', '%$query%');
      }

      final response = await request.order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);

    } catch (e) {
      throw 'Failed to fetch users: ${e.toString()}';
    }
  }

  // Update a user's role and name
  Future<void> updateUser(String userId, String name, String role) async {
    try {
      final response = await _supabase
          .from('users')
          .update({'name': name, 'role': role})
          .eq('id', userId);

    } catch (e) {
      throw 'Failed to update user: ${e.toString()}';
    }
  }

  // Note: Creating and deleting users requires special handling with Supabase Auth.
  // Deleting a user should be done via a Supabase Edge Function to handle both
  // the 'auth.users' table and the 'public.users' table.
  // Creating a user requires creating an auth user first.
  // These will be implemented in a later step.
}