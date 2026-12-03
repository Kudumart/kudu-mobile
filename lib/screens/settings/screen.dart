import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/services/profile_service.dart';
import 'package:kudu/core/services/utility_storage_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await KuduModal.showConfirm(
      context: context,
      title: "Log out?",
      description:
          "You'll need to sign in again to see your orders, messages and cart.",
      confirmLabel: "Log out",
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;
    StorageService().removeBool('isLoggedIn');
    StorageService().removeString('userDetails');
    StorageService().removeString('showBalance');
    UserDataService().clearUserData();
    const SignInScreenRoute().go(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Settings",
        subtitle: "Account, security and preferences",
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          KuduMenuGroup(
            title: "Account",
            children: [
              KuduMenuTile(
                icon: Icons.person_outline_rounded,
                title: "Edit profile",
                subtitle: "Name, photo, phone and email",
                onTap: () => const EditProfileScreenRoute().push(context),
              ),
              KuduMenuTile(
                icon: Icons.lock_outline_rounded,
                title: "Change password",
                onTap: () => const ChangePasswordScreenRoute().push(context),
              ),
              KuduMenuTile(
                icon: Icons.notifications_none_rounded,
                title: "Notifications",
                subtitle: "Order updates, bids and messages",
                onTap: () => const NotificationsScreenRoute().push(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          KuduMenuGroup(
            title: "Privacy",
            children: [
              KuduMenuTile(
                icon: Icons.shield_outlined,
                title: "Security & privacy",
                onTap: () =>
                    const SecurityAndPrivacyScreenRoute().push(context),
              ),
              KuduMenuTile(
                icon: Icons.privacy_tip_outlined,
                title: "Privacy policy",
                onTap: () => const PrivacyPolicyScreenRoute().push(context),
              ),
              KuduMenuTile(
                icon: Icons.description_outlined,
                title: "Terms & conditions",
                onTap: () =>
                    const TermsAndConditionsScreenRoute().push(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          KuduMenuGroup(
            children: [
              KuduMenuTile(
                icon: Icons.logout_rounded,
                title: "Log out",
                destructive: true,
                onTap: () => _logout(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
