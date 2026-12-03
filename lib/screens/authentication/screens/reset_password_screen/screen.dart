import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/providers/auth_viewmodel.dart';
import 'package:kudu/screens/authentication/shared_widgets/kudu_auth_scaffold.dart';
import 'package:provider/provider.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String otp;
  const ResetPasswordScreen({required this.otp, super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateConfirmPassword(String? input) {
    if (input == null || input.isEmpty) return "Please confirm your password";
    if (input != _passwordController.text) return "Passwords do not match";
    return null;
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Provider.of<AuthViewmodel>(context, listen: false).resetPassword(
      context: context,
      otpCode: widget.otp,
      newPassword: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return KuduAuthScaffold(
      title: "Set new\npassword",
      subtitle: "Choose a strong password for your account.",
      onBack: () => const SignInScreenRoute().go(context),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: KuduSpacing.sm),
            KuduTextField(
              hint: "New Password",
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.length < 6)
                  ? "At least 6 characters"
                  : null,
            ),
            const SizedBox(height: KuduSpacing.md),
            KuduTextField(
              hint: "Confirm Password",
              controller: _confirmPasswordController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: _validateConfirmPassword,
            ),
            const SizedBox(height: KuduSpacing.xl),
            KuduButton(
              label: "Reset Password",
              variant: KuduButtonVariant.primary,
              size: KuduButtonSize.lg,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
