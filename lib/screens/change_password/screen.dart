import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    if (v == null || v.isEmpty) return "Password is required";
    if (v.length < 7) return "Use at least 7 characters";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        appBar: KuduAppBar(
          title: "Change password",
          subtitle: "Keep your account secure",
        ),
        bottomNavigationBar: KuduBottomBar(
          child: KuduButton(
            label: "Update password",
            onPressed: () => _formKey.currentState?.validate(),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              KuduCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KuduTextField(
                      label: "Current password",
                      hint: "Enter current password",
                      controller: _current,
                      isPassword: true,
                      validator: _validate,
                    ),
                    const SizedBox(height: 16),
                    KuduTextField(
                      label: "New password",
                      hint: "At least 7 characters",
                      controller: _next,
                      isPassword: true,
                      validator: _validate,
                    ),
                    const SizedBox(height: 16),
                    KuduTextField(
                      label: "Confirm new password",
                      hint: "Re-enter new password",
                      controller: _confirm,
                      isPassword: true,
                      validator: (v) => v != _next.text
                          ? "Passwords don't match"
                          : _validate(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 16, color: KuduColors.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Mix letters, numbers and symbols. Never share your password with anyone, including KuduMart staff.",
                      style: KuduTypography.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
