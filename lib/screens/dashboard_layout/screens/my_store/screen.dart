import 'dart:convert';
import 'package:kudu/core/design_system/design_system.dart';

import 'package:country_state_city/utils/city_utils.dart';
import 'package:country_state_city/utils/state_utils.dart';
import 'package:dart_countries/dart_countries.dart';
import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:kudu/core/utils/input_validators.dart';
import 'package:kudu/models/get_store_model.dart';
import 'package:kudu/models/home/delivery_options_model.dart';
import 'package:kudu/providers/home_provider.dart';
import 'package:kudu/providers/store_viewmodel.dart';
import 'package:kudu/screens/dashboard_layout/screens/my_store/widgets/currency.dart';
import 'package:provider/provider.dart';
import 'package:kudu/core/shared_widgets/app_button.dart';
import 'package:kudu/core/shared_widgets/overlay/overlay.dart';

import '../../../../core/colors.dart';
import '../../../vendor_analytics/screen.dart';
import '../../../orders/order_main_screen.dart';
import '../../../wallet/wallet_screen.dart';

part 'widgets/create_store_button.dart';
part 'widgets/create_store_forms.dart';
part 'widgets/custom_outlined_text_field.dart';
part 'widgets/custom_outlined_dropdown.dart';
part 'widgets/empty_store.dart';
part 'widgets/store_info_card.dart';

class MyStoreScreen extends StatefulWidget {
  const MyStoreScreen({super.key});

  @override
  State<MyStoreScreen> createState() => _MyStoreScreenState();
}

class _MyStoreScreenState extends State<MyStoreScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeViewModel>(context, listen: false).getStores(
        context: context,
        isLoading: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar.root(
        title: "Store",
        eyebrow: "Seller hub",
        actions: [
          KuduAppBarAction(
            icon: Icons.insights_rounded,
            tooltip: "Analytics",
            onPressed: () =>
                KuduNav.push(context, const VendorAnalyticsScreen()),
          ),
          KuduAppBarAction(
            icon: Icons.add_rounded,
            tooltip: "New store",
            onPressed: () => openCreateStoreSheet(context),
          ),
        ],
      ),
      body: Consumer<HomeViewModel>(builder: (context, model, child) {
        final stores = model.getStoreModel;
        final needsUpdate = _storesNeedingDeliveryUpdate(stores);
        return RefreshIndicator(
          color: KuduColors.primary,
          onRefresh: () => model.getStores(context: context, isLoading: false),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(
                KuduSpacing.screenX, 4, KuduSpacing.screenX, 120),
            children: stores.isEmpty
                ? [const _EmptyStoreView()]
                : [
                    _SellerSummary(storeCount: stores.length),
                    const SizedBox(height: 20),
                    if (needsUpdate.isNotEmpty) ...[
                      _DeliveryZoneBanner(
                        store: needsUpdate.first,
                        count: needsUpdate.length,
                      ),
                      const SizedBox(height: 20),
                    ],
                    KuduSectionHeader(
                      title: "Your stores",
                      subtitle: "Tap a store to manage products and details",
                      actionLabel: "New",
                      onAction: () => openCreateStoreSheet(context),
                    ),
                    const SizedBox(height: 12),
                    for (final store in stores) ...[
                      _StoreInfoCard(store),
                      const SizedBox(height: 10),
                    ],
                  ],
          ),
        );
      }),
    );
  }

  /// Stores whose delivery options still use the old free-text setup (no
  /// coverage scope / country), so they need to be re-picked.
  List<GetStoreModel> _storesNeedingDeliveryUpdate(List<GetStoreModel> stores) {
    return stores.where((store) {
      final options = store.deliveryOptions ?? [];
      return options.isEmpty ||
          options.any((o) =>
              (o.scope ?? '').isEmpty ||
              ((o.countryCode ?? '').isEmpty && (o.country ?? '').isEmpty));
    }).toList();
  }

}


class _DeliveryZoneBanner extends StatelessWidget {
  final GetStoreModel store;
  final int count;
  const _DeliveryZoneBanner({required this.store, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KuduColors.warningSoft,
        border: Border.all(color: KuduColors.warning.withValues(alpha: 0.4)),
        borderRadius: KuduRadii.circular(KuduRadii.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: KuduColors.warning.withValues(alpha: 0.16),
              borderRadius: KuduRadii.circular(12),
            ),
            child: const Icon(Icons.pin_drop_outlined,
                color: Color(0xFF9A6700), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Update your delivery zones",
                    style: KuduTypography.titleMedium
                        .copyWith(color: const Color(0xFF7A4F00))),
                const SizedBox(height: 4),
                Text(
                  count > 1
                      ? "$count stores need their delivery coverage re-selected (country, state, city) so customers can check out."
                      : "Re-select where your store delivers (country, state, city) so customers can check out.",
                  style: KuduTypography.bodySmall
                      .copyWith(color: const Color(0xFF7A4F00)),
                ),
                const SizedBox(height: 12),
                KuduButton(
                  label: count > 1 ? "Review stores" : "Update zones",
                  size: KuduButtonSize.sm,
                  variant: KuduButtonVariant.dark,
                  isFullWidth: false,
                  onPressed: () => StoreDetailsScreenRoute(store).push(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Navy summary card with the seller's most-used tools.
class _SellerSummary extends StatelessWidget {
  final int storeCount;
  const _SellerSummary({required this.storeCount});

  @override
  Widget build(BuildContext context) {
    final tools = [
      (Icons.receipt_long_rounded, "Orders",
          () => KuduNav.push(context, const OrderMainScreen())),
      (Icons.insights_rounded, "Analytics",
          () => KuduNav.push(context, const VendorAnalyticsScreen())),
      (Icons.account_balance_wallet_outlined, "Wallet",
          () => KuduNav.push(context, const WalletScreen())),
      (Icons.workspace_premium_outlined, "Plan",
          () => const SubscriptionScreenRoute().push(context)),
    ];
    return Container(
      decoration: BoxDecoration(
        color: KuduColors.navy,
        borderRadius: KuduRadii.circular(KuduRadii.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -14,
            top: 4,
            child: Image.asset(AppUiImage.illoStore, height: 96),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const KuduEyebrowLabel("Selling on KuduMart",
                    color: KuduColors.primaryLight),
                const SizedBox(height: 6),
                Text(
                  storeCount == 1 ? "1 active store" : "$storeCount active stores",
                  style:
                      KuduTypography.headlineLarge.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  "Manage listings, orders and payouts",
                  style: KuduTypography.bodySmall
                      .copyWith(color: KuduColors.textOnDarkMuted),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (var i = 0; i < tools.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: KuduPressable(
                          onTap: tools[i].$3,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: KuduRadii.circular(KuduRadii.md),
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08)),
                            ),
                            child: Column(
                              children: [
                                Icon(tools[i].$1,
                                    size: 20, color: KuduColors.primaryLight),
                                const SizedBox(height: 6),
                                Text(
                                  tools[i].$2,
                                  style: KuduTypography.labelMedium.copyWith(
                                    fontSize: 11.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
