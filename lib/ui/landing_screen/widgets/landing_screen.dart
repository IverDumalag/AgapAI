import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                'assets/images/logo_blue_landscape.png',
                height: 40,
                fit: BoxFit.contain,
              ),
              const SizedBox(height:100),
              // Illustration / hero image
              Center(
                child: Image.asset(
                  'assets/images/image_landing_page.png',
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 100),
              Text(
                'Welcome to AgapAI!',
                style: AppTextStyles.h5(context).copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Learn smarter by scanning, summarizing, and speaking your way to better understanding.',
                style: AppTextStyles.bodyM(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go(AppRoutes.login),
                  child: const Text('Log in'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go(AppRoutes.register),
                  child: const Text('Sign up'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
