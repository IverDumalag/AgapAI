import 'package:flutter/material.dart';
import 'routing/router.dart';
import 'ui/core/themes/theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://dlxxjqyutipdepvhgdre.supabase.co';
const supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRseHhqcXl1dGlwZGVwdmhnZHJlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ5ODQxODMsImV4cCI6MjA3MDU2MDE4M30.d07-r43gixD_g0EvtjwStJzmiVTZXmnZIUBt-Tn0Ufc";
void main() async {
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AgapAI',
      routerConfig: goRouter,
      theme: AppTheme.light(),
    );
  }
}
