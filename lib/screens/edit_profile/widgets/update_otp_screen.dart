import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/colors.dart';
import 'package:kudu/providers/profile_provider.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants.dart';

part 'pin_fields.dart';

class UpdateOTPScreen extends StatefulWidget {
  final bool isPhoneNumber;
  final String data;

  const UpdateOTPScreen({
    this.isPhoneNumber = true,
    super.key,
    required this.data,
  });

  @override
  State<UpdateOTPScreen> createState() => _UpdateOTPScreenState();
}

class _UpdateOTPScreenState extends State<UpdateOTPScreen> {
  String? _code;
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        resizeToAvoidBottomInset: false,
        appBar: KuduAppBar(
        title: "Verify it's you",
      ),
        body: SafeArea(
          minimum: const EdgeInsets.fromLTRB(UiConstant.horizontalPadding, 8,
              UiConstant.horizontalPadding, 20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Enter the 6-digit code sent to your new ${widget.isPhoneNumber ? 'phone number' : 'email address'}.",
                  style: KuduTypography.bodyMedium,
                ),
              ),
              const SizedBox(height: 27),
              Form(
                  key: _formKey,
                  child: _OTPInput(
                    onChanged: (input) {
                      _code = input;
                    },
                    onCompleted: (input) {
                      _code = input;
                      _submit();
                    },
                  )),
              const SizedBox(height: 30),
              // const _ResendPrompt(),
              const SizedBox(height: 22),
              KuduButton(label: "Verify", onPressed: _submit),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Provider.of<ProfileViewModel>(context, listen: false).otpUpdateVerification(
      context: context,
      otpCode: _code!,
      data: widget.data,
      isPhoneNumber: widget.isPhoneNumber,
    );
  }
}
