import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/utils/input_validators.dart';
import 'package:kudu/models/enums_and_extensions.dart';
import 'package:kudu/providers/auth_viewmodel.dart';
import 'package:kudu/screens/authentication/shared_widgets/alternate_auth_option.dart';
import 'package:kudu/screens/authentication/shared_widgets/kudu_auth_scaffold.dart';
import 'package:kudu/screens/authentication/shared_widgets/terms_and_conditions_statement.dart';
import 'package:provider/provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      Provider.of<AuthViewmodel>(context, listen: false).login(
        context: context,
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return KuduAuthScaffold(
      title: "Welcome\nback",
      footer: const AlternateAuthOption.createAccount(
        userType: UserType.customer,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: KuduSpacing.xs),
            // Social sign in pill at top (matches reference card)
            KuduButton(
              label: "Sign in with Google",
              variant: KuduButtonVariant.outline,
              size: KuduButtonSize.lg,
              leadingWidget: SvgPicture.asset(
                AppUiIcon.google,
                width: 20,
                height: 20,
              ),
              onPressed: () {
                Provider.of<AuthViewmodel>(context, listen: false)
                    .signInWithGoogle(context);
              },
            ),
            const SizedBox(height: KuduSpacing.lg),
            const KuduOrDivider(),
            const SizedBox(height: KuduSpacing.lg),

            // Soft-grey pill inputs
            KuduTextField(
              hint: "Email",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: InputValidator.validateEmail,
            ),
            const SizedBox(height: KuduSpacing.md),
            KuduTextField(
              hint: "Password",
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? "Password is required" : null,
            ),
            const SizedBox(height: KuduSpacing.md),

            Align(
              alignment: Alignment.centerRight,
              child: KuduPressable(
                onTap: () => const ForgotPasswordScreenRoute().push(context),
                pressedScale: 0.96,
                child: Text(
                  "Forgot password?",
                  style: KuduTypography.labelMedium.copyWith(
                    color: KuduColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: KuduSpacing.lg),

            KuduButton(
              label: "Sign in",
              variant: KuduButtonVariant.primary,
              size: KuduButtonSize.lg,
              onPressed: _handleSignIn,
            ),
            const SizedBox(height: KuduSpacing.lg),
            const TermsAndConditionsStatement(),
          ],
        ),
      ),
    );
  }
}
