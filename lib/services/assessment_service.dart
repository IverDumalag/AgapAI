import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'audio_converter.dart';

class AssessmentResult {
  final double accuracy;
  final double fluency;
  final FluencyBreakdown fluencyBreakdown;
  final NlpAssessment nlpAssessment;
  final double overallLearningScore;
  final double prosody;
  final String referenceTranscription;
  final double speechScore;
  final UserProsodyMetrics userProsodyMetrics;
  final double userSpeakingRateWps;
  final String userTranscription;

  AssessmentResult({
    required this.accuracy,
    required this.fluency,
    required this.fluencyBreakdown,
    required this.nlpAssessment,
    required this.overallLearningScore,
    required this.prosody,
    required this.referenceTranscription,
    required this.speechScore,
    required this.userProsodyMetrics,
    required this.userSpeakingRateWps,
    required this.userTranscription,
  });

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    return AssessmentResult(
      accuracy: (json['accuracy'] as num).toDouble(),
      fluency: (json['fluency'] as num).toDouble(),
      fluencyBreakdown: FluencyBreakdown.fromJson(json['fluency_breakdown']),
      nlpAssessment: NlpAssessment.fromJson(json['nlp_assessment']),
      overallLearningScore: (json['overall_learning_score'] as num).toDouble(),
      prosody: (json['prosody'] as num).toDouble(),
      referenceTranscription: json['reference_transcription'] ?? '',
      speechScore: (json['speech_score'] as num).toDouble(),
      userProsodyMetrics:
          UserProsodyMetrics.fromJson(json['user_prosody_metrics']),
      userSpeakingRateWps: (json['user_speaking_rate_wps'] as num).toDouble(),
      userTranscription: json['user_transcription'] ?? '',
    );
  }
}

class FluencyBreakdown {
  final double fillerPenalty;
  final double finalFluency;
  final double pausePenalty;
  final double rateComponent;
  final double rateScore;
  final double rawFluencyBeforeClamp;
  final int refPauseCount;
  final List<double> refSilenceDurationsS;
  final double referenceSpeakingRateWps;
  final int userFillerCount;
  final int userPauseCount;
  final List<double> userSilenceDurationsS;

  FluencyBreakdown({
    required this.fillerPenalty,
    required this.finalFluency,
    required this.pausePenalty,
    required this.rateComponent,
    required this.rateScore,
    required this.rawFluencyBeforeClamp,
    required this.refPauseCount,
    required this.refSilenceDurationsS,
    required this.referenceSpeakingRateWps,
    required this.userFillerCount,
    required this.userPauseCount,
    required this.userSilenceDurationsS,
  });

  factory FluencyBreakdown.fromJson(Map<String, dynamic> json) {
    return FluencyBreakdown(
      fillerPenalty: (json['filler_penalty'] as num).toDouble(),
      finalFluency: (json['final_fluency'] as num).toDouble(),
      pausePenalty: (json['pause_penalty'] as num).toDouble(),
      rateComponent: (json['rate_component'] as num).toDouble(),
      rateScore: (json['rate_score'] as num).toDouble(),
      rawFluencyBeforeClamp:
          (json['raw_fluency_before_clamp'] as num).toDouble(),
      refPauseCount: json['ref_pause_count'] as int,
      refSilenceDurationsS: (json['ref_silence_durations_s'] as List)
          .map((e) => (e as num).toDouble())
          .toList(),
      referenceSpeakingRateWps:
          (json['reference_speaking_rate_wps'] as num).toDouble(),
      userFillerCount: json['user_filler_count'] as int,
      userPauseCount: json['user_pause_count'] as int,
      userSilenceDurationsS: (json['user_silence_durations_s'] as List)
          .map((e) => (e as num).toDouble())
          .toList(),
    );
  }
}

class NlpAssessment {
  final double coherenceScore;
  final String correctedText;
  final String explanation;
  final List<String> grammarErrors;
  final double grammarScore;
  final double nlpScore;
  final String rawModelOutput;
  final List<String> suggestions;
  final double topicalityScore;
  final double vocabScore;

  NlpAssessment({
    required this.coherenceScore,
    required this.correctedText,
    required this.explanation,
    required this.grammarErrors,
    required this.grammarScore,
    required this.nlpScore,
    required this.rawModelOutput,
    required this.suggestions,
    required this.topicalityScore,
    required this.vocabScore,
  });

