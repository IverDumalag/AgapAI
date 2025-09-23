import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkAuthAndRedirect();
  }

  Future<void> _checkAuthAndRedirect() async {
    try {
      // Give some time for Supabase to initialize auth state
      await Future.delayed(const Duration(milliseconds: 1000));

      if (!mounted) return;

      final isAuthenticated = _authService.isAuthenticated;

      if (isAuthenticated) {
        // User is logged in, go to home
        context.go(AppRoutes.home);
      } else {
        // User is not logged in, go to landing
        context.go(AppRoutes.landing);
      }
    } catch (e) {
      print('Auth check error: $e');
      if (mounted) {
        // On error, default to landing page
        context.go(AppRoutes.landing);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo or icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.psychology,
                size: 64,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'AgapAI',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'AI-Powered Learning Assistant',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.gray,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
