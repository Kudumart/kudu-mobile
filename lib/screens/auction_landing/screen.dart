import 'package:kudu/core/design_system/design_system.dart';

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:kudu/app/vendor_switch.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/extensions.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/shared_widgets/product_card_view_1/product_card_view_1.dart';
import '../../models/enums_and_extensions.dart';
import '../../core/colors.dart';
import '../../core/images.dart';
import '../../core/shared_widgets/bookmark_button.dart';
import '../../core/shared_widgets/dot_progress_indicator.dart';
import '../../core/shared_widgets/product_condition.dart';
import '../../models/home/products_list_model.dart';
import '../../providers/home_provider.dart';
import '../../services/country_service.dart';

part 'widgets/search_bar.dart';
part 'widgets/black_container.dart';
part 'widgets/auction_steps.dart';
part 'widgets/auction_step.dart';
part 'widgets/auction_by_categories.dart';
part 'widgets/auction_products_pagedview.dart';

part 'widgets/info_card/auction_card.dart';
part 'widgets/info_card/widgets/image_view.dart';
part 'widgets/info_card/widgets/vendor_name.dart';
part 'widgets/info_card/widgets/location.dart';

class AuctionLandingScreen extends StatelessWidget {
  const AuctionLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Auctions",
        actions: [
          KuduAppBarAction(
            icon: Icons.search_rounded,
            tooltip: "Search auctions",
            onPressed: () => const AuctionSearchScreenRoute().push(context),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          // ── Hero ──
          ClipRRect(
            borderRadius: KuduRadii.circular(KuduRadii.xl),
            child: SizedBox(
              height: 210,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    AppUiImage.heroAuctions,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          KuduColors.navyDark.withValues(alpha: 0.95),
                          KuduColors.navyDark.withValues(alpha: 0.2),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: KuduColors.primary,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            "● LIVE NOW",
                            style: KuduTypography.labelMedium.copyWith(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Bid on verified\nitems in real time",
                          style: KuduTypography.headlineLarge
                              .copyWith(color: Colors.white),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            KuduButton(
                              label: "Browse auctions",
                              size: KuduButtonSize.sm,
                              isFullWidth: false,
                              onPressed: () =>
                                  const AuctionSearchScreenRoute().push(context),
                            ),
                            const SizedBox(width: 8),
                            KuduButton(
                              label: "Sell an item",
                              size: KuduButtonSize.sm,
                              variant: KuduButtonVariant.outline,
                              isFullWidth: false,
                              onPressed: () => VendorSwitch.openStore(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const KuduSectionHeader(
            eyebrow: "How it works",
            title: "Three steps to your next win",
          ),
          const SizedBox(height: 12),
          const _AuctionSteps(),
          const SizedBox(height: 28),
          KuduSectionHeader(
            title: "Hot right now",
            subtitle: "Most-watched lots this week",
            actionLabel: "See all",
            onAction: () => const AuctionSearchScreenRoute().push(context),
          ),
          const SizedBox(height: 12),
          const _AuctionProductPagedView(),
        ],
      ),
    );
  }
}