  factory NlpAssessment.fromJson(Map<String, dynamic> json) {
    return NlpAssessment(
      coherenceScore: (json['coherence_score'] as num).toDouble(),
      correctedText: json['corrected_text'] ?? '',
      explanation: json['explanation'] ?? '',
      grammarErrors:
          (json['grammar_errors'] as List).map((e) => e.toString()).toList(),
      grammarScore: (json['grammar_score'] as num).toDouble(),
      nlpScore: (json['nlp_score'] as num).toDouble(),
      rawModelOutput: json['raw_model_output'] ?? '',
      suggestions:
          (json['suggestions'] as List).map((e) => e.toString()).toList(),
      topicalityScore: (json['topicality_score'] as num).toDouble(),
      vocabScore: (json['vocab_score'] as num).toDouble(),
    );
  }
}

class UserProsodyMetrics {
  final double intensityStd;
  final double meanIntensity;
  final double meanPitch;
  final double pitchStd;

  UserProsodyMetrics({
    required this.intensityStd,
    required this.meanIntensity,
    required this.meanPitch,
    required this.pitchStd,
  });

  factory UserProsodyMetrics.fromJson(Map<String, dynamic> json) {
    return UserProsodyMetrics(
      intensityStd: (json['intensity_std'] as num).toDouble(),
      meanIntensity: (json['mean_intensity'] as num).toDouble(),
      meanPitch: (json['mean_pitch'] as num).toDouble(),
      pitchStd: (json['pitch_std'] as num).toDouble(),
    );
  }
}

class AssessmentService {
  static const String _baseUrl = 'http://137.184.249.194:8080';
  static const String _assessEndpoint = '/assess';

  Future<AssessmentResult?> assessAudio({
    required File audioFile,
    required String summary,
  }) async {
    try {
      debugPrint('=== ASSESSMENT SERVICE: AUDIO ASSESSMENT START ===');
      debugPrint('[AssessmentService] Starting assessment...');
      debugPrint('[AssessmentService] Target URL: $_baseUrl$_assessEndpoint');
      debugPrint('[AssessmentService] Audio file path: ${audioFile.path}');
      debugPrint('[AssessmentService] Summary text: $summary');

      // Validate audio file
      debugPrint('[AssessmentService] Validating audio file...');
      final audioExists = await audioFile.exists();
      debugPrint('[AssessmentService] Audio file exists: $audioExists');

      if (!audioExists) {
        debugPrint(
            '[AssessmentService] ❌ ERROR: Audio file does not exist at path: ${audioFile.path}');
        return null;
      }

      final audioSize = await audioFile.length();
      debugPrint(
          '[AssessmentService] Audio file size: $audioSize bytes (${(audioSize / 1024).toStringAsFixed(2)} KB)');

      // Validate audio file format
      final fileName = audioFile.path.split('/').last;
      debugPrint('[AssessmentService] Audio file name: $fileName');
      debugPrint(
          '[AssessmentService] File extension check: ${fileName.toLowerCase().endsWith('.mp3') ? 'MP3 ✓' : 'NOT MP3 ⚠️'}');

      // Validate if it's a proper audio file
      final isValidAudio = await AudioConverter.isValidAudioFile(audioFile);
      debugPrint(
          '[AssessmentService] Audio file validation: ${isValidAudio ? 'VALID ✓' : 'INVALID ❌'}');

      if (!isValidAudio) {
        debugPrint('[AssessmentService] ❌ ERROR: Invalid audio file detected');
        return null;
      }

      final uri = Uri.parse('$_baseUrl$_assessEndpoint');
      debugPrint('[AssessmentService] Creating multipart request to: $uri');
      final request = http.MultipartRequest('POST', uri);

      // Add audio file
      debugPrint('[AssessmentService] Creating multipart file for audio...');
      final audioMultipartFile = await http.MultipartFile.fromPath(
        'user_audio',
        audioFile.path,
        filename: 'user_audio.mp3',
      );
      debugPrint('[AssessmentService] Multipart file created:');
      debugPrint('  - Field name: ${audioMultipartFile.field}');
      debugPrint('  - Filename: ${audioMultipartFile.filename}');
      debugPrint('  - Content type: ${audioMultipartFile.contentType}');
      debugPrint('  - File length: ${audioMultipartFile.length} bytes');

      request.files.add(audioMultipartFile);

      // Add summary as topic
      request.fields['topic'] = summary;
      debugPrint('[AssessmentService] Added topic field: "$summary"');

      debugPrint('[AssessmentService] Request prepared:');
      debugPrint('  - URL: $uri');
      debugPrint('  - Method: POST');
      debugPrint('  - Fields: ${request.fields}');
      debugPrint(
          '  - Files: ${request.files.map((f) => '${f.field} (${f.filename}, ${f.length} bytes)').toList()}');
      debugPrint('[AssessmentService] Sending HTTP request...');

      final streamedResponse = await request.send();
      debugPrint(
          '[AssessmentService] Received streamed response, converting to response...');
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('[AssessmentService] HTTP Response received:');
      debugPrint('  - Status code: ${response.statusCode}');
      debugPrint('  - Status text: ${response.reasonPhrase}');
      debugPrint('  - Headers: ${response.headers}');
      debugPrint('  - Content length: ${response.contentLength}');
      debugPrint('  - Response body length: ${response.body.length}');
      debugPrint(
          '  - Response body preview: ${response.body.length > 200 ? "${response.body.substring(0, 200)}..." : response.body}');

      if (response.statusCode == 200) {
        debugPrint('[AssessmentService] ✅ SUCCESS: Received 200 OK response');
        debugPrint('[AssessmentService] Parsing JSON response...');

        try {
          final jsonData = jsonDecode(response.body);
          debugPrint('[AssessmentService] JSON parsed successfully');
          debugPrint(
              '[AssessmentService] JSON keys: ${jsonData.keys.toList()}');

          final result = AssessmentResult.fromJson(jsonData);
          debugPrint(
              '[AssessmentService] ✅ AssessmentResult object created successfully');
          debugPrint('[AssessmentService] Result summary:');
          debugPrint('  - Accuracy: ${result.accuracy}');
          debugPrint('  - Fluency: ${result.fluency}');
          debugPrint('  - Overall Score: ${result.overallLearningScore}');
          debugPrint('  - User Transcription: "${result.userTranscription}"');
          debugPrint(
              '=== ASSESSMENT SERVICE: AUDIO ASSESSMENT END (SUCCESS) ===');
          return result;
        } catch (jsonError, jsonStackTrace) {
          debugPrint('[AssessmentService] ❌ JSON parsing error: $jsonError');
          debugPrint('[AssessmentService] JSON stack trace: $jsonStackTrace');
          debugPrint(
              '=== ASSESSMENT SERVICE: AUDIO ASSESSMENT END (JSON ERROR) ===');
          return null;
        }
      } else {
        debugPrint(
            '[AssessmentService] ❌ HTTP ERROR: Assessment failed with status: ${response.statusCode}');
        debugPrint('[AssessmentService] Error response body: ${response.body}');
        debugPrint('[AssessmentService] Possible causes:');
        debugPrint('  - Server is down or unreachable');
        debugPrint('  - Invalid audio format or corrupted file');
        debugPrint('  - Authentication issues');
        debugPrint('  - Server-side processing error');
        debugPrint(
            '=== ASSESSMENT SERVICE: AUDIO ASSESSMENT END (HTTP ERROR) ===');
        return null;
      }
    } catch (e, stackTrace) {
      debugPrint(
          '=== ASSESSMENT SERVICE: AUDIO ASSESSMENT END (EXCEPTION) ===');
      debugPrint('[AssessmentService] ❌ CRITICAL ERROR during assessment:');
      debugPrint('[AssessmentService] Error type: ${e.runtimeType}');
      debugPrint('[AssessmentService] Error message: $e');
      debugPrint('[AssessmentService] Full stack trace:');
      debugPrint('$stackTrace');
      debugPrint('[AssessmentService] Possible causes:');
      debugPrint('  - Network connectivity issues');
      debugPrint('  - DNS resolution failure');
      debugPrint('  - SSL/TLS certificate issues');
      debugPrint('  - File system access problems');
      debugPrint('  - Memory issues');
      debugPrint('==========================================');
      return null;
    }
  }
}
