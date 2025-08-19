import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/routing/routes.dart';
import '../view_model/reset_password_success_view_model.dart';

class ResetPasswordSuccessScreen extends StatelessWidget {
  const ResetPasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<ResetPasswordSuccessViewModel>();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(35,150,35,0),
        child: Column(
          children: [
            Icon(Icons.check_circle, size: 72, color: AppColors.primary),
            const SizedBox(height:24),
            Text('Password Updated', 
              style: AppTextStyles.h4(context).copyWith(
                color: AppColors.primary,
              )
            ),
            const SizedBox(height:12),
            Text('Your password has been reset successfully. Use it to log in.', textAlign: TextAlign.center, style: AppTextStyles.bodyM(context)),
            const SizedBox(height:40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: ()=> context.go(AppRoutes.login),
                child: const Text('Back to login'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
