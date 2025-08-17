import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://dlxxjqyutipdepvhgdre.supabase.co';
const supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRseHhqcXl1dGlwZGVwdmhnZHJlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ5ODQxODMsImV4cCI6MjA3MDU2MDE4M30.d07-r43gixD_g0EvtjwStJzmiVTZXmnZIUBt-Tn0Ufc";

void main() async {
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  
  final client = Supabase.instance.client;
  
  try {
    print('Testing signup...');
    final response = await client.auth.signUp(
      email: 'test@example.com',
      password: 'password123',
    );
    
    if (response.user != null) {
      print('SUCCESS: User created with ID: ${response.user!.id}');
      print('Session: ${response.session != null ? "Yes" : "No"}');
    } else {
      print('FAILED: No user returned');
    }
    
  } on AuthException catch (e) {
    print('AUTH ERROR: ${e.message}');
  } catch (e) {
    print('GENERAL ERROR: $e');
  }
}
