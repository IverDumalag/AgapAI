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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final isSmallScreen = screenHeight < 700;
            
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 35,
                vertical: isSmallScreen ? 20 : 50,
              ),
              child: Column(
                children: [
                  // Logo
                  Image.asset(
                    'assets/images/logo_blue_landscape.png',
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(flex: 1),
                  // Illustration with responsive height
                  Image.asset(
                    'assets/images/image_landing_page.png',
                    height: isSmallScreen ? screenHeight * 0.25 : 200,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(flex: 1),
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
                  const Spacer(flex: 1),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.push(AppRoutes.login),
                      child: const Text('Log in'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.push(AppRoutes.register),
                      child: const Text('Create new account'),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 20 : 50),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}