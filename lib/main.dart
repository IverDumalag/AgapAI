import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'routing/router.dart';
import 'ui/core/themes/theme.dart';
import 'services/init_service.dart';
import 'services/global_audio_provider.dart';
import 'services/deep_link_handler.dart';
import 'ui/notifications/view_model/notification_view_model.dart';
import 'data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppServices();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final DeepLinkHandler _deepLinkHandler = DeepLinkHandler();

  @override
  void initState() {
    super.initState();
    // Delay initialization to ensure router is ready
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Wait a bit more to ensure everything is initialized
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        // Use the root navigator key's context
        final context = rootNavigatorKey.currentContext;
        if (context != null) {
          _deepLinkHandler.initialize(context);
        }
      }
    });
  }

  @override
  void dispose() {
    _deepLinkHandler.dispose();
    super.dispose();
  }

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
