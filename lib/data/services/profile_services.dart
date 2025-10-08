import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:agapai/domain/models/profile_model.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;
  final ImagePicker _imagePicker = ImagePicker();

  /// Get the current user's profile
  Future<ProfileModel?> getUserProfile() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print('ProfileService: Fetching profile for user: ${user.id}');

      final response = await _client
          .from('profiles')
          .select('*')
          .eq('user_id', user.id)
          .single();

      print('ProfileService: Profile fetched successfully');
      return ProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('ProfileService: Postgres error getting profile: ${e.message}');
      print('ProfileService: Error details: ${e.details}');
      print('ProfileService: Error code: ${e.code}');
      return null;
    } catch (e) {
      print('ProfileService: General error getting profile: $e');
      return null;
    }
  }

  /// Update user profile fields
  Future<ProfileModel?> updateProfile({
    String? firstName,
    String? lastName,
    String? username,
    String? avatarUrl,
    int? totalPoints,
    int? currentStreak,
    int? highestStreak,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print('ProfileService: Updating profile for user: ${user.id}');

      // Build update map with only non-null values
      final updateData = <String, dynamic>{};
      if (firstName != null) updateData['first_name'] = firstName;
      if (lastName != null) updateData['last_name'] = lastName;
      if (username != null) updateData['username'] = username;
      if (avatarUrl != null) updateData['avatar_url'] = avatarUrl;
      if (totalPoints != null) updateData['total_points'] = totalPoints;
      if (currentStreak != null) updateData['current_streak'] = currentStreak;
      if (highestStreak != null) updateData['highest_streak'] = highestStreak;

      // Always update last activity date
      updateData['last_activity_date'] = DateTime.now().toIso8601String();

      print('ProfileService: Update data: $updateData');

      final response = await _client
          .from('profiles')
          .update(updateData)
          .eq('user_id', user.id)
          .select('*')
          .single();

      print('ProfileService: Profile updated successfully');
      return ProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('ProfileService: Postgres error updating profile: ${e.message}');
      print('ProfileService: Error details: ${e.details}');
      print('ProfileService: Error code: ${e.code}');
      rethrow;
    } catch (e) {
      print('ProfileService: General error updating profile: $e');
      rethrow;
    }
  }

  /// Check if username is available (excluding current user)
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final response = await _client
          .from('profiles')
          .select('username')
          .eq('username', username)
          .neq('user_id', user.id) // Exclude current user
          .maybeSingle();

      return response == null;
    } catch (e) {
      print('Error checking username availability: $e');
      return false;
    }
  }

  /// Upload avatar image to Supabase storage and update profile
  Future<String?> uploadAvatar(XFile imageFile) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print('ProfileService: Starting avatar upload for user: ${user.id}');

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = imageFile.path.split('.').last;
      final fileName = '${user.id}_$timestamp.$extension';

      print('ProfileService: Generated filename: $fileName');

      // Upload to Supabase storage
      final bytes = await imageFile.readAsBytes();
      print('ProfileService: Image bytes length: ${bytes.length}');

      await _client.storage.from('avatars').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      print('ProfileService: Image uploaded successfully');

      // Get public URL
      final avatarUrl = _client.storage.from('avatars').getPublicUrl(fileName);
      print('ProfileService: Avatar URL: $avatarUrl');

      // Update profile with new avatar URL
      await updateProfile(avatarUrl: avatarUrl);

      return avatarUrl;
    } on StorageException catch (e) {
      print('ProfileService: Storage error uploading avatar: ${e.message}');
      print('ProfileService: Storage error details: ${e.error}');
      rethrow;
    } on PostgrestException catch (e) {
      print('ProfileService: Postgres error uploading avatar: ${e.message}');
      print('ProfileService: Error details: ${e.details}');
      print('ProfileService: Error code: ${e.code}');
      rethrow;
    } catch (e) {
      print('ProfileService: General error uploading avatar: $e');
      rethrow;
    }
  }

  /// Pick image from gallery
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      return image;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  /// Pick image from camera
  Future<XFile?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      return image;
    } catch (e) {
      print('Error taking photo: $e');
      return null;
    }
  }

  /// Delete avatar from storage
  Future<void> deleteAvatar(String avatarUrl) async {
    try {
      // Extract filename from URL
      final uri = Uri.parse(avatarUrl);
      final fileName = uri.pathSegments.last;

      await _client.storage.from('avatars').remove([fileName]);
    } catch (e) {
      print('Error deleting avatar: $e');
      // Don't rethrow - avatar deletion is not critical
    }
  }

  /// Update user's points
  Future<ProfileModel?> addPoints(int points) async {
    try {
      final profile = await getUserProfile();
      if (profile == null) return null;

      final newTotal = profile.totalPoints + points;
      return await updateProfile(totalPoints: newTotal);
    } catch (e) {
      print('Error adding points: $e');
      return null;
    }
  }

  /// Update user's streak
  Future<ProfileModel?> updateStreak(int currentStreak) async {
    try {
      final profile = await getUserProfile();
      if (profile == null) return null;

      final newHighest = currentStreak > profile.highestStreak
          ? currentStreak
          : profile.highestStreak;

      return await updateProfile(
        currentStreak: currentStreak,
        highestStreak: newHighest,
      );
    } catch (e) {
      print('Error updating streak: $e');
      return null;
    }
  }

  /// Reset current streak to 0
  Future<ProfileModel?> resetStreak() async {
    return await updateProfile(currentStreak: 0);
  }

  /// Get a user's public profile by user ID
  Future<Map<String, dynamic>?> getPublicProfile(String userId) async {
    try {
      print('ProfileService: Fetching public profile for user: $userId');

      final response = await _client
          .from('profiles')
          .select('user_id, username, first_name, last_name, avatar_url, total_points, current_streak, highest_streak, last_activity_date')
          .eq('user_id', userId)
          .maybeSingle(); // Use maybeSingle() instead of single() to handle missing profiles gracefully

      if (response == null) {
        print('ProfileService: No profile found for user: $userId (user may not have completed registration)');
        return null;
      }

      print('ProfileService: Public profile fetched successfully');
      return response;
    } on PostgrestException catch (e) {
      print('ProfileService: Postgres error getting public profile: ${e.message}');
      print('ProfileService: Error details: ${e.details}');
      print('ProfileService: Error code: ${e.code}');
      return null;
    } catch (e) {
      print('ProfileService: General error getting public profile: $e');
      return null;
    }
  }

  /// Debug method to test RLS policies and authentication
  Future<void> debugRLSAndAuth() async {
    try {
      print('=== DEBUG: Testing RLS and Authentication ===');

      // Test 1: Check if user is authenticated
      final user = _client.auth.currentUser;
      if (user == null) {
        print('DEBUG: ❌ No authenticated user found');
        return;
      }
      print('DEBUG: ✅ User authenticated: ${user.id}');
      print('DEBUG: User email: ${user.email}');

      // Test 2: Try a simple SELECT query
      try {
        final response =
            await _client.from('profiles').select('*').eq('user_id', user.id);
        print('DEBUG: ✅ SELECT query successful: ${response.length} records');
      } catch (e) {
        print('DEBUG: ❌ SELECT query failed: $e');
      }

      // Test 3: Try to fetch profile
      try {
        final profile = await getUserProfile();
        if (profile != null) {
          print('DEBUG: ✅ Profile fetch successful: ${profile.username}');
        } else {
          print('DEBUG: ❌ Profile fetch returned null');
        }
      } catch (e) {
        print('DEBUG: ❌ Profile fetch failed: $e');
      }

      // Test 4: Check if profile exists
      try {
        final response = await _client
            .from('profiles')
            .select('user_id, username, first_name, last_name')
            .eq('user_id', user.id)
            .maybeSingle();

        if (response != null) {
          print('DEBUG: ✅ Profile exists: ${response['username']}');
        } else {
          print('DEBUG: ❌ No profile found for user');
        }
      } catch (e) {
        print('DEBUG: ❌ Profile check failed: $e');
      }

      print('=== DEBUG: End ===');
    } catch (e) {
      print('DEBUG: ❌ General error: $e');
    }
  }
}
