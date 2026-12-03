import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:provider/provider.dart';

import '../../providers/home_provider.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => loadWallet(force: true));
  }

  Future<void> loadWallet({bool force = false, bool showLoader = true}) async {
    final model = Provider.of<HomeViewModel>(context, listen: false);
    await model.fetchProfile(
        context: context, force: force, showLoader: showLoader);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<HomeViewModel>(context);
    final balance = num.tryParse(model.userData?.wallet?.toString() ?? '0') ?? 0;
    final formatted = NumberFormat.currency(
      locale: 'en_US',
      symbol: model.currencySymbol,
      decimalDigits: 2,
    ).format(balance);

    return PopScope(
      onPopInvokedWithResult: (c, result) => model.searchValue = "",
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        appBar: KuduAppBar(title: "Wallet", subtitle: "Balance and payouts"),
        body: RefreshIndicator(
          color: KuduColors.primary,
          onRefresh: () => loadWallet(force: true, showLoader: false),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: KuduColors.navy,
                  borderRadius: KuduRadii.circular(KuduRadii.xl),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      right: -50,
                      top: -60,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: KuduColors.primary.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -8,
                      bottom: -4,
                      child: Image.asset(AppUiImage.illoInstallments,
                          height: 120),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const KuduEyebrowLabel("Available balance",
                                  color: KuduColors.primaryLight),
                              const SizedBox(width: 6),
                              KuduPressable(
                                onTap: () => setState(() => _hidden = !_hidden),
                                child: Icon(
                                  _hidden
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 16,
                                  color: KuduColors.textOnDarkMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _hidden ? "••••••" : formatted,
                            style: KuduTypography.displayLarge
                                .copyWith(color: Colors.white, fontSize: 30),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.shield_outlined,
                                    size: 14, color: KuduColors.primaryLight),
                                const SizedBox(width: 6),
                                Text(
                                  "Protected by KuduMart escrow",
                                  style: KuduTypography.labelMedium.copyWith(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const KuduSectionHeader(title: "How your wallet works"),
              const SizedBox(height: 12),
              const KuduMenuGroup(
                children: [
                  KuduMenuTile(
                    icon: Icons.shopping_bag_outlined,
                    title: "Pay at checkout",
                    subtitle:
                        "Switch on “Use wallet” in your cart to apply your balance.",
                  ),
                  KuduMenuTile(
                    icon: Icons.calendar_month_outlined,
                    title: "Installment payments",
                    subtitle:
                        "Use your balance toward layaway and installment milestones.",
                  ),
                  KuduMenuTile(
                    icon: Icons.storefront_outlined,
                    title: "Seller earnings",
                    subtitle:
                        "Released to you once buyers confirm delivery.",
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
