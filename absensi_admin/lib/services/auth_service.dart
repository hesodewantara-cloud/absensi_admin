import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Sign in with email and password
  Future<User?> signInWithPassword(String email, String password) async {
    try {
      final AuthResponse res = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = res.user;

      if (user != null) {
        // After successful login, check the user's role from the 'users' table
        final userRole = await getUserRole(user.id);

        if (userRole != 'admin') {
          // If the user is not an admin, sign them out immediately
          await signOut();
          throw 'Access Denied: You are not an admin.';
        }
        return user;
      }
      return null;
    } on AuthException catch (e) {
      throw e.message;
    } catch (e) {
      throw e.toString();
    }
  }

  // Fetch user role from the 'users' table
  Future<String?> getUserRole(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('role')
          .eq('id', userId)
          .single();

      return response['role'] as String?;
    } catch (e) {
      // Handle potential errors, e.g., user not found in the table
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw 'Error signing out: ${e.toString()}';
    }
  }

  // Get current user
  User? get currentUser {
    return _supabase.auth.currentUser;
  }

  // Auth state changes
  Stream<AuthState> get authStateChanges {
    return _supabase.auth.onAuthStateChange;
  }
}