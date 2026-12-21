import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/utils/referral_code.dart';
import 'package:kudu/core/utils/input_validators.dart';
import 'package:kudu/models/enums_and_extensions.dart';
import 'package:kudu/providers/auth_viewmodel.dart';
import 'package:kudu/screens/authentication/shared_widgets/alternate_auth_option.dart';
import 'package:kudu/screens/authentication/shared_widgets/kudu_auth_scaffold.dart';
import 'package:kudu/screens/authentication/shared_widgets/terms_and_conditions_statement.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  final UserType userType;
  const SignUpScreen(this.userType, {super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _referralController = TextEditingController();
  String? _phoneNumber;

  late UserType _userType = widget.userType == UserType.vendor
      ? UserType.vendor
      : UserType.customer;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  String? _formatNumber(PhoneNumber? phoneNumber) {
    if (phoneNumber == null) return null;
    if (phoneNumber.number.startsWith('0')) {
      return "${phoneNumber.countryCode}${phoneNumber.number.substring(1)}";
    }
    return phoneNumber.completeNumber;
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_phoneNumber == null || _phoneNumber!.trim().isEmpty) {
      KuduToast.show(
        context,
        "Please enter a valid phone number",
        type: KuduToastType.error,
      );
      return;
    }

    Provider.of<AuthViewmodel>(context, listen: false).registerWithEmail(
      context: context,
      email: _emailController.text.trim(),
      password: _passwordController.text,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneNumber!,
      userType: _userType,
      referralCode: _referralController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return KuduAuthScaffold(
      title: "Create an\naccount",
      footer: Column(
        children: [
          const AlternateAuthOption.login(),
          const SizedBox(height: KuduSpacing.md),
          KuduPressable(
            onTap: () => const ReAskVerificationCodeScreenRoute().push(context),
            child: Text(
              "Verify your Email",
              style: KuduTypography.bodySmall.copyWith(
                color: KuduColors.muted,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: KuduSpacing.xs),
            // Google pill button at top (matches reference)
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

            // Buyer / Vendor pill toggle
            KuduSegmentedControl<UserType>(
              items: const [
                (UserType.customer, "Buyer"),
                (UserType.vendor, "Vendor"),
              ],
              selected: _userType,
              onChanged: (v) => setState(() => _userType = v),
            ),
            const SizedBox(height: KuduSpacing.md),

            // Split pill First Name | Last Name (matches reference!)
            KuduSplitPillRow(
              left: KuduTextField(
                hint: "First Name",
                controller: _firstNameController,
                textInputAction: TextInputAction.next,
                validator: InputValidator.validateValidInput,
                borderRadius: KuduSplitPillRow.leftRadius,
              ),
              right: KuduTextField(
                hint: "Last Name",
                controller: _lastNameController,
                textInputAction: TextInputAction.next,
                validator: InputValidator.validateValidInput,
                borderRadius: KuduSplitPillRow.rightRadius,
              ),
            ),
            const SizedBox(height: KuduSpacing.md),

            KuduTextField(
              hint: "Email",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: InputValidator.validateEmail,
            ),
            const SizedBox(height: KuduSpacing.md),

            // Split pill Password + Eye toggle cap (matches reference!)
            KuduTextField(
              hint: "Password",
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.length < 6) {
                  return "At least 6 characters";
                }
                return null;
              },
            ),
            const SizedBox(height: KuduSpacing.md),

            // Pill-styled Phone Number field
            IntlPhoneField(
              initialCountryCode: "NG",
              pickerDialogStyle: PickerDialogStyle(
                backgroundColor: KuduColors.surface,
              ),
              autovalidateMode: AutovalidateMode.onUnfocus,
              flagsButtonPadding: const EdgeInsets.only(left: 14),
              dropdownIconPosition: IconPosition.trailing,
              style: KuduTypography.bodyLarge.copyWith(
                color: KuduColors.ink,
                fontSize: 14.5,
              ),
              decoration: InputDecoration(
                hintText: "Phone Number",
                hintStyle: KuduTypography.bodyMedium.copyWith(
                  color: KuduColors.muted,
                  fontSize: 14.5,
                ),
                filled: true,
                fillColor: KuduColors.surfaceMuted,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: KuduRadii.circular(KuduRadii.xxl),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: KuduRadii.circular(KuduRadii.xxl),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: KuduRadii.circular(KuduRadii.xxl),
                  borderSide:
                      const BorderSide(color: KuduColors.primary, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: KuduRadii.circular(KuduRadii.xxl),
                  borderSide:
                      const BorderSide(color: KuduColors.danger, width: 1.3),
                ),
              ),
              invalidNumberMessage: "Invalid phone number",
              onChanged: (number) {
                _phoneNumber = _formatNumber(number);
              },
            ),
            const SizedBox(height: KuduSpacing.md),

            // Vendors signed up by a KuduMart field rep enter the rep's code.
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: _userType == UserType.vendor
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: KuduSpacing.md),
                      child: KuduTextField(
                        hint: "Referral code (optional)",
                        helperText: "Signed up by a KuduMart rep? Enter their code.",
                        controller: _referralController,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          referralCodeFormatter,
                          LengthLimitingTextInputFormatter(30),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),

            KuduButton(
              label: "Create account",
              variant: KuduButtonVariant.primary,
              size: KuduButtonSize.lg,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: KuduSpacing.lg),
            const TermsAndConditionsStatement(),
          ],
        ),
      ),
    );
  }
}
