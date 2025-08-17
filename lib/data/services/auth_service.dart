import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<AuthResponse> logIn(String email, String password) async {
      return await _client.auth.signInWithPassword(email: email, password: password);
  }
  Future<AuthResponse> signUp(String email, String password, String username) async {
      return await _client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
      );
  }

  Future<bool> isUsernameAvailable(String username) async {
    final response = await _client
        .from('profiles')
        .select('username')
        .eq('username', username)
        .maybeSingle();
    
    return response == null;
  }
  
  Future<bool> logOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('log Out failed: $e');
    }
    return true;
  }

  
}