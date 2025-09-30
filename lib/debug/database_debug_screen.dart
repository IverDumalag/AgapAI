import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseDebugScreen extends StatefulWidget {
  const DatabaseDebugScreen({Key? key}) : super(key: key);

  @override
  State<DatabaseDebugScreen> createState() => _DatabaseDebugScreenState();
}

class _DatabaseDebugScreenState extends State<DatabaseDebugScreen> {
  final DatabaseService _databaseService = DatabaseService();
  String _debugOutput = 'Debug output will appear here...';
  bool _isRunning = false;

  Future<void> _runDatabaseTests() async {
    setState(() {
      _isRunning = true;
      _debugOutput = 'Starting database tests...\n\n';
    });

    try {
      // Test 1: Check Supabase connection
      _addDebugOutput('=== TEST 1: SUPABASE CONNECTION ===');
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      _addDebugOutput('Supabase client initialized: ${supabase != null}');
      _addDebugOutput('Current user: ${user?.id ?? 'NULL - NOT AUTHENTICATED'}');
      _addDebugOutput('User email: ${user?.email ?? 'NULL'}');
      
      if (user == null) {
        _addDebugOutput('❌ ERROR: User not authenticated');
        _addDebugOutput('This is likely the main issue preventing saves');
        setState(() => _isRunning = false);
        return;
      }
      
      _addDebugOutput('✅ User authentication verified');
      _addDebugOutput('');

      // Test 2: Check categories table
      _addDebugOutput('=== TEST 2: CATEGORIES TABLE ===');
      try {
        final categories = await _databaseService.getCategories();
        _addDebugOutput('Categories fetched: ${categories.length}');
        for (var category in categories) {
          _addDebugOutput('  - ${category['category_name']} (ID: ${category['category_id']})');
        }
        _addDebugOutput('✅ Categories table accessible');
      } catch (e) {
        _addDebugOutput('❌ ERROR accessing categories table: $e');
        _addDebugOutput('This could indicate database permission issues');
      }
      _addDebugOutput('');

      // Test 3: Check Storage bucket
      _addDebugOutput('=== TEST 3: STORAGE BUCKET ===');
      try {
        final buckets = await supabase.storage.listBuckets();
        _addDebugOutput('Available buckets: ${buckets.length}');
        bool recordingsBucketExists = false;
        for (var bucket in buckets) {
          _addDebugOutput('  - ${bucket.name} (${bucket.public ? 'public' : 'private'})');
          if (bucket.name == 'Recordings') {
            recordingsBucketExists = true;
          }
        }
        
        if (recordingsBucketExists) {
          _addDebugOutput('✅ "Recordings" bucket exists');
        } else {
          _addDebugOutput('❌ ERROR: "Recordings" bucket not found');
          _addDebugOutput('This will cause audio upload failures');
        }
      } catch (e) {
        _addDebugOutput('❌ ERROR accessing storage: $e');
      }
      _addDebugOutput('');

      // Test 4: Check required tables exist
      _addDebugOutput('=== TEST 4: DATABASE TABLES ===');
      final requiredTables = ['sessions', 'session_history', 'session_history_scores', 'users'];
      
      for (String tableName in requiredTables) {
        try {
          final result = await supabase.from(tableName).select('*').limit(1);
          _addDebugOutput('✅ Table "$tableName" accessible (${result.length} sample rows)');
        } catch (e) {
          _addDebugOutput('❌ ERROR accessing table "$tableName": $e');
        }
      }

    } catch (e, stackTrace) {
      _addDebugOutput('❌ CRITICAL ERROR during testing: $e');
      _addDebugOutput('Stack trace: $stackTrace');
    }

    setState(() => _isRunning = false);
  }

  void _addDebugOutput(String message) {
    setState(() {
      _debugOutput += '$message\n';
    });
    debugPrint('[DatabaseDebug] $message');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Debug'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _isRunning ? null : _runDatabaseTests,
              child: _isRunning 
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 8),
                      Text('Running Tests...'),
                    ],
                  )
                : const Text('Run Database Tests'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugOutput,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}