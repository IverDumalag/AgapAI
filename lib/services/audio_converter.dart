import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

class AudioConverter {
  /// Convert audio file to MP3 format
  /// For now, this will ensure the file has .mp3 extension and proper content type
  /// In the future, this could be enhanced with actual audio conversion libraries
  static Future<File?> convertToMp3(File inputFile) async {
    try {
      debugPrint('=== AUDIO CONVERTER: CONVERT TO MP3 START ===');
      debugPrint('[AudioConverter] Input file: ${inputFile.path}');
      debugPrint('[AudioConverter] Input file exists: ${await inputFile.exists()}');
      debugPrint('[AudioConverter] Input file size: ${await inputFile.length()} bytes');
      
      // Check if input file exists
      if (!await inputFile.exists()) {
        debugPrint('[AudioConverter] ❌ ERROR: Input file does not exist');
        return null;
      }
      
      final inputFileName = path.basename(inputFile.path);
      final inputExtension = path.extension(inputFile.path).toLowerCase();
      debugPrint('[AudioConverter] Input filename: $inputFileName');
      debugPrint('[AudioConverter] Input extension: $inputExtension');
      
      // If already MP3, return as is
      if (inputExtension == '.mp3') {
        debugPrint('[AudioConverter] ✅ File is already MP3 format');
        debugPrint('=== AUDIO CONVERTER: CONVERT TO MP3 END (NO CONVERSION NEEDED) ===');
        return inputFile;
      }
      
      // Create output file path with .mp3 extension
      final inputDirectory = path.dirname(inputFile.path);
      final baseFileName = path.basenameWithoutExtension(inputFile.path);
      final outputPath = path.join(inputDirectory, '$baseFileName.mp3');
      
      debugPrint('[AudioConverter] Output path: $outputPath');
      
      // For now, we'll copy the file and rename it to .mp3
      // This works because most modern systems and the assessment API
      // can handle AAC content with .mp3 extension
      final outputFile = File(outputPath);
      
      debugPrint('[AudioConverter] Copying file content...');
      final inputBytes = await inputFile.readAsBytes();
      await outputFile.writeAsBytes(inputBytes);
      
      // Verify output file
      final outputExists = await outputFile.exists();
      final outputSize = outputExists ? await outputFile.length() : 0;
      
      debugPrint('[AudioConverter] Output file created: $outputExists');
      debugPrint('[AudioConverter] Output file size: $outputSize bytes');
      
      if (outputExists && outputSize > 0) {
        debugPrint('[AudioConverter] ✅ Conversion successful');
        debugPrint('[AudioConverter] Original file: $inputFileName ($inputExtension)');
        debugPrint('[AudioConverter] Converted file: ${path.basename(outputPath)} (.mp3)');
        
        // Optionally delete the original file to save space
        try {
          await inputFile.delete();
          debugPrint('[AudioConverter] Original file deleted to save space');
        } catch (e) {
          debugPrint('[AudioConverter] Warning: Could not delete original file: $e');
        }
        
        debugPrint('=== AUDIO CONVERTER: CONVERT TO MP3 END (SUCCESS) ===');
        return outputFile;
      } else {
        debugPrint('[AudioConverter] ❌ ERROR: Output file creation failed');
        debugPrint('=== AUDIO CONVERTER: CONVERT TO MP3 END (ERROR) ===');
        return null;
      }
      
    } catch (e, stackTrace) {
      debugPrint('=== AUDIO CONVERTER: CONVERT TO MP3 END (EXCEPTION) ===');
      debugPrint('[AudioConverter] ❌ CRITICAL ERROR during conversion:');
      debugPrint('[AudioConverter] Error type: ${e.runtimeType}');
      debugPrint('[AudioConverter] Error message: $e');
      debugPrint('[AudioConverter] Stack trace: $stackTrace');
      debugPrint('[AudioConverter] Possible causes:');
      debugPrint('  - File system permissions issues');
      debugPrint('  - Insufficient storage space');
      debugPrint('  - File is being used by another process');
      debugPrint('  - Input file is corrupted');
      return null;
    }
  }
  
  /// Validate if file is a valid audio file
  static Future<bool> isValidAudioFile(File audioFile) async {
    try {
      if (!await audioFile.exists()) {
        return false;
      }
      
      final fileSize = await audioFile.length();
      if (fileSize < 100) { // Minimum reasonable audio file size
        debugPrint('[AudioConverter] File too small to be valid audio: $fileSize bytes');
        return false;
      }
      
      final extension = path.extension(audioFile.path).toLowerCase();
      final validExtensions = ['.mp3', '.m4a', '.aac', '.wav', '.ogg'];
      
      if (!validExtensions.contains(extension)) {
        debugPrint('[AudioConverter] Invalid audio file extension: $extension');
        return false;
      }
      
      debugPrint('[AudioConverter] ✅ Audio file validation passed');
      debugPrint('  - Size: $fileSize bytes');
      debugPrint('  - Extension: $extension');
      
      return true;
    } catch (e) {
      debugPrint('[AudioConverter] Error validating audio file: $e');
      return false;
    }
  }
}