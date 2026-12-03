part of '../screen.dart';

/// Horizontal rail of live / upcoming auctions on Home.
class _HomeAuctionProductsView extends StatefulWidget {
  const _HomeAuctionProductsView();

  @override
  State<_HomeAuctionProductsView> createState() =>
      _HomeAuctionProductsViewState();
}

class _HomeAuctionProductsViewState extends State<_HomeAuctionProductsView> {
  var loading = true;
  ProductsListModel? products;
  String? _lastCountry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentCountry =
        Provider.of<CountryService>(context).selectedCountryValue;
    if (_lastCountry != currentCountry) {
      _lastCountry = currentCountry;
      getProducts();
    }
  }

  Future<void> getProducts() async {
    if (mounted) setState(() => loading = true);
    products = await Provider.of<HomeViewModel>(context, listen: false)
        .fetchAllAuctionProducts(context: context, force: true);
    loading = false;
    if (mounted) setState(() {});
  }

  static const double _height = 318;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return SizedBox(
        height: _height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 2,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => Shimmer.fromColors(
            baseColor: Colors.white.withValues(alpha: 0.08),
            highlightColor: Colors.white.withValues(alpha: 0.16),
            child: Container(
              width: 228,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: KuduRadii.circular(KuduRadii.lg),
              ),
            ),
          ),
        ),
      );
    }

    final rawList = (products?.data ?? []).where((p) => p.isAuction).toList();
    final activeList = rawList.where((p) {
      final status = (p.auctionStatus ?? '').toLowerCase().trim();
      return status == 'ongoing' || status == 'upcoming';
    }).toList()
      ..sort((a, b) {
        // Live lots first, then soonest to end/start.
        int rank(ProductData p) =>
            (p.auctionStatus ?? '').toLowerCase() == 'ongoing' ? 0 : 1;
        final r = rank(a).compareTo(rank(b));
        if (r != 0) return r;
        DateTime key(ProductData p) =>
            DateTime.tryParse(rank(p) == 0 ? (p.endDate ?? '') : (p.startDate ?? '')) ??
            DateTime(2100);
        return key(a).compareTo(key(b));
      });
    final productList = activeList.isNotEmpty ? activeList : rawList;

    if (productList.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: KuduRadii.circular(KuduRadii.lg),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            const Icon(Icons.gavel_rounded, color: KuduColors.primaryLight),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "No lots live right now. New auctions open every weekday.",
                style: KuduTypography.bodySmall
                    .copyWith(color: KuduColors.textOnDarkMuted),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: productList.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) =>
            _HomeAuctionCard(product: productList[index]),
      ),
    );
  }
}

/// Auction lot card: photo with status + countdown, current bid, CTA.
class _HomeAuctionCard extends StatefulWidget {
  final ProductData product;
  const _HomeAuctionCard({required this.product});

  @override
  State<_HomeAuctionCard> createState() => _HomeAuctionCardState();
}

class _HomeAuctionCardState extends State<_HomeAuctionCard> {
  Timer? _ticker;

  ProductData get p => widget.product;
  bool get _isLive => (p.auctionStatus ?? '').toLowerCase() == 'ongoing';

  DateTime? get _target => DateTime.tryParse(
          (_isLive ? p.endDate : p.startDate) ?? '')
      ?.toLocal();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String get _countdown {
    final t = _target;
    if (t == null) return _isLive ? "Live now" : "Starting soon";
    final d = t.difference(DateTime.now());
    if (d.isNegative) return _isLive ? "Ending now" : "Starting now";
    String two(int n) => n.toString().padLeft(2, '0');
    final prefix = _isLive ? "Ends in" : "Starts in";
    if (d.inDays >= 1) return "$prefix ${d.inDays}d ${d.inHours % 24}h";
    return "$prefix ${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
  }

  String _money(String? raw) {
    final v = num.tryParse(raw ?? '') ?? 0;
    final symbol = p.store?.currency?.symbol ??
        Provider.of<HomeViewModel>(context, listen: false).currencySymbol;
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: symbol,
      decimalDigits: v % 1 == 0 ? 0 : 2,
    ).format(v);
  }

  void _open() => BidDetailsScreenRoute(p).push(context);

  @override
  Widget build(BuildContext context) {
    final image = p.imageUrl ??
        (p.additionalImages?.isNotEmpty == true
            ? p.additionalImages!.first.toString()
            : '');
    final hasVideo = (p.video ?? '').isNotEmpty;
    final increment = num.tryParse(p.bidIncrement ?? '');

    return KuduPressable(
      onTap: _open,
      pressedScale: 0.98,
      child: Container(
        width: 228,
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(
                    imgUrl: image,
                    fit: BoxFit.cover,
                    radius: 0,
                    usePlaceHolder: true,
                    useImagePlaceholder: true,
                  ),
                  // bottom fade for the countdown chip
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x99172642)],
                        stops: [0.55, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isLive ? KuduColors.primary : KuduColors.navy,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        _isLive ? "● LIVE" : "UPCOMING",
                        style: KuduTypography.labelMedium.copyWith(
                          fontSize: 9.5,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  if (hasVideo)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined,
                            size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          _countdown,
                          style: KuduTypography.labelMedium.copyWith(
                            fontSize: 11.5,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KuduTypography.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isLive ? "Current bid" : "Starting bid",
                                style: KuduTypography.bodySmall
                                    .copyWith(fontSize: 11),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _money(p.price),
                                  style: KuduTypography.titleLarge
                                      .copyWith(fontSize: 17),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (increment != null && increment > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: KuduColors.successSoft,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              "+${_money(p.bidIncrement)}",
                              style: KuduTypography.labelMedium.copyWith(
                                fontSize: 10.5,
                                color: KuduColors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    KuduButton(
                      label: _isLive ? "Place bid" : "View lot",
                      size: KuduButtonSize.sm,
                      variant: _isLive
                          ? KuduButtonVariant.primary
                          : KuduButtonVariant.dark,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: _open,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
