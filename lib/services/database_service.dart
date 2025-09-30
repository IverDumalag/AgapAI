import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'assessment_service.dart';
import 'audio_converter.dart';

class DatabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Save session and assessment results to the database
  Future<Map<String, dynamic>?> saveSessionResults({
    required String sessionName,
    required String summaryText,
    required File audioFile,
    required AssessmentResult assessmentResult,
    String? sessionImageUrl,
    int categoryId = 1, // Default category, you can modify this
    bool isPublic = false,
  }) async {
    try {
   
      final userId = _supabase.auth.currentUser?.id;
    
      if (userId == null) {
       
        return null;
      }

   


      final audioUrl = await _uploadAudioFile(audioFile, userId);
      if (audioUrl == null) {
    
        return null;
      }
      debugPrint('[DatabaseService] ✓ STEP 1 SUCCESS: Audio uploaded to: $audioUrl');


      final sessionInsertData = {
        'user_id': userId,
        'session_name': sessionName,
        'summary_text': summaryText,
        'category_id': categoryId,
        'session_image_url': sessionImageUrl,
        'public': isPublic,
        'num_of_listens': 0,
      };
      
      late final int sessionId;
      try {
        final sessionData = await _supabase.from('sessions').insert(sessionInsertData).select().single();
        sessionId = sessionData['session_id'] as int;
      } catch (sessionError, sessionStackTrace) {
      
        debugPrint('[DatabaseService] Session stack trace: $sessionStackTrace');
        rethrow;
      }
      final audioDuration = await _getAudioDuration(audioFile);
      final formattedDuration = _formatDuration(audioDuration);
      final historyInsertData = {
        'session_id': sessionId,
        'attempt_number': 1, 
        'audio_url': audioUrl,
        'duration': formattedDuration,
      };     
      late final int historyId;
      try {
        final historyData = await _supabase.from('session_history').insert(historyInsertData).select().single();
        historyId = historyData['history_id'] as int;
      } catch (historyError, historyStackTrace) {
        debugPrint('[DatabaseService] History stack trace: $historyStackTrace');
        rethrow;
      }

      // Step 4: Save assessment scores
      debugPrint('[DatabaseService] STEP 4: Saving assessment scores...');
      final feedbackText = _generateFeedbackText(assessmentResult);
    
      final scoresInsertData = {
        'history_id': historyId,
        'accuracy': assessmentResult.accuracy,
        'fluency': assessmentResult.fluency,
        'coherence': assessmentResult.nlpAssessment.coherenceScore,
        'grammar': assessmentResult.nlpAssessment.grammarScore,
        'vocab': assessmentResult.nlpAssessment.vocabScore,
        'overall_score': assessmentResult.overallLearningScore,
        'speaking_rate': assessmentResult.userSpeakingRateWps,
        'feedback_text': feedbackText,
      };
      debugPrint('[DatabaseService] Assessment scores insert data: $scoresInsertData');
      
      try {
        final scoresResponse = await _supabase.from('session_history_scores').insert(scoresInsertData);
        debugPrint('[DatabaseService] Assessment scores insert response: $scoresResponse');
        debugPrint('[DatabaseService] ✓ STEP 4 SUCCESS: Saved assessment scores');
      } catch (scoresError, scoresStackTrace) {
        debugPrint('[DatabaseService] ❌ STEP 4 FAILED: Error saving assessment scores');
        debugPrint('[DatabaseService] Scores error type: ${scoresError.runtimeType}');
        debugPrint('[DatabaseService] Scores error: $scoresError');
        debugPrint('[DatabaseService] Scores stack trace: $scoresStackTrace');
        rethrow;
      }

      // Step 5: Award points and create activity log
      debugPrint('[DatabaseService] STEP 5: Awarding points and logging activity...');
      debugPrint('[DatabaseService] Overall learning score for points: ${assessmentResult.overallLearningScore}');
      
      try {
        await _awardPointsAndLogActivity(userId, historyId, assessmentResult.overallLearningScore);
        debugPrint('[DatabaseService] ✓ STEP 5 SUCCESS: Points awarded and activity logged');
      } catch (pointsError, pointsStackTrace) {
        debugPrint('[DatabaseService] ❌ STEP 5 FAILED: Error awarding points');
        debugPrint('[DatabaseService] Points error type: ${pointsError.runtimeType}');
        debugPrint('[DatabaseService] Points error: $pointsError');
        debugPrint('[DatabaseService] Points stack trace: $pointsStackTrace');
        rethrow;
      }

      final result = {
        'session_id': sessionId,
        'history_id': historyId,
        'audio_url': audioUrl,
      };
      debugPrint('[DatabaseService] ✅ ALL STEPS COMPLETED SUCCESSFULLY!');
      debugPrint('[DatabaseService] Final result: $result');
      debugPrint('=== DATABASE SERVICE: SAVE SESSION RESULTS END (SUCCESS) ===');

      return result;
    } catch (e, stackTrace) {
      debugPrint('=== DATABASE SERVICE: SAVE SESSION RESULTS END (ERROR) ===');
      debugPrint('[DatabaseService] ❌ CRITICAL ERROR saving session results:');
      debugPrint('[DatabaseService] Error type: ${e.runtimeType}');
      debugPrint('[DatabaseService] Error message: $e');
      debugPrint('[DatabaseService] Full stack trace:');
      debugPrint('$stackTrace');
      debugPrint('[DatabaseService] Possible causes:');
      debugPrint('  - Database table does not exist');
      debugPrint('  - Missing required fields in database');
      debugPrint('  - Network connectivity issues');
      debugPrint('  - Supabase authentication expired');
      debugPrint('  - Database permissions insufficient');
      debugPrint('==========================================');
      return null;
    }
  }

  /// Upload audio file to Supabase Storage
  Future<String?> _uploadAudioFile(File audioFile, String userId) async {
    try {
      debugPrint('--- AUDIO UPLOAD START ---');
      debugPrint('[_uploadAudioFile] Input parameters:');
      debugPrint('  - userId: $userId');
      debugPrint('  - audioFile path: ${audioFile.path}');
      debugPrint('  - audioFile exists: ${await audioFile.exists()}');
      debugPrint('  - audioFile size: ${await audioFile.length()} bytes');
      
      // Ensure the file is in MP3 format before upload
      debugPrint('[_uploadAudioFile] Converting to MP3 format if needed...');
      final mp3File = await AudioConverter.convertToMp3(audioFile);
      if (mp3File == null) {
        debugPrint('[_uploadAudioFile] ❌ ERROR: Failed to convert audio to MP3 format');
        return null;
      }
      
      // Use the converted MP3 file for upload
      final finalAudioFile = mp3File;
      debugPrint('[_uploadAudioFile] Using file for upload: ${finalAudioFile.path}');
      debugPrint('[_uploadAudioFile] Final file size: ${await finalAudioFile.length()} bytes');

      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.mp3';
      final filePath = 'audio_recordings/$fileName';
      debugPrint('[_uploadAudioFile] Generated file path: $filePath');

      debugPrint('[_uploadAudioFile] Attempting to upload to Supabase Storage bucket "Recordings"...');
      
      final uploadResponse = await _supabase.storage.from('Recordings').upload(
        filePath,
        finalAudioFile,
        fileOptions: const FileOptions(
          contentType: 'audio/mpeg',
          upsert: false,
        ),
      );
      debugPrint('[_uploadAudioFile] Upload response: $uploadResponse');

      final publicUrl = _supabase.storage.from('Recordings').getPublicUrl(filePath);
      debugPrint('[_uploadAudioFile] ✅ Audio file uploaded successfully!');
      debugPrint('[_uploadAudioFile] Public URL: $publicUrl');
      debugPrint('--- AUDIO UPLOAD END (SUCCESS) ---');
      return publicUrl;
    } catch (e, stackTrace) {
      debugPrint('--- AUDIO UPLOAD END (ERROR) ---');
      debugPrint('[_uploadAudioFile] ❌ Error uploading audio file:');
      debugPrint('[_uploadAudioFile] Error type: ${e.runtimeType}');
      debugPrint('[_uploadAudioFile] Error message: $e');
      debugPrint('[_uploadAudioFile] Stack trace: $stackTrace');
      debugPrint('[_uploadAudioFile] Possible causes:');
      debugPrint('  - Supabase Storage bucket "Recordings" does not exist');
      debugPrint('  - Insufficient permissions for storage operations');
      debugPrint('  - Network connectivity issues');
      debugPrint('  - File is corrupted or unreadable');
      debugPrint('  - Storage quota exceeded');
      return null;
    }
  }


  Future<void> _awardPointsAndLogActivity(String userId, int historyId, double overallScore) async {
    try {
      final points = (overallScore * 10).round().clamp(1, 100);
      await _supabase.from('points').insert({
        'user_id': userId,
        'activity_name': 'Speech Assessment Completed',
        'points': points,
        'history_id': historyId,
      });


      await _supabase.from('activity_log').insert({
        'user_id': userId,
        'activity_date': DateTime.now().toIso8601String().split('T')[0],
        'activity_type': 'speech_assessment',
        'history_id': historyId,
      });
      await _updateUserProfile(userId, points);
      debugPrint('[DatabaseService] Awarded $points points and logged activity');
    } catch (e) {
      debugPrint('[DatabaseService] Error awarding points: $e');
    }
  }

  /// Update user profile with new points and streak
  Future<void> _updateUserProfile(String userId, int newPoints) async {
    try {
      // Get current profile
      final profileData = await _supabase
          .from('profiles')
          .select('total_points, current_streak, highest_streak, last_activity_date')
          .eq('user_id', userId)
          .single();

      final currentTotalPoints = profileData['total_points'] as int;
      final currentStreak = profileData['current_streak'] as int;
      final highestStreak = profileData['highest_streak'] as int;
      final lastActivityDate = profileData['last_activity_date'] as String?;

      // Calculate new streak
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      final lastActivity = lastActivityDate != null ? DateTime.parse(lastActivityDate) : null;

      int newStreak = currentStreak;
      if (lastActivity == null || 
          (lastActivity.year == yesterday.year && 
           lastActivity.month == yesterday.month && 
           lastActivity.day == yesterday.day)) {
        // Continue streak
        newStreak = currentStreak + 1;
      } else if (lastActivity.year == today.year && 
                 lastActivity.month == today.month && 
                 lastActivity.day == today.day) {
        // Same day, maintain streak
        newStreak = currentStreak;
      } else {
        // Streak broken
        newStreak = 1;
      }

      // Update profile
      await _supabase.from('profiles').update({
        'total_points': currentTotalPoints + newPoints,
        'current_streak': newStreak,
        'highest_streak': newStreak > highestStreak ? newStreak : highestStreak,
        'last_activity_date': today.toIso8601String(),
      }).eq('user_id', userId);

      debugPrint('[DatabaseService] Updated user profile: +$newPoints points, streak: $newStreak');
    } catch (e) {
      debugPrint('[DatabaseService] Error updating user profile: $e');
    }
  }

  /// Generate feedback text from assessment result
  String _generateFeedbackText(AssessmentResult result) {
    final buffer = StringBuffer();
    
    buffer.writeln('Speech Assessment Results:');
    buffer.writeln('• Overall Score: ${result.overallLearningScore.toStringAsFixed(1)}/100');
    buffer.writeln('• Accuracy: ${result.accuracy.toStringAsFixed(1)}%');
    buffer.writeln('• Fluency: ${result.fluency.toStringAsFixed(1)}%');
    buffer.writeln('• Speaking Rate: ${result.userSpeakingRateWps.toStringAsFixed(1)} words/second');
    buffer.writeln();
    
    buffer.writeln('Language Assessment:');
    buffer.writeln('• Grammar Score: ${result.nlpAssessment.grammarScore.toStringAsFixed(1)}/100');
    buffer.writeln('• Vocabulary Score: ${result.nlpAssessment.vocabScore.toStringAsFixed(1)}/100');
    buffer.writeln('• Coherence Score: ${result.nlpAssessment.coherenceScore.toStringAsFixed(1)}/100');
    buffer.writeln();
    
    if (result.nlpAssessment.suggestions.isNotEmpty) {
      buffer.writeln('Suggestions for Improvement:');
      for (final suggestion in result.nlpAssessment.suggestions) {
        buffer.writeln('• $suggestion');
      }
      buffer.writeln();
    }
    
    if (result.nlpAssessment.explanation.isNotEmpty) {
      buffer.writeln('Detailed Analysis:');
      buffer.writeln(result.nlpAssessment.explanation);
    }
    
    return buffer.toString();
  }

  /// Get audio file duration (placeholder - you might need a proper audio analysis library)
  Future<Duration> _getAudioDuration(File audioFile) async {
    // This is a placeholder. You might want to use a library like audioplayers
    // to get the actual duration. For now, we'll estimate based on file size.
    final fileSizeBytes = await audioFile.length();
    // Rough estimate: 1 minute of MP3 audio ≈ 1MB at 128kbps
    final estimatedMinutes = fileSizeBytes / (1024 * 1024);
    return Duration(milliseconds: (estimatedMinutes * 60 * 1000).round());
  }

  /// Format duration for database storage
  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Fetch all categories from the database
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      debugPrint('[DatabaseService] Fetching categories from database...');
      final response = await _supabase
          .from('categories')
          .select('category_id, category_name')
          .order('category_name');
      
      debugPrint('[DatabaseService] Categories fetched: ${response.length}');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('[DatabaseService] Error fetching categories: $e');
      return [];
    }
  }

  /// Get category ID by name (for saving sessions)
  Future<int?> getCategoryIdByName(String categoryName) async {
    try {
      final response = await _supabase
          .from('categories')
          .select('category_id')
          .eq('category_name', categoryName)
          .limit(1);
      
      if (response.isNotEmpty) {
        return response.first['category_id'] as int;
      }
      return null;
    } catch (e) {
      debugPrint('[DatabaseService] Error getting category ID: $e');
      return null;
    }
  }
}