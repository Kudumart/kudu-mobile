import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';

import '../../../models/enums_and_extensions.dart';

class AlternateAuthOption extends StatelessWidget {
  final UserType userType;
  final String _actionButtonText;
  final String _introText;
  final bool _signInOnPressedActionButton;

  const AlternateAuthOption.login({super.key})
      : _actionButtonText = "Log in here",
        userType = UserType.unknown,
        _introText = "Have an account?",
        _signInOnPressedActionButton = true;

  const AlternateAuthOption.createAccount({required this.userType, super.key})
      : _actionButtonText = "Sign up here",
        _signInOnPressedActionButton = false,
        _introText = "Don't have an account?";

  const AlternateAuthOption.loginOnForgotPassword({super.key})
      : _actionButtonText = "Log in here",
        userType = UserType.unknown,
        _introText = "Remember your password?",
        _signInOnPressedActionButton = true;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _introText,
          style: KuduTypography.bodyMedium.copyWith(
            color: KuduColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 6),
        KuduPressable(
          onTap: () => _onPressedActionButton(context),
          pressedScale: 0.95,
          child: Text(
            _actionButtonText,
            style: KuduTypography.bodyMedium.copyWith(
              color: KuduColors.ink,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: KuduColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  void _onPressedActionButton(BuildContext context) {
    if (_signInOnPressedActionButton) {
      const SignInScreenRoute().push(context);
      return;
    }
    SignUpOptionsScreenRoute(userType).push(context);
  }
}
