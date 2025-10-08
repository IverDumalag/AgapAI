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
import 'package:agapai/ui/core/utils/validation_utils.dart';
import 'package:agapai/ui/legal/widgets/terms_of_service_screen.dart';
import 'package:agapai/ui/legal/widgets/privacy_policy_screen.dart';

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

  String? _validateConfirm(String? value) {
    return ValidationUtils.validateConfirmPassword(value, _passwordCtl.text);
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                                    validator:
                                        ValidationUtils.validateFirstName,
                                    onChanged: vm.setFirstName,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r"[A-Za-z'-]")),
                                      LengthLimitingTextInputFormatter(30),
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
                                    validator: ValidationUtils.validateLastName,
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
                                validator: ValidationUtils.validateFirstName,
                                onChanged: vm.setFirstName,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[A-Za-z'-]")),
                                  LengthLimitingTextInputFormatter(30),
                                ],
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'Last Name',
                                ),
                                validator: ValidationUtils.validateLastName,
                                onChanged: vm.setLastName,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[A-Za-z'-]")),
                                  LengthLimitingTextInputFormatter(30),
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
                        validator: ValidationUtils.validateEmail,
                        onChanged: vm.setEmail,
                      ),
                      const SizedBox(height: 20),
                      // Username
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'Username'),
                        validator: ValidationUtils.validateUsername,
                        onChanged: vm.setUsername,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r"[A-Za-z0-9]")),
                          LengthLimitingTextInputFormatter(30),
                        ],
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
                        validator: ValidationUtils.validatePassword,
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
                                              ..onTap = () {
                                                _showTermsDialog(context);
                                              },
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
                                              ..onTap = () {
                                                _showPrivacyDialog(context);
                                              },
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
                            onPressed: () => Navigator.pop(context),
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

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Terms of Service',
                      style: AppTextStyles.titleM(context).copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: const TermsOfServiceContent(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Privacy Policy',
                      style: AppTextStyles.titleM(context).copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: const PrivacyPolicyContent(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
