import 'dart:async';
import 'dart:math' as math;

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/services/recently_viewed_service.dart';
import 'package:kudu/models/home/cart_list_model.dart';
import 'package:kudu/models/home/order_list_data.dart';
import '../../../installments/installments_screen.dart';
import '../../../orders/order_details.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:kudu/core/shared_widgets/avatar.dart';
import 'package:kudu/models/search_filter.dart';

import 'package:kudu/core/colors.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/constants.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/utils/price_formatter.dart';
import 'package:kudu/core/utils/december_sale.dart';
import 'package:kudu/core/shared_widgets/country_select_dropdown.dart';
import 'package:kudu/services/country_service.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/shared_widgets/product_card_view_1/product_card_view_1.dart';
import 'package:kudu/providers/home_provider.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/advert/advert_model.dart';
import '../../../../models/home/products_list_model.dart';
import '../../../adverts/advert_screen.dart';
import '../../../cart/cart_main_screen.dart';
import 'package:kudu/app/auth_gate.dart';
import 'package:kudu/app/vendor_switch.dart';
import '../../../jobs/jobs_screen.dart';
import '../../../services_marketplace/screen.dart';

part 'widgets/app_bar.dart';
part 'widgets/search_bar.dart';
part 'widgets/banners.dart';
part 'widgets/foldable_categories.dart';
part 'widgets/sections_headers.dart';
part 'widgets/services.dart';
part 'widgets/categories_by_conditions.dart';
part 'widgets/product_card.dart';
part 'widgets/trending_product_paged_view.dart';
part 'widgets/quick_shop_products_view.dart';
part 'widgets/home_auction_products_view.dart';
part 'widgets/faq_and_policies_banners.dart';
part 'widgets/personal_sections.dart';
part 'widgets/december_sales.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _refreshTick = 0;

  Future<void> _refresh() async {
    setState(() => _refreshTick++);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeViewModel>(context, listen: false).getStores(
        context: context,
        isLoading: false,
      );
      Provider.of<HomeViewModel>(context, listen: false).fetchKycStatus();
      // AuthViewmodel auth = locator<AuthViewmodel>();
      // bool isLoggedIn = StorageService().getBool('isLoggedIn') ?? false;
      // if(isLoggedIn){
      //   auth.fetchUserProfile(context: context);
      // }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Consumer<HomeViewModel>(builder: (context, model, child) {
        model.setup();
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: KuduColors.cream,
            resizeToAvoidBottomInset: false,
            body: RefreshIndicator(
              color: KuduColors.primary,
              edgeOffset: MediaQuery.paddingOf(context).top,
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                child: Column(
                  children: [
                    _HomeHero(provider: model),
                    const SizedBox(height: 22),
                    _LowerContainer(
                      key: ValueKey(_refreshTick),
                      provider: model,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Navy header panel (greeting, search) with the hero carousel overlapping
/// its rounded bottom edge — same organic shapes as the auth screens.
class _HomeHero extends StatelessWidget {
  final HomeViewModel provider;
  const _HomeHero({required this.provider});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 104,
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(32)),
            child: Container(
              color: KuduColors.navy,
              child: Stack(
                children: [
                  Positioned(
                    right: -70,
                    top: -50,
                    child: Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: KuduColors.primary.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -60,
                    bottom: -40,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.07),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 90,
                    top: top + 60,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: KuduColors.primaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: top + 8),
          child: Column(
            children: [
              _AppBar(provider: provider),
              const SizedBox(height: 14),
              const _SearchBar(),
              const SizedBox(height: 22),
              const _Banners(),
            ],
          ),
        ),
      ],
    );
  }
}

class _LowerContainer extends StatelessWidget {
  final HomeViewModel provider;
  const _LowerContainer({super.key, required this.provider});

  static Widget _pad(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: UiConstant.horizontalPadding),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _DecemberSales(),
          _pad(const _Services()),
          const _YourActivity(),
          const _ContinueShopping(),
          const SizedBox(height: 26),
          _pad(KuduSectionHeader(
            title: "Popular categories",
            subtitle: "Find what you need, faster",
            actionLabel: "All",
            onAction: () => const CategoriesScreenRoute().push(context),
          )),
          const SizedBox(height: 14),
          _pad(const _FoldableProductCategories()),
          const SizedBox(height: 20),
          _pad(const _TrendingHeader()),
          const SizedBox(height: 14),
          _pad(const _TrendingProductPagedView()),
          const _FeaturedAdverts(),
          const SizedBox(height: 32),
          const _LiveAuctionsSpotlight(),
          const _DealsShelf(),
          const SizedBox(height: 32),
          _pad(const _PayYourWayPromo()),
          const SizedBox(height: 28),
          _pad(const _QuickShopHeader()),
          const SizedBox(height: 14),
          _pad(const _QuickShopProductsView()),
          const SizedBox(height: 28),
          _pad(const _TrustStrip()),
          const SizedBox(height: 16),
          _pad(const Row(
            children: [
              Expanded(child: _FaqBanner()),
              SizedBox(width: 12),
              Expanded(child: _PoliciesBanner()),
            ],
          )),
          const SizedBox(height: 28),
          Center(
            child: Column(
              children: [
                Image.asset(AppUiImage.kuduAppIconBlack, height: 28),
                const SizedBox(height: 8),
                Text(
                  "Buy, sell & bid with confidence",
                  style: KuduTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Navy live-auctions block with the 3D gavel art behind the header.
class _LiveAuctionsSpotlight extends StatelessWidget {
  const _LiveAuctionsSpotlight();

  @override
  Widget build(BuildContext context) {
    // Bleeds to the screen edges so the card rail can scroll edge-to-edge.
    return Container(
      decoration: const BoxDecoration(color: KuduColors.navy),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -10,
            height: 170,
            width: 260,
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.transparent, Colors.white],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: Opacity(
                opacity: 0.85,
                child: Image.asset(
                  AppUiImage.heroAuctions,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Positioned(
            left: -50,
            bottom: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KuduColors.primary.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 24, 0, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: KuduColors.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                              color: KuduColors.primary.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: KuduColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "HAPPENING NOW",
                              style: KuduTypography.eyebrow.copyWith(
                                fontSize: 9.5,
                                color: KuduColors.primaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Live auctions",
                        style: KuduTypography.displayMedium
                            .copyWith(color: Colors.white, fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Verified lots · real-time bidding · escrow protected",
                        style: KuduTypography.bodySmall
                            .copyWith(color: KuduColors.textOnDarkMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _HomeAuctionProductsView(),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: KuduButton(
                    label: "Explore all auctions",
                    variant: KuduButtonVariant.outline,
                    size: KuduButtonSize.md,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () =>
                        const AuctionLandingScreenRoute().push(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cream promo card using the "pay your way" 3D art.
class _PayYourWayPromo extends StatelessWidget {
  const _PayYourWayPromo();

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: () => const CategoriesScreenRoute().push(context),
      pressedScale: 0.98,
      child: ClipRRect(
        borderRadius: KuduRadii.circular(KuduRadii.xl),
        child: SizedBox(
          height: 156,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(AppUiImage.heroPay,
                  fit: BoxFit.cover, alignment: Alignment.centerRight),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      KuduColors.primarySoft.withValues(alpha: 0.97),
                      KuduColors.primarySoft.withValues(alpha: 0.5),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const KuduEyebrowLabel("Shop now, pay your way",
                        color: KuduColors.primaryDark),
                    const SizedBox(height: 6),
                    Text(
                      "Pay on delivery\nor in installments",
                      style: KuduTypography.headlineMedium
                          .copyWith(color: KuduColors.navy, height: 1.2),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: KuduColors.navy,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Explore deals",
                            style: KuduTypography.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 14, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three reasons to trust the marketplace.
class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.shield_outlined, "Escrow", "protected"),
      (Icons.verified_outlined, "Verified", "sellers"),
      (Icons.local_shipping_outlined, "Pay on", "delivery"),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.xl),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Container(width: 1, height: 36, color: KuduColors.borderSubtle),
            Expanded(
              child: Column(
                children: [
                  Icon(items[i].$1, size: 22, color: KuduColors.primary),
                  const SizedBox(height: 6),
                  Text(items[i].$2,
                      style: KuduTypography.labelMedium
                          .copyWith(fontWeight: FontWeight.w700)),
                  Text(items[i].$3,
                      style: KuduTypography.bodySmall.copyWith(fontSize: 11)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
