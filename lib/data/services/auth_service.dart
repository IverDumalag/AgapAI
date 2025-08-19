import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<AuthResponse> logIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email, 
      password: password
    );
  }
  
  Future<AuthResponse> signUp(String email, String password, String username, {String? firstName, String? lastName}) async {
    final meta = <String, dynamic>{
      'username': username,
    };
    if (firstName != null) meta['first_name'] = firstName;
    if (lastName != null) meta['last_name'] = lastName;
    if (firstName != null || lastName != null) {
      meta['full_name'] = [firstName, lastName].whereType<String>().join(' ');
    }
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: meta,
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

  Future<void> createUserProfile(String userId, String email, String username, {String? firstName, String? lastName}) async {
    print('AuthService: Creating profile with userId: $userId, email: $email, username: $username');
    try {
      final record = <String, dynamic>{
        'user_id': userId,
        'username': username,
      };
      if (firstName != null) record['first_name'] = firstName;
      if (lastName != null) record['last_name'] = lastName;
      if (firstName != null || lastName != null) {
        record['full_name'] = [firstName, lastName].whereType<String>().join(' ');
      }
      await _client.from('profiles').insert(record);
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
    
    return response == null;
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