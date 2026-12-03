part of '../screen.dart';

class NewEmailScreen extends StatefulWidget {
  const NewEmailScreen({super.key});

  @override
  State<NewEmailScreen> createState() => _NewEmailScreenState();
}

class _NewEmailScreenState extends State<NewEmailScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Change email",
      ),
      bottomNavigationBar: KuduBottomBar(
        child: KuduButton(
          label: "Send verification code",
          isLoading: _busy,
          onPressed: _submit,
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              "We'll send a 6-digit code to your new address to confirm it's yours.",
              style: KuduTypography.bodyMedium,
            ),
            const SizedBox(height: 18),
            KuduTextField(
              label: "New email address",
              hint: "you@example.com",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Enter your new email';
                if (!value.contains('@') || !value.contains('.')) {
                  return 'Enter a valid email';
                }
                return null;
              },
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
      await Provider.of<ProfileViewModel>(context, listen: false).updateEmail(
        context: context,
        newEmail: _emailController.text.trim(),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
