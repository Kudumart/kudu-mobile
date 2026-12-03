part of '../screen.dart';

class IntlPhoneNumberField extends StatefulWidget {
  final Function(PhoneNumber?) onSaved;
  final bool enabled;
  final String? initialCompletePhoneNumber;
  final String? hintText;
  final Function(PhoneNumber)? onChanged;
  const IntlPhoneNumberField({
    required this.onSaved,
    required this.initialCompletePhoneNumber,
    this.enabled = true,
    this.hintText,
    this.onChanged,
  });

  @override
  State<IntlPhoneNumberField> createState() => _IntlPhoneNumberFieldState();
}

class _IntlPhoneNumberFieldState extends State<IntlPhoneNumberField> {
  String? _initialNumber;
  String? _initialCountryCode;

  @override
  void initState() {
    super.initState();
    if (widget.initialCompletePhoneNumber != null) {
      final phoneNumber = PhoneNumber.fromCompleteNumber(
          completeNumber: widget.initialCompletePhoneNumber!);
      _initialCountryCode = phoneNumber.countryCode;
      _initialNumber = phoneNumber.number;
    }
  }

  @override
  Widget build(BuildContext context) {
    return IntlPhoneField(
      initialCountryCode: "NG",
      initialValue: _initialNumber,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
      autovalidateMode: AutovalidateMode.onUnfocus,
      flagsButtonPadding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
      flagsButtonMargin: const EdgeInsets.fromLTRB(0, 0, 8, 0),
      style: KuduTypography.bodyLarge
          .copyWith(color: KuduColors.ink, fontSize: 14.5),
      dropdownTextStyle: KuduTypography.titleMedium,
      decoration: InputDecoration(
        hintText: widget.hintText ?? "Enter phone number",
        hintStyle: KuduTypography.bodyMedium
            .copyWith(color: KuduColors.muted, fontSize: 14.5),
        filled: true,
        fillColor: KuduColors.surfaceMuted,
        counterText: "",
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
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
          borderSide: const BorderSide(color: KuduColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: KuduRadii.circular(KuduRadii.xxl),
          borderSide: const BorderSide(color: KuduColors.danger, width: 1.3),
        ),
      ),
      dropdownDecoration: const BoxDecoration(),
      invalidNumberMessage: "Invalid phone number",
      showCountryFlag: true,
      onSaved: widget.onSaved,
    );
  }
}
