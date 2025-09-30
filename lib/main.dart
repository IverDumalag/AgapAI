import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'routing/router.dart';
import 'ui/core/themes/theme.dart';
import 'services/init_service.dart';
import 'services/global_audio_provider.dart';
import 'ui/notifications/view_model/notification_view_model.dart';
import 'data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppServices();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GlobalAudioProvider()),
        ChangeNotifierProvider(create: (_) => NotificationViewModel(NotificationsService())),
      ],
      child: MaterialApp.router(
        title: 'AgapAI',
        debugShowCheckedModeBanner: false,
        routerConfig: goRouter,
        theme: AppTheme.light(),
        builder: (context, child) {
          return Stack(
            children: [
              // Main app content
              child!,
            ],
          );
        },
      ),
    );
  }
}
