import 'package:agapai/ui/core/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/routing/routes.dart';
import '../view_model/reset_password_new_view_model.dart';

class ResetPasswordNewScreen extends StatefulWidget {
  const ResetPasswordNewScreen({super.key});
  @override
  State<ResetPasswordNewScreen> createState() => _ResetPasswordNewScreenState();
}

class _ResetPasswordNewScreenState extends State<ResetPasswordNewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passCtl = TextEditingController();
  final _confirmCtl = TextEditingController();
  bool _show1 = false;
  bool _show2 = false;

  String? _validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirm(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please confirm your password';
    if (v != _passCtl.text) return 'Passwords do not match';
    return null;
  }

  @override
  void dispose() {
    _passCtl.dispose();
    _confirmCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ResetPasswordNewViewModel>();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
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
                      onPressed: () => context.go(AppRoutes.resetPasswordCode),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 35.0, vertical: 100.0),
                  child: Column(
                    children: [
                      Text(
                        'Create New Password',
                        style: AppTextStyles.h4(context).copyWith(
                          color: AppColors.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                          'Set a strong password you\'ll remember to finish resetting your account.',
                          style: AppTextStyles.bodyM(context),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 40),
                      TextFormField(
                        controller: _passCtl,
                        obscureText: !_show1,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          suffixIcon: IconButton(
                            icon: Icon(_show1
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () => setState(() => _show1 = !_show1),
                          ),
                        ),
                        validator: _validatePassword,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _confirmCtl,
                        obscureText: !_show2,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          suffixIcon: IconButton(
                            icon: Icon(_show2
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () => setState(() => _show2 = !_show2),
                          ),
                        ),
                        validator: _validateConfirm,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: vm.isBusy
                              ? null
                              : () async {
                                  final valid =
                                      _formKey.currentState?.validate() ??
                                          false;
                                  if (!valid) return;
                                  final ok = await vm.submit(
                                      _passCtl.text, _confirmCtl.text);
                                  if (ok && context.mounted) {
                                    context.go(AppRoutes.resetPasswordSuccess);
                                  } else if (!ok &&
                                      context.mounted &&
                                      vm.error != null) {
                                    // Show error snackbar when password update fails
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            Icon(Icons.error,
                                                color: Colors.white),
                                            SizedBox(width: 8),
                                            Expanded(child: Text(vm.error!)),
                                          ],
                                        ),
                                        backgroundColor: Colors.red,
                                        duration: Duration(seconds: 4),
                                      ),
                                    );
                                  }
                                },
                          child: vm.isBusy
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Save password'),
                        ),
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
