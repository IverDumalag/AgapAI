import 'package:flutter/material.dart';
import 'routing/router.dart';
import 'ui/core/themes/theme.dart';

void main() {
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
