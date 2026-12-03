import 'package:flutter/cupertino.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:kudu/providers/profile_provider.dart';
import 'package:kudu/screens/edit_profile/screen.dart';
import 'package:provider/provider.dart';

class NewPhoneNumber extends StatefulWidget {
  const NewPhoneNumber({super.key});

  @override
  State<NewPhoneNumber> createState() => _NewPhoneNumberState();
}

class _NewPhoneNumberState extends State<NewPhoneNumber> {
  final formKey = GlobalKey<FormState>();
  String? phoneNumber;
  bool isValidPhoneNumber = false;

  void updatePhoneNumberValidity(PhoneNumber number) {
    setState(() {
      // Remove any non-digit characters and check length
      final digitsOnly = number.number?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
      isValidPhoneNumber = digitsOnly.length >= 10;
      phoneNumber = number.completeNumber;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Change phone number",
      ),
      bottomNavigationBar: KuduBottomBar(
        child: KuduButton(
          label: "Send verification code",
          isLoading: _busy,
          onPressed: isValidPhoneNumber ? _submit : null,
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              "We'll text a code to your new number to confirm it.",
              style: KuduTypography.bodyMedium,
            ),
            const SizedBox(height: 18),
            IntlPhoneNumberField(
              hintText: "New phone number",
              initialCompletePhoneNumber: phoneNumber,
              onSaved: (phoneNum) {
                if (phoneNum != null) phoneNumber = phoneNum.completeNumber;
              },
              onChanged: updatePhoneNumberValidity,
            ),
          ],
        ),
      ),
    );
  }

  bool _busy = false;

  Future<void> _submit() async {
    if (_busy || !(formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await Provider.of<ProfileViewModel>(context, listen: false)
          .updatePhoneNumber(context: context, newPhoneNumber: phoneNumber!);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
