import 'package:supabase_flutter/supabase_flutter.dart';

class RoomsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch all rooms with optional search query
  Future<List<Map<String, dynamic>>> getRooms({String? query}) async {
    try {
      var request = _supabase.from('rooms').select();

      if (query != null && query.isNotEmpty) {
        request = request.ilike('name', '%$query%');
      }

      final response = await request.order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);

    } catch (e) {
      throw 'Failed to fetch rooms: ${e.toString()}';
    }
  }

  // Create a new room
  Future<void> createRoom(String name, String description, double latitude, double longitude, int radius) async {
    try {
      await _supabase.from('rooms').insert({
        'name': name,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'radius_meters': radius,
      });
    } catch (e) {
      throw 'Failed to create room: ${e.toString()}';
    }
  }

  // Update an existing room
  Future<void> updateRoom(int roomId, String name, String description, double latitude, double longitude, int radius) async {
    try {
      await _supabase.from('rooms').update({
        'name': name,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'radius_meters': radius,
      }).eq('id', roomId);
    } catch (e) {
      throw 'Failed to update room: ${e.toString()}';
    }
  }

  // Delete a room
  Future<void> deleteRoom(int roomId) async {
    try {
      await _supabase.from('rooms').delete().eq('id', roomId);
    } catch (e) {
      throw 'Failed to delete room: ${e.toString()}';
    }
  }
}