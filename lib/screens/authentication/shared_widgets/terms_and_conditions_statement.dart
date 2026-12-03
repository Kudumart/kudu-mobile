import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';

class TermsAndConditionsStatement extends StatelessWidget {
  const TermsAndConditionsStatement({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: "Signing up for a KuduMart account means you agree to the ",
        style: KuduTypography.bodySmall.copyWith(
          color: KuduColors.muted,
          height: 1.55,
        ),
        children: [
          TextSpan(
            text: "Privacy Policy",
            recognizer: TapGestureRecognizer()
              ..onTap = () => const PrivacyPolicyScreenRoute().push(context),
            style: KuduTypography.bodySmall.copyWith(
              color: KuduColors.ink,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: KuduColors.ink,
              height: 1.55,
            ),
          ),
          const TextSpan(text: " and "),
          TextSpan(
            text: "Terms of Service",
            recognizer: TapGestureRecognizer()
              ..onTap =
                  () => const TermsAndConditionsScreenRoute().push(context),
            style: KuduTypography.bodySmall.copyWith(
              color: KuduColors.ink,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: KuduColors.ink,
              height: 1.55,
            ),
          ),
          const TextSpan(text: "."),
        ],
      ),
    );
  }
}
