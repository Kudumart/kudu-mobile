import 'dart:convert';
import 'package:kudu/core/design_system/design_system.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kudu/core/images.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/services/profile_service.dart';
import 'package:kudu/core/services/utility_storage_service.dart';
import 'package:kudu/core/shared_widgets/avatar.dart';
import 'package:kudu/providers/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:kudu/app/vendor_switch.dart';

import '../../../../data/api/endpoints.dart';
import '../../../../models/get_product_model.dart';
import '../../../cart/cart_main_screen.dart';
import '../../../installments/installments_screen.dart';
import '../../../offers/offers_screen.dart';
import '../../../orders/order_main_screen.dart';
import '../../../wallet/wallet_screen.dart';

part 'widgets/edit_profile_container.dart';
part 'widgets/vendor_onboarding_guide.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar.root(
        title: "Profile",
        eyebrow: "Your account",
        actions: [
          KuduAppBarAction(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onPressed: () => const SettingsScreenRoute().push(context),
          ),
        ],
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, model, child) {
          final isVendor = model.accountType?.toLowerCase() == 'vendor';
          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              KuduSpacing.screenX,
              4,
              KuduSpacing.screenX,
              120,
            ),
            children: [
              const _EditProfileContainer(),
              const SizedBox(height: 16),
              _ShortcutRow(isVendor: isVendor),
              if (isVendor) ...[
                const SizedBox(height: 20),
                const _VendorOnboardingGuide(),
              ],
              const SizedBox(height: 24),
              KuduMenuGroup(
                title: "Shopping",
                children: [
                  KuduMenuTile(
                    icon: Icons.calendar_month_outlined,
                    title: "Layaway & installments",
                    subtitle: "Track plans and upcoming payments",
                    onTap: () =>
                        KuduNav.push(context, const InstallmentsScreen()),
                  ),
                  KuduMenuTile(
                    icon: Icons.local_offer_outlined,
                    title: "Offers & negotiations",
                    subtitle: "Prices you've proposed to sellers",
                    onTap: () => KuduNav.push(context, const OffersScreen()),
                  ),
                  KuduMenuTile(
                    icon: Icons.gavel_rounded,
                    title: "Auctions",
                    subtitle: "Bid live on verified items",
                    onTap: () => const AuctionLandingScreenRoute().push(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (isVendor)
                KuduMenuGroup(
                  title: "Selling",
                  children: [
                    KuduMenuTile(
                      svgIcon: AppUiIcon.storeFront,
                      title: "My stores",
                      onTap: () => const MyStoreScreenRoute().go(context),
                    ),
                    KuduMenuTile(
                      icon: Icons.account_balance_wallet_outlined,
                      title: "Wallet & payouts",
                      onTap: () => KuduNav.push(context, const WalletScreen()),
                    ),
                    KuduMenuTile(
                      icon: Icons.workspace_premium_outlined,
                      title: "Subscription",
                      onTap: () =>
                          const SubscriptionScreenRoute().push(context),
                    ),
                    KuduMenuTile(
                      icon: Icons.verified_user_outlined,
                      title: "KYC verification",
                      onTap: () => const EditKYCScreenRoute().push(context),
                    ),
                  ],
                )
              else
                KuduFeatureBanner(
                  eyebrow: "Sell on KuduMart",
                  title: "Turn what you have into income",
                  message: "Open a store, list in minutes, get paid securely.",
                  illustration: AppUiImage.illoStore,
                  actionLabel: "Become a vendor",
                  onTap: () => VendorSwitch.promptBecomeVendor(context),
                ),
              const SizedBox(height: 20),
              KuduMenuGroup(
                title: "Help & legal",
                children: [
                  KuduMenuTile(
                    icon: Icons.support_agent_rounded,
                    title: "Help centre & FAQs",
                    onTap: () => const FAQScreenRoute().push(context),
                  ),
                  KuduMenuTile(
                    icon: Icons.shield_outlined,
                    title: "Security & privacy",
                    onTap: () =>
                        const SecurityAndPrivacyScreenRoute().push(context),
                  ),
                  KuduMenuTile(
                    icon: Icons.description_outlined,
                    title: "Terms & conditions",
                    onTap: () =>
                        const TermsAndConditionsScreenRoute().push(context),
                  ),
                  KuduMenuTile(
                    icon: Icons.info_outline_rounded,
                    title: "About KuduMart",
                    onTap: () => const AboutUsScreenRoute().push(context),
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
          );
        },
      ),
    );
  }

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
}

/// Four big shortcuts under the profile card — the things people open most.
class _ShortcutRow extends StatelessWidget {
  final bool isVendor;
  const _ShortcutRow({required this.isVendor});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.receipt_long_outlined, "Orders",
          () => KuduNav.push(context, const OrderMainScreen())),
      (Icons.shopping_bag_outlined, "Cart",
          () => KuduNav.push(context, const CartMainScreen())),
      (Icons.bookmark_border_rounded, "Saved",
          () => const BookmarkedProductsScreenRoute().push(context)),
      (Icons.notifications_none_rounded, "Alerts",
          () => const NotificationsScreenRoute().push(context)),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: KuduPressable(
              onTap: items[i].$3,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: KuduColors.surface,
                  borderRadius: KuduRadii.circular(KuduRadii.lg),
                  border: Border.all(color: KuduColors.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(items[i].$1, size: 22, color: KuduColors.navy),
                    const SizedBox(height: 6),
                    Text(
                      items[i].$2,
                      style: KuduTypography.labelMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
