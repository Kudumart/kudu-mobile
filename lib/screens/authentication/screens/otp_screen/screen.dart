import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/providers/auth_viewmodel.dart';
import 'package:kudu/screens/authentication/shared_widgets/alternate_auth_option.dart';
import 'package:kudu/screens/authentication/shared_widgets/kudu_auth_scaffold.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class VerifyOTPScreen extends StatefulWidget {
  final bool useForgotPasswordFlow;
  const VerifyOTPScreen({this.useForgotPasswordFlow = true, super.key});

  @override
  State<VerifyOTPScreen> createState() => _VerifyOTPScreenState();
}

class _VerifyOTPScreenState extends State<VerifyOTPScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _code = '';

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_code.length < 6) return;
    Provider.of<AuthViewmodel>(context, listen: false).otpVerification(
      context: context,
      otpCode: _code,
      useForgotPasswordFlow: widget.useForgotPasswordFlow,
    );
  }

  void _handleResend() {
    Provider.of<AuthViewmodel>(context, listen: false)
        .resendVerificationEmail(context: context);
  }

  @override
  Widget build(BuildContext context) {
    return KuduAuthScaffold(
      title: "Verify\nyour code",
      subtitle: "Enter the 6-digit code sent to your email.",
      footer: const AlternateAuthOption.loginOnForgotPassword(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: KuduSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final width =
                    ((constraints.maxWidth - (gap * 5)) / 6).clamp(38.0, 52.0);
                return PinCodeTextField(
                  appContext: context,
                  length: 6,
                  enablePinAutofill: true,
                  keyboardType: TextInputType.number,
                  cursorColor: KuduColors.primary,
                  textStyle: KuduTypography.headlineMedium.copyWith(
                    color: KuduColors.ink,
                  ),
                  separatorBuilder: (_, __) => const SizedBox(width: gap),
                  validator: (v) => (v == null || v.length < 6)
                      ? "Enter all 6 digits"
                      : null,
                  onChanged: (value) => _code = value,
                  onCompleted: (value) {
                    _code = value;
                    _handleSubmit();
                  },
                  pinTheme: PinTheme(
                    fieldHeight: 54,
                    fieldWidth: width,
                    shape: PinCodeFieldShape.box,
                    borderRadius: KuduRadii.circular(KuduRadii.lg),
                    borderWidth: 1.4,
                    activeFillColor: KuduColors.surfaceMuted,
                    selectedFillColor: KuduColors.primarySoft,
                    inactiveFillColor: KuduColors.surfaceMuted,
                    selectedColor: KuduColors.primary,
                    activeColor: KuduColors.navy,
                    inactiveColor: Colors.transparent,
                  ),
                  enableActiveFill: true,
                );
              },
            ),
            const SizedBox(height: KuduSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Didn't receive the code? ",
                  style: KuduTypography.bodySmall.copyWith(
                    color: KuduColors.muted,
                  ),
                ),
                KuduPressable(
                  onTap: _handleResend,
                  pressedScale: 0.95,
                  child: Text(
                    "Resend",
                    style: KuduTypography.labelMedium.copyWith(
                      color: KuduColors.ink,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: KuduSpacing.xl),
            KuduButton(
              label: "Verify Code",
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
