import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<AuthResponse> logIn(String email, String password) async {
    return await _client.auth
        .signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp(String email, String password, String username,
      {String? firstName, String? lastName}) async {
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

  Future<void> createUserProfile(String userId, String email, String username,
      {String? firstName, String? lastName}) async {
    print(
        'AuthService: Creating profile with userId: $userId, email: $email, username: $username, firstName: $firstName, lastName: $lastName');

    // Validate required fields based on schema constraints
    if (username.isEmpty) {
      throw Exception('Username is required for profile creation');
    }

    final effectiveFirstName = firstName?.trim() ?? '';
    final effectiveLastName = lastName?.trim() ?? '';

    // Since first_name and last_name are NOT NULL in schema, ensure we have values
    if (effectiveFirstName.isEmpty || effectiveLastName.isEmpty) {
      throw Exception(
          'First name and last name are required for profile creation');
    }

    try {
      final record = <String, dynamic>{
        'user_id': userId,
        'username': username,
        'first_name': effectiveFirstName,
        'last_name': effectiveLastName,
      };

      print('AuthService: Inserting profile record: $record');
      await _client.from('profiles').insert(record);
      print('AuthService: Profile created successfully');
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

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      final response = await _client
          .from('profiles')
          .select(
              'profile_id, user_id, avatar_url, total_points, current_streak, highest_streak, last_activity_date, username, first_name, last_name')
          .eq('user_id', user.id)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error retrieving user profile: $e');
      return null;
    }
  }

  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  // Check if user is authenticated
  bool get isAuthenticated => _client.auth.currentUser != null;

  Future<bool> isEmailAvailable(String email) async {
    try {
      // Since your profiles table doesn't have email column,
      // we'll use a different approach - try to send a password reset
      // If email exists, reset will succeed; if not, it will fail
      await _client.auth.resetPasswordForEmail(email);
      // If we reach here, email exists (reset email was sent)
      return false;
    } on AuthException catch (e) {
      // Check specific error messages that indicate email doesn't exist
      final message = e.message.toLowerCase();
      if (message.contains('user not found') ||
          message.contains('invalid email') ||
          message.contains('does not exist') ||
          message.contains('not found')) {
        // Email doesn't exist, so it's available
        return true;
      }
      // For other errors (like rate limiting), assume email exists to be safe
      print('Email check error: ${e.message}');
      return false;
    } catch (e) {
      // For unexpected errors, assume email exists to be safe
      print('Unexpected email check error: $e');
      return false;
    }
  }

  Future<bool> logOut() async {
    try {
      await _client.auth.signOut();
      return true;
    } catch (e) {
      throw Exception('LogOut failed: $e');
    }
  }

  // Forgot Password functionality
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'io.supabase.flutterdemo://reset-callback/',
      );
    } catch (e) {
      throw Exception('Failed to send reset email: $e');
    }
  }

  Future<AuthResponse> verifyPasswordResetOTP(
      String email, String token) async {
    try {
      return await _client.auth.verifyOTP(
        type: OtpType.recovery,
        email: email,
        token: token,
      );
    } catch (e) {
      throw Exception('Failed to verify reset code: $e');
    }
  }

  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      return await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  Future<void> resendPasswordResetOTP(String email) async {
    try {
      await _client.auth.resend(
        type: OtpType.recovery,
        email: email,
      );
    } catch (e) {
      throw Exception('Failed to resend reset code: $e');
    }
  }
}
