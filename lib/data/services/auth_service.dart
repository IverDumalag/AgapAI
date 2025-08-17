import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<AuthResponse> logIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email, 
      password: password
    );
  }
  
  Future<AuthResponse> signUp(String email, String password, String username) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username}, // Store username in metadata for later use
    );
  }

  Future<AuthResponse> verifyOTP(String email, String token) async {
    return await _client.auth.verifyOTP(
      type: OtpType.signup,
      email: email,
      token: token,
    );
  }

  Future<void> resendOTP(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email,
    );
  }

  Future<void> createUserProfile(String userId, String email, String username) async {
    print('AuthService: Creating profile with userId: $userId, email: $email, username: $username');
    try {
      final result = await _client.from('profiles').insert({
        'user_id': userId,  // This should override the default gen_random_uuid()
        'username': username,
        // Note: email column doesn't exist in your table, so we're not inserting it
      });
      print('AuthService: Profile insert result: $result');
    } catch (e) {
      print('AuthService: Profile creation error: $e');
      rethrow;
    }
  }

  Future<bool> isUsernameAvailable(String username) async {
    final response = await _client
        .from('profiles')
        .select('username')
        .eq('username', username)
        .maybeSingle();
    
    return response == null; // null means username doesn't exist
  }

  Future<bool> logOut() async {
    try {
      await _client.auth.signOut();
      return true;
    } catch (e) {
      throw Exception('LogOut failed: $e');
    }
  }
}