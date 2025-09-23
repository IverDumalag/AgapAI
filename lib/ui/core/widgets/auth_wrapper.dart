import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class AuthWrapper extends StatefulWidget {
  final Widget child;

  const AuthWrapper({
    super.key,
    required this.child,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkAuthenticationState();
  }

  Future<void> _checkAuthenticationState() async {
    try {
      // Give a small delay to ensure Supabase auth state is properly loaded
      await Future.delayed(const Duration(milliseconds: 500));

      final isAuthenticated = _authService.isAuthenticated;

      if (mounted) {
        setState(() {
          _isCheckingAuth = false;
        });

        // Redirect based on authentication state
        if (isAuthenticated) {
          // User is logged in, redirect to home
          context.go(AppRoutes.home);
        } else {
          // User is not logged in, redirect to landing
          context.go(AppRoutes.landing);
        }
      }
    } catch (e) {
      print('Auth check error: $e');
      if (mounted) {
        setState(() {
          _isCheckingAuth = false;
        });
        // On error, default to landing page
        context.go(AppRoutes.landing);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              SizedBox(height: 16),
              Text(
                'Loading...',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return widget.child;
  }
}
