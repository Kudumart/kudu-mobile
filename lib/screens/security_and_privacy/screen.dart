import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/app/routes/routes.dart';

class SecurityAndPrivacyScreen extends StatelessWidget {
  const SecurityAndPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(title: "Security & privacy"),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const KuduFeatureBanner(
            eyebrow: "Protected by escrow",
            title: "Your money and data stay safe",
            message:
                "Payments are held until you confirm delivery. Never share your password or codes.",
            illustration: AppUiImage.illoInstallments,
            light: true,
          ),
          const SizedBox(height: 20),
          KuduMenuGroup(
            title: "Login",
            children: [
              KuduMenuTile(
                icon: Icons.lock_outline_rounded,
                title: "Change password",
                subtitle: "Use a strong password you don't use elsewhere",
                onTap: () => const ChangePasswordScreenRoute().push(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          KuduMenuGroup(
            title: "Policies",
            children: [
              KuduMenuTile(
                icon: Icons.privacy_tip_outlined,
                title: "Privacy policy",
                subtitle: "How we collect and use your information",
                onTap: () => const PrivacyPolicyScreenRoute().push(context),
              ),
              KuduMenuTile(
                icon: Icons.description_outlined,
                title: "Terms of service",
                subtitle: "The rules that govern using KuduMart",
                onTap: () =>
                    const TermsAndConditionsScreenRoute().push(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
