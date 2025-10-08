import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/ui/forgot_password/view_model/forgot_password_view_model.dart';
import 'package:agapai/ui/core/widgets/success_dialog.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^\S+@\S+.[\w-]+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  final _emailCtl = TextEditingController();

  @override
  void dispose() {
    _emailCtl.dispose();
    super.dispose();
  }

  Future<void> _submit(ForgotPasswordViewModel vm) async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    await vm.sendReset(_emailCtl.text.trim());
    if (!mounted) return;
    if (vm.sent) {
      // Show success dialog with option to continue
      await SuccessDialog.show(
        context,
        title: 'Code Sent!',
        message:
            'We\'ve sent a 6-digit verification code to ${_emailCtl.text.trim()}. Please check your email.',
        icon: Icons.mark_email_read,
        onOk: () {
          // Navigate to code entry screen with email
          context.go(AppRoutes.resetPasswordCode, extra: _emailCtl.text.trim());
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 50),
                // Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new),
                      color: AppColors.primary,
                      onPressed: () => context.go(AppRoutes.login),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 35.0, vertical: 100.0),
                  child: Column(
                    children: [
                      // Title
                      Text(
                        'Forgot Password?',
                        style: AppTextStyles.h4(context).copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Enter your email below. We will send\nyou a code to confirm your identity.',
                        style: AppTextStyles.bodyM(context),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      Consumer<ForgotPasswordViewModel>(
                        builder: (context, vm, _) => TextFormField(
                          controller: _emailCtl,
                          decoration: const InputDecoration(labelText: 'Email'),
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                          enabled: !vm.isBusy,
                          autofillHints: const [AutofillHints.email],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Consumer<ForgotPasswordViewModel>(
                        builder: (context, vm, _) => SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: vm.isBusy ? null : () => _submit(vm),
                            child: vm.isBusy
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : const Text('Send code'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.login),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Back to login',
                          style: AppTextStyles.labelM(context).copyWith(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      // Error message
                      Consumer<ForgotPasswordViewModel>(
                        builder: (context, vm, _) {
                          if (vm.error != null) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(
                                vm.error!,
                                style: AppTextStyles.labelS(context).copyWith(
                                  color: Colors.red,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
