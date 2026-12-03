part of '../screen.dart';

String _homeMoney(num v, String symbol) => NumberFormat.currency(
      locale: 'en_US',
      symbol: symbol,
      decimalDigits: v % 1 == 0 ? 0 : 2,
    ).format(v);

// ===========================================================================
// Your activity (signed-in): latest order, next installment, cart reminder
// ===========================================================================

class _YourActivity extends StatefulWidget {
  const _YourActivity();

  @override
  State<_YourActivity> createState() => _YourActivityState();
}

class _ActivityItem {
  final IconData icon;
  final Color tint;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;
  const _ActivityItem(this.icon, this.tint, this.eyebrow, this.title,
      this.subtitle, this.onTap);
}

class _YourActivityState extends State<_YourActivity> {
  List<_ActivityItem> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!AuthGate.isLoggedIn) return;
    final vm = Provider.of<HomeViewModel>(context, listen: false);
    final symbol = vm.currencySymbol;
    final items = <_ActivityItem>[];

    try {
      final results = await Future.wait<dynamic>([
        vm.fetchCart(context: context, showLoader: false),
        vm.fetchUserInstallmentPlans(),
        vm.fetchOrders(context: context, showLoader: false),
      ]);
      if (!mounted) return;

      // Cart reminder
      final cart = (results[0] as CartListModel?)?.data ?? [];
      if (cart.isNotEmpty) {
        final qty = cart.fold<int>(0, (s, e) => s + (e.quantity?.toInt() ?? 1));
        final total = cart.fold<double>(
            0, (s, e) => s + e.itemPrice.toDouble() * (e.quantity ?? 1));
        items.add(_ActivityItem(
          Icons.shopping_bag_outlined,
          KuduColors.primary,
          "In your cart",
          qty == 1 ? "1 item waiting" : "$qty items waiting",
          "${_homeMoney(total, cart.first.product?.store?.currency?.symbol ?? symbol)} · finish checkout",
          () => KuduNav.push(context, const CartMainScreen()),
        ));
      }

      // Next installment due
      DateTime? nextDue;
      num? nextAmount;
      for (final plan in (results[1] as List? ?? [])) {
        if ((plan['status']?.toString().toLowerCase() ?? 'active') != 'active') {
          continue;
        }
        for (final m in (plan['milestones'] as List? ?? [])) {
          if (m['status']?.toString().toLowerCase() == 'paid') continue;
          final due = DateTime.tryParse(m['due_date']?.toString() ?? '');
          if (due != null && (nextDue == null || due.isBefore(nextDue))) {
            nextDue = due;
            nextAmount = num.tryParse(m['amount']?.toString() ?? '');
          }
        }
      }
      if (nextDue != null) {
        final days = nextDue.difference(DateTime.now()).inDays;
        items.add(_ActivityItem(
          Icons.calendar_month_outlined,
          days < 0 ? KuduColors.danger : KuduColors.info,
          days < 0 ? "Payment overdue" : "Next installment",
          nextAmount != null ? _homeMoney(nextAmount, symbol) : "Payment due",
          days < 0
              ? "Was due ${DateFormat('d MMM').format(nextDue)}"
              : days == 0
                  ? "Due today"
                  : "Due ${DateFormat('d MMM').format(nextDue)} · in $days days",
          () => KuduNav.push(context, const InstallmentsScreen()),
        ));
      }

      // Latest order
      final orders = [...((results[2] as OrderListData?)?.data ?? [])]
        ..sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));
      if (orders.isNotEmpty) {
        final o = orders.first;
        final id = o.id ?? '';
        final shortId =
            id.length > 6 ? id.substring(id.length - 6).toUpperCase() : id;
        final placed = DateTime.tryParse(o.createdAt ?? '')?.toLocal();
        items.add(_ActivityItem(
          Icons.local_shipping_outlined,
          KuduColors.success,
          "Latest order",
          "Order #$shortId",
          placed != null
              ? "Placed ${DateFormat('d MMM').format(placed)} · track it"
              : "Track delivery",
          () => KuduNav.push(context, OrderDetailsScreen(orderId: o.id)),
        ));
      }
    } catch (_) {
      // Activity is a convenience — fail quietly.
    }

    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: UiConstant.horizontalPadding),
            child: KuduSectionHeader(
              title: "Your activity",
              subtitle: "Pick up right where you are",
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                  horizontal: UiConstant.horizontalPadding),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final it = _items[i];
                return KuduPressable(
                  onTap: () async {
                    await it.onTap();
                    _load();
                  },
                  pressedScale: 0.97,
                  child: Container(
                    width: _items.length == 1
                        ? MediaQuery.sizeOf(context).width -
                            UiConstant.horizontalPadding * 2
                        : 250,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: KuduColors.surface,
                      borderRadius: KuduRadii.circular(KuduRadii.lg),
                      border: Border.all(color: KuduColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: it.tint.withValues(alpha: 0.12),
                            borderRadius: KuduRadii.circular(14),
                          ),
                          child: Icon(it.icon, color: it.tint, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.eyebrow.toUpperCase(),
                                style: KuduTypography.eyebrow.copyWith(
                                    fontSize: 9.5, color: it.tint),
                              ),
                              const SizedBox(height: 3),
                              Text(it.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: KuduTypography.titleMedium),
                              Text(it.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: KuduTypography.bodySmall),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: KuduColors.textLight),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Continue where you left off (recently viewed, on-device)
// ===========================================================================

class _ContinueShopping extends StatelessWidget {
  const _ContinueShopping();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<RecentItem>>(
      valueListenable: RecentlyViewedService.items,
      builder: (context, items, _) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: UiConstant.horizontalPadding),
                child: KuduSectionHeader(
                  title: "Continue where you left off",
                  subtitle: "Items you viewed recently",
                  actionLabel: "Clear",
                  onAction: RecentlyViewedService.clear,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 196,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: UiConstant.horizontalPadding),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final it = items[i];
                    return KuduPressable(
                      onTap: () => ProductDetailsScreenRoute(it.id).push(context),
                      child: Container(
                        width: 132,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: KuduColors.surface,
                          borderRadius: KuduRadii.circular(KuduRadii.lg),
                          border: Border.all(color: KuduColors.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AppImage(
                                imgUrl: it.image,
                                width: double.infinity,
                                radius: 12,
                                fit: BoxFit.cover,
                                usePlaceHolder: true,
                                useImagePlaceholder: true,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(it.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KuduTypography.labelMedium
                                    .copyWith(fontSize: 12)),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _homeMoney(it.price, it.currency),
                                style: KuduTypography.titleMedium
                                    .copyWith(color: KuduColors.navy),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===========================================================================
// Featured on KuduMart (approved homepage adverts)
// ===========================================================================

class _FeaturedAdverts extends StatefulWidget {
  const _FeaturedAdverts();

  @override
  State<_FeaturedAdverts> createState() => _FeaturedAdvertsState();
}

class _FeaturedAdvertsState extends State<_FeaturedAdverts> {
  List<AdvertData> _ads = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final res = await Provider.of<HomeViewModel>(context, listen: false)
          .fetchAdverts(context: context);
      final ads = (res?.data ?? [])
          .where((a) =>
              a.showOnHomepage == true &&
              a.status == "approved" &&
              (a.mediaUrl ?? '').isNotEmpty)
          .toList();
      if (mounted) setState(() => _ads = ads);
    });
  }

  Future<void> _open(AdvertData ad) async {
    final pid = ad.productId?.toString() ?? '';
    if (pid.isNotEmpty && pid != 'null') {
      ProductDetailsScreenRoute(pid).push(context);
    } else if ((ad.link ?? '').isNotEmpty) {
      final uri = Uri.tryParse(ad.link!);
      if (uri != null && await canLaunchUrl(uri)) launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ads.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: UiConstant.horizontalPadding),
            child: KuduSectionHeader(
              eyebrow: "Featured on KuduMart",
              title: "Offers worth discovering",
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                  horizontal: UiConstant.horizontalPadding),
              itemCount: _ads.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final ad = _ads[i];
                return KuduPressable(
                  onTap: () => _open(ad),
                  pressedScale: 0.98,
                  child: ClipRRect(
                    borderRadius: KuduRadii.circular(KuduRadii.xl),
                    child: SizedBox(
                      width: _ads.length == 1
                          ? MediaQuery.sizeOf(context).width -
                              UiConstant.horizontalPadding * 2
                          : 290,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppImage(
                            imgUrl: ad.mediaUrl ?? '',
                            fit: BoxFit.cover,
                            radius: 0,
                            usePlaceHolder: true,
                            useImagePlaceholder: true,
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xCC14223C)],
                                stops: [0.35, 1],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 12,
                            top: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                "Sponsored",
                                style: KuduTypography.labelMedium.copyWith(
                                    fontSize: 10, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 14,
                            right: 14,
                            bottom: 12,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    ad.title ?? ad.product?.name ?? "Featured",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: KuduTypography.titleLarge
                                        .copyWith(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: KuduColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_forward_rounded,
                                      size: 17, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Deals for you (discounted products)
// ===========================================================================

class _DealsShelf extends StatefulWidget {
  const _DealsShelf();

  @override
  State<_DealsShelf> createState() => _DealsShelfState();
}

class _DealsShelfState extends State<_DealsShelf> {
  List<ProductData> _deals = [];
  String? _lastCountry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final country = Provider.of<CountryService>(context).selectedCountryValue;
    if (_lastCountry != country) {
      _lastCountry = country;
      _load();
    }
  }

  Future<void> _load() async {
    final res = await Provider.of<HomeViewModel>(context, listen: false)
        .fetchAllProducts(context: context, force: true);
    double off(ProductData p) {
      final price = double.tryParse(p.price ?? '') ?? 0;
      final d = double.tryParse(p.discountPrice ?? '') ?? 0;
      return (price > 0 && d > 0 && d < price) ? (price - d) / price : 0;
    }

    final deals = (res?.data ?? [])
        .where((p) => !p.isAuction && !p.isSoldOut && off(p) > 0)
        .toList()
      ..sort((a, b) => off(b).compareTo(off(a)));
    if (mounted) setState(() => _deals = deals.take(12).toList());
  }

  @override
  Widget build(BuildContext context) {
    if (_deals.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: UiConstant.horizontalPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: KuduColors.dangerSoft,
                    borderRadius: KuduRadii.circular(12),
                  ),
                  child: const Icon(Icons.local_offer_rounded,
                      size: 18, color: KuduColors.danger),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: KuduSectionHeader(
                    title: "Deals for you",
                    subtitle: "Biggest price drops right now",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                  horizontal: UiConstant.horizontalPadding),
              itemCount: _deals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final p = _deals[i];
                final price = double.tryParse(p.price ?? '') ?? 0;
                final d = double.tryParse(p.discountPrice ?? '') ?? 0;
                final pct = ((price - d) / price * 100).round();
                return Stack(
                  children: [
                    ProductCardView1(p),
                    Positioned(
                      left: 14,
                      top: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: KuduColors.danger,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          "-$pct%",
                          style: KuduTypography.labelMedium.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
