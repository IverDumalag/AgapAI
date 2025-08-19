import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:agapai/routing/routes.dart';

import 'package:agapai/ui/verify/view_model/check_mail_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';

class CheckMailScreen extends StatelessWidget {
  const CheckMailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CheckMailViewModel>();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(35, 150, 35, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Check Your Mail', style: AppTextStyles.h5(context)),
            const SizedBox(height: 12),
            Text(
              'Open your email and click the verification link to complete your sign-up.',
              style: AppTextStyles.bodyM(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // Email icon
            SizedBox(
              height: 96,
              child: Image.asset('assets/images/icon_email.png'),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: vm.isBusy ? null : vm.openEmailApp,
                child: vm.isBusy
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Open email app'),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: vm.isBusy ? null : () => context.go(AppRoutes.login),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: const Text("Skip, I'll confirm later"),
              ),
            ),
            const SizedBox(height: 50),

            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "Didn't get it? Check your spam folder, or ",
                  style: AppTextStyles.bodyM(context),
                ),
                TextButton(
                  onPressed: vm.isBusy ? null : () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'try a different email',
                    style: AppTextStyles.labelL(context).copyWith(
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
