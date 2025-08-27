import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:agapai/routing/routes.dart';
import 'package:flutter/services.dart';
import 'package:agapai/ui/register/view_model/register_view_model.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/widgets/success_dialog.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtl = TextEditingController();
  final _confirmCtl = TextEditingController();
  bool _showPassword = false;
  bool _showConfirm = false;
  bool _agree = false; // terms acceptance

  // Inline legal modal removed; dedicated screens now handle full legal text.

  String? _validateUsername(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Username is required';
    if (v.length < 3) return 'Username must be at least 3 characters';
    return null;
  }

  String? _validateFirstName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'First name is required';
    if (v.length < 2) return 'First name must be at least 2 characters';
    return null;
  }

  String? _validateLastName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Last name is required';
    if (v.length < 2) return 'Last name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^\S+@\S+\.[\w-]+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  String? _validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirm(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please confirm your password';
    if (v != _passwordCtl.text) return 'Passwords do not match';
    return null;
  }

  @override
  void dispose() {
    _passwordCtl.dispose();
    _confirmCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();

    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 50.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new),
                    color: AppColors.primary,
                    onPressed: () => context.go(AppRoutes.login),
                  ),
                ),
                // Title
                Text(
                  'Create Account',
                  style: AppTextStyles.h4(context).copyWith(
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Fill in your details to start your\n AgapAI learning journey.',
                  style: AppTextStyles.bodyM(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 50),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 35.0),
                  child: Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >=
                              520; // arbitrary breakpoint
                          if (wide) {
                            return Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(
                                      labelText: 'First Name',
                                    ),
                                    validator: _validateFirstName,
                                    onChanged: vm.setFirstName,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r"[A-Za-z' -]")),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(
                                      labelText: 'Last Name',
                                      counterText: '',
                                    ),
                                    validator: _validateLastName,
                                    onChanged: vm.setLastName,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r"[A-Za-z' -]")),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }
                          // Stacked for narrow widths
                          return Column(
                            children: [
                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'First Name',
                                ),
                                validator: _validateFirstName,
                                onChanged: vm.setFirstName,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[A-Za-z' -]")),
                                ],
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'Last Name',
                                ),
                                validator: _validateLastName,
                                onChanged: vm.setLastName,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[A-Za-z' -]")),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      // Email
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                        onChanged: vm.setEmail,
                      ),
                      const SizedBox(height: 20),
                      // Username
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'Username'),
                        validator: _validateUsername,
                        onChanged: vm.setUsername,
                      ),
                      const SizedBox(height: 20),
                      // Password
                      TextFormField(
                        controller: _passwordCtl,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(_showPassword
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _showPassword = !_showPassword),
                          ),
                        ),
                        obscureText: !_showPassword,
                        validator: _validatePassword,
                        onChanged: vm.setPassword,
                      ),
                      const SizedBox(height: 20),
                      // Confirm Password
                      TextFormField(
                        controller: _confirmCtl,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          suffixIcon: IconButton(
                            icon: Icon(_showConfirm
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _showConfirm = !_showConfirm),
                          ),
                        ),
                        obscureText: !_showConfirm,
                        validator: _validateConfirm,
                        onChanged: vm.setConfirmPassword,
                      ),
                      const SizedBox(height: 20),
                      // Terms & Privacy checkbox (with validation via FormField)
                      FormField<bool>(
                        initialValue: _agree,
                        validator: (v) => (v ?? false)
                            ? null
                            : 'You must agree before signing up',
                        builder: (state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: state.value ?? false,
                                    onChanged: (val) {
                                      setState(() {
                                        _agree = val ?? false;
                                        state.didChange(_agree);
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: AppTextStyles.bodyM(context)
                                            .copyWith(
                                                color: AppColors.textDark),
                                        children: [
                                          const TextSpan(
                                              text:
                                                  'I have read and agree to the '),
                                          TextSpan(
                                            text: 'Terms of Service',
                                            style: const TextStyle(
                                                color: AppColors.primary,
                                                decoration:
                                                    TextDecoration.underline,
                                                fontWeight: FontWeight.w600),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () =>
                                                  context.push(AppRoutes.terms),
                                          ),
                                          const TextSpan(text: ' and '),
                                          TextSpan(
                                            text: 'Privacy Policy',
                                            style: const TextStyle(
                                                color: AppColors.primary,
                                                decoration:
                                                    TextDecoration.underline,
                                                fontWeight: FontWeight.w600),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () => context
                                                  .push(AppRoutes.privacy),
                                          ),
                                          const TextSpan(text: '.'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (state.hasError)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 12, top: 4),
                                  child: Text(state.errorText!,
                                      style: AppTextStyles.labelS(context)
                                          .copyWith(color: Colors.red)),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 28),

                      // Create account button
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
                                  final ok = await context
                                      .read<RegisterViewModel>()
                                      .register();
                                  if (ok && context.mounted) {
                                    final email =
                                        context.read<RegisterViewModel>().email;

                                    // Option 1: Show success dialog (more prominent)
                                    await SuccessDialog.show(
                                      context,
                                      title: 'Account Created!',
                                      message:
                                          'We\'ve sent a verification code to $email. Please check your email to verify your account.',
                                      icon: Icons.mark_email_read,
                                      onOk: () {
                                        context.go(AppRoutes.verifyEmail,
                                            extra: email);
                                      },
                                    );

                                    // Option 2: Show snackbar (less intrusive)
                                    // ScaffoldMessenger.of(context).showSnackBar(
                                    //   SnackBar(
                                    //     content: Row(
                                    //       children: [
                                    //         Icon(Icons.email, color: Colors.white),
                                    //         SizedBox(width: 8),
                                    //         Expanded(
                                    //           child: Text('Verification code sent to $email'),
                                    //         ),
                                    //       ],
                                    //     ),
                                    //     backgroundColor: Colors.green,
                                    //     duration: Duration(seconds: 3),
                                    //   ),
                                    // );
                                    // context.go(AppRoutes.verifyEmail, extra: email);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(context
                                                  .read<RegisterViewModel>()
                                                  .error ??
                                              "Unknown error")),
                                    );
                                  }
                                },
                          child: vm.isBusy
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Sign Up'),
                        ),
                      ),

                      const SizedBox(height: 40),
                      // Already have account
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Have an account? ',
                              style: AppTextStyles.bodyM(context)),
                          TextButton(
                            onPressed: () => context.go(AppRoutes.login),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 0),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Login',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
