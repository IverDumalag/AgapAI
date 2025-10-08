import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:agapai/routing/routes.dart';
import 'package:agapai/ui/verify/view_model/verify_view_model.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ctls = List.generate(6, (_) => TextEditingController());
  final _nodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _ctls) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  // Raw keyboard listeners removed to prevent keyboard dismissal on mobile.

  String _code() => _ctls.map((c) => c.text.trim()).join();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VerifyViewModel>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 100, 35, 35),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Title
                Text('Verify Code',
                    style: AppTextStyles.h4(context).copyWith(
                      color: AppColors.primary,
                    )),
                const SizedBox(height: 12),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyles.bodyM(context),
                    children: [
                      const TextSpan(text: 'Enter the 6-digit code sent to\n'),
                      TextSpan(
                        text: vm.email,
                        style: AppTextStyles.bodyM(context)
                            .copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

                // OTP boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (i) {
                    return SizedBox(
                      width: 50,
                      height: 56,
                      child: Focus(
                        onKeyEvent: (node, event) {
                          if (event.logicalKey.keyLabel == 'Backspace' &&
                              event is KeyDownEvent) {
                            if (_ctls[i].text.isEmpty && i > 0) {
                              _ctls[i - 1].clear();
                              _nodes[i - 1].requestFocus();
                              return KeyEventResult.handled;
                            }
                          }
                          return KeyEventResult.ignored;
                        },
                        child: Consumer<VerifyViewModel>(
                          builder: (context, vm, child) => TextField(
                            controller: _ctls[i],
                            focusNode: _nodes[i],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            textInputAction: i < 5
                                ? TextInputAction.next
                                : TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            maxLength: 1,
                            decoration: InputDecoration(
                              counterText: '',
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: vm.hasError
                                        ? Colors.red
                                        : Theme.of(context)
                                            .colorScheme
                                            .outlineVariant),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: vm.hasError
                                        ? Colors.red
                                        : Theme.of(context).colorScheme.primary,
                                    width: 2),
                              ),
                            ),
                            onChanged: (v) {
                              if (vm.hasError) vm.setError(false);
                              // move focus
                              if (v.isEmpty && i > 0) {
                                _nodes[i - 1].requestFocus();
                              } else if (v.isNotEmpty && i < 5) {
                                _nodes[i + 1].requestFocus();
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 50),

                // Verify button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: vm.isBusy
                        ? null
                        : () async {
                            final code = _code();
                            if (code.length != 6) {
                              vm.setError(true);
                              // Show error snackbar for invalid input
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.error, color: Colors.white),
                                      SizedBox(width: 8),
                                      Text(
                                          'Please enter a complete 6-digit code'),
                                    ],
                                  ),
                                  backgroundColor: Colors.red,
                                  duration: Duration(seconds: 3),
                                ),
                              );
                              return;
                            }
                            final ok = await vm.verify(code);
                            if (!ok && context.mounted && vm.error != null) {
                              // Show error snackbar for verification failure
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.error, color: Colors.white),
                                      SizedBox(width: 8),
                                      Expanded(child: Text(vm.error!)),
                                    ],
                                  ),
                                  backgroundColor: Colors.red,
                                  duration: Duration(seconds: 4),
                                ),
                              );
                            } else if (ok && context.mounted) {
                              context.go(AppRoutes.login);
                            }
                          },
                    child: vm.isBusy
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Verify'),
                  ),
                ),

                const SizedBox(height: 30),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive OTP? ",
                      style: AppTextStyles.bodyM(context),
                    ),
                    TextButton(
                      onPressed: (vm.isBusy || !vm.canResend)
                          ? null
                          : () async {
                              // Reset errors before attempting resend
                              vm.setError(false);

                              await vm.resendCode();

                              // Only clear fields and show success if resend was successful
                              if (context.mounted && vm.resendSuccess) {
                                // Clear input fields after successful resend
                                for (final c in _ctls) {
                                  c.clear();
                                }
                                if (_nodes.isNotEmpty) {
                                  _nodes.first.requestFocus();
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.check_circle,
                                            color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                            'Verification code sent successfully!'),
                                      ],
                                    ),
                                    backgroundColor: Colors.green,
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              } else if (context.mounted &&
                                  vm.hasError &&
                                  vm.error != null) {
                                // Show error snackbar when resend fails
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.error, color: Colors.white),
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
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        vm.canResend
                            ? 'Resend code'
                            : 'Resend code (${vm.resendCountdown}s)',
                        style: AppTextStyles.labelL(context).copyWith(
                          color: (vm.canResend && !vm.isBusy)
                              ? AppColors.primary
                              : Colors.grey,
                          decoration: (vm.canResend && !vm.isBusy)
                              ? TextDecoration.underline
                              : null,
                        ),
                      ),
                    ),
                    // Show success message when resend is successful
                    if (vm.resendSuccess) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Code sent successfully!',
                        style: AppTextStyles.labelS(context).copyWith(
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
