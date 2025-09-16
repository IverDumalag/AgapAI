import 'package:flutter/material.dart';
import 'routing/router.dart';
import 'ui/core/themes/theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/init_service.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppServices();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AgapAI',
      debugShowCheckedModeBanner: false,
      routerConfig: goRouter,
      theme: AppTheme.light(),
    );
  }
}
