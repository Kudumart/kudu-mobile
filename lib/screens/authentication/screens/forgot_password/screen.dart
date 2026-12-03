import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/utils/input_validators.dart';
import 'package:kudu/providers/auth_viewmodel.dart';
import 'package:kudu/screens/authentication/shared_widgets/alternate_auth_option.dart';
import 'package:kudu/screens/authentication/shared_widgets/kudu_auth_scaffold.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Provider.of<AuthViewmodel>(context, listen: false).forgotPassword(
      context: context,
      email: _emailController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KuduAuthScaffold(
      title: "Forgot\npassword?",
      subtitle: "We'll send a verification code to your email.",
      footer: const AlternateAuthOption.loginOnForgotPassword(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: KuduSpacing.sm),
            KuduTextField(
              hint: "Email",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: InputValidator.validateEmail,
            ),
            const SizedBox(height: KuduSpacing.lg),
            KuduButton(
              label: "Send Reset Code",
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
