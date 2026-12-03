import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/models/enums_and_extensions.dart';
import 'package:kudu/providers/auth_viewmodel.dart';
import 'package:kudu/screens/authentication/shared_widgets/alternate_auth_option.dart';
import 'package:kudu/screens/authentication/shared_widgets/kudu_auth_scaffold.dart';
import 'package:kudu/screens/authentication/shared_widgets/terms_and_conditions_statement.dart';
import 'package:provider/provider.dart';

class SignUpOptionsScreen extends StatefulWidget {
  final UserType userType;
  const SignUpOptionsScreen(this.userType, {super.key});

  @override
  State<SignUpOptionsScreen> createState() => _SignUpOptionsScreenState();
}

class _SignUpOptionsScreenState extends State<SignUpOptionsScreen> {
  late UserType _selectedType = widget.userType == UserType.vendor
      ? UserType.vendor
      : UserType.customer;

  @override
  Widget build(BuildContext context) {
    final isVendor = _selectedType == UserType.vendor;

    return KuduAuthScaffold(
      title: isVendor ? "Create a\nvendor account" : "Create an\naccount",
      footer: Column(
        children: [
          const AlternateAuthOption.login(),
          const SizedBox(height: KuduSpacing.md),
          KuduPressable(
            onTap: () => const ReAskVerificationCodeScreenRoute().push(context),
            child: Text(
              "Need to verify your email?",
              style: KuduTypography.bodySmall.copyWith(
                color: KuduColors.muted,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: KuduSpacing.xs),
          KuduSegmentedControl<UserType>(
            items: const [
              (UserType.customer, "Shop as Buyer"),
              (UserType.vendor, "Sell as Vendor"),
            ],
            selected: _selectedType,
            onChanged: (value) => setState(() => _selectedType = value),
          ),
          const SizedBox(height: KuduSpacing.xl),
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
          KuduButton(
            label: "Continue with Email",
            variant: KuduButtonVariant.primary,
            size: KuduButtonSize.lg,
            leadingIcon: Icons.mail_outline_rounded,
            onPressed: () => SignUpScreenRoute(_selectedType).push(context),
          ),
          const SizedBox(height: KuduSpacing.lg),
          const TermsAndConditionsStatement(),
        ],
      ),
    );
  }
}
