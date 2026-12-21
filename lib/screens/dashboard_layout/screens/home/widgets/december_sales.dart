part of '../screen.dart';

// December Sales: slashed trending products, shown for the whole of December
// (Lagos time) and hidden automatically from 1 January. Rules live in
// core/utils/december_sale.dart, the same as the website's.

const _dsNavy = Color(0xFF101C33);
const _dsNavy2 = Color(0xFF1C2E52);
const _dsPlum = Color(0xFF2A1D3E);
const _dsGold = Color(0xFFFFC56B);
const _dsGoldLight = Color(0xFFFFE3A8);

bool _reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Loads trending products and keeps the December deals among them.
class _DecemberSales extends StatefulWidget {
  const _DecemberSales();

  @override
  State<_DecemberSales> createState() => _DecemberSalesState();
}

class _DecemberSalesState extends State<_DecemberSales> {
  List<ProductData>? _deals;
  String? _lastCountry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isDecemberSale()) return;
    final country = Provider.of<CountryService>(context).selectedCountryValue;
    if (_lastCountry != country) {
      _lastCountry = country;
      _load();
    }
  }

  Future<void> _load() async {
    final res = await Provider.of<HomeViewModel>(context, listen: false)
        .fetchAllProducts(context: context, isPopular: true, force: true);
    if (mounted) setState(() => _deals = decemberDeals(res?.data));
  }

  void _openAll() {
    final deals = _deals ?? const <ProductData>[];
    Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => _DecemberSalesScreen(deals: deals)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isDecemberSale() || (_deals != null && _deals!.isEmpty)) {
      return const SizedBox.shrink();
    }
    final deals = _deals;
    const hp = UiConstant.horizontalPadding;
    const railHeight = 292.0;
    const overlap = 104.0;

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 30),
      child: Stack(
        children: [
          // Banner background, ending under the top of the cards.
          const Positioned(
            left: hp,
            right: hp,
            top: 0,
            bottom: railHeight - overlap,
            child: _DecemberBackdrop(),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(hp + 18, 20, hp + 14, 0),
                child: _DecemberBannerContent(
                  saving: biggestSaving(deals ?? const []),
                  count: deals?.length ?? 0,
                  onShopAll: deals == null ? null : _openAll,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: railHeight,
                child: deals == null
                    ? ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: hp + 8),
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, __) => ProductCardView1(ProductData(), isLoading: true),
                      )
                    : _CoverflowRail(deals: deals.take(16).toList()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Navy night-sky panel with glow and falling snow.
class _DecemberBackdrop extends StatelessWidget {
  const _DecemberBackdrop();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_dsNavy, _dsNavy2, _dsPlum],
            stops: [0, 0.6, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -80,
              top: -90,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    _dsGold.withValues(alpha: 0.30),
                    KuduColors.primary.withValues(alpha: 0.10),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
            const Positioned.fill(child: _Snowfall()),
          ],
        ),
      ),
    );
  }
}

/// Eyebrow, shimmering title, 3D gift, subtitle, countdown, CTA.
class _DecemberBannerContent extends StatelessWidget {
  final int saving;
  final int count;
  final VoidCallback? onShopAll;

  const _DecemberBannerContent({required this.saving, required this.count, this.onShopAll});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _dsGold.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: _dsGold.withValues(alpha: 0.30)),
          ),
          child: Text(
            "KUDUMART DECEMBER SALES",
            style: KuduTypography.labelMedium.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: _dsGold,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "December",
                    style: KuduTypography.displayLarge.copyWith(
                      fontSize: 38,
                      height: 1.0,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.6,
                      color: Colors.white,
                    ),
                  ),
                  const _ShimmerText("Sales"),
                ],
              ),
            ),
            const _Gift3D(size: 62),
            const SizedBox(width: 10),
          ],
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(children: [
            if (saving > 0) ...[
              const TextSpan(text: "Up to "),
              TextSpan(
                text: "$saving% off",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              const TextSpan(text: " trending picks"),
            ] else
              const TextSpan(text: "Big price drops on trending picks"),
            if (count > 0) TextSpan(text: " · $count deals"),
            const TextSpan(text: ". Ends 31 December."),
          ]),
          style: KuduTypography.bodyMedium.copyWith(color: const Color(0xFFC9D3E2), height: 1.45),
        ),
        const SizedBox(height: 14),
        const _SaleCountdown(),
        if (onShopAll != null) ...[
          const SizedBox(height: 14),
          KuduPressable(
            onTap: onShopAll,
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                gradient: const LinearGradient(colors: [_dsGold, KuduColors.primary]),
                boxShadow: [
                  BoxShadow(
                    color: KuduColors.primary.withValues(alpha: 0.45),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.card_giftcard_rounded, size: 17, color: Color(0xFF1A1208)),
                  const SizedBox(width: 8),
                  Text(
                    "Shop all December deals",
                    style: KuduTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1208),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF1A1208)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Gold–orange gradient sweeping across the text.
class _ShimmerText extends StatefulWidget {
  final String text;
  const _ShimmerText(this.text);

  @override
  State<_ShimmerText> createState() => _ShimmerTextState();
}

class _ShimmerTextState extends State<_ShimmerText> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = KuduTypography.displayLarge.copyWith(
      fontSize: 38,
      height: 1.05,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.6,
      color: Colors.white,
    );
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: const [KuduColors.primary, _dsGold, Color(0xFFFFF3D6), _dsGold, KuduColors.primary],
          stops: const [0, 0.35, 0.5, 0.65, 1],
          transform: _SlideGradient(_c.value),
        ).createShader(bounds),
        child: child,
      ),
      child: Text(widget.text, style: style),
    );
  }
}

class _SlideGradient extends GradientTransform {
  final double t;
  const _SlideGradient(this.t);

  @override
  Matrix4? transform(Rect bounds, {textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2.4 - 1.2), 0, 0);
}

/// A gift box drawn in 3D that slowly turns and floats.
class _Gift3D extends StatefulWidget {
  final double size;
  const _Gift3D({this.size = 62});

  @override
  State<_Gift3D> createState() => _Gift3DState();
}

class _Gift3DState extends State<_Gift3D> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion(context)) {
      _c
        ..stop()
        ..value = 0.09;
    } else {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _face({required bool top, required double shade}) {
    final s = widget.size;
    final stripe = s * 0.17;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: top
                      ? const [Color(0xFFFFA06B), Color(0xFFFF7A3D)]
                      : const [Color(0xFFFF8F55), KuduColors.primary, Color(0xFFC94A17)],
                ),
              ),
            ),
          ),
          Center(child: Container(width: stripe, height: s, color: _dsGold)),
          if (top) Center(child: Container(width: s, height: stripe, color: _dsGold)),
          if (shade > 0)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.black.withValues(alpha: shade),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 1.5,
      height: s * 1.7,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final turn = _c.value * 2 * math.pi;
          final bob = math.sin(_c.value * 2 * math.pi * 4) * 4;
          const tilt = -0.38;

          Matrix4 base() => Matrix4.identity()
            ..setEntry(3, 2, 0.0016)
            ..rotateX(tilt);

          // Side faces, drawn back to front.
          final sides = List.generate(4, (i) => turn + i * math.pi / 2)
              .where((a) => math.cos(a) > 0)
              .toList()
            ..sort((a, b) => math.cos(a).compareTo(math.cos(b)));

          return Transform.translate(
            offset: Offset(0, bob),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft shadow.
                Positioned(
                  bottom: 0,
                  child: Container(
                    width: s * (1.05 - bob.abs() / 60),
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: RadialGradient(colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.transparent,
                      ]),
                    ),
                  ),
                ),
                for (final a in sides)
                  Transform(
                    alignment: Alignment.center,
                    transform: base()
                      ..rotateY(a)
                      ..translateByDouble(0, 0, s / 2, 1),
                    child: _face(top: false, shade: (1 - math.cos(a)) * 0.35),
                  ),
                Transform(
                  alignment: Alignment.center,
                  transform: base()
                    ..rotateY(turn)
                    ..rotateX(math.pi / 2)
                    ..translateByDouble(0, 0, s / 2, 1),
                  child: _face(top: true, shade: 0),
                ),
                // Bow on top.
                Transform.translate(
                  offset: Offset(0, -s * 0.66),
                  child: SizedBox(
                    width: s * 0.7,
                    height: s * 0.3,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Transform.rotate(angle: -0.4, child: _loop(s)),
                        Transform.rotate(angle: 0.4, child: _loop(s)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _loop(double s) => Container(
        width: s * 0.3,
        height: s * 0.2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s),
          border: Border.all(color: _dsGold, width: s * 0.05),
          color: _dsGoldLight.withValues(alpha: 0.15),
        ),
      );
}

/// Snowflakes drifting down the banner.
class _Snowfall extends StatefulWidget {
  const _Snowfall();

  @override
  State<_Snowfall> createState() => _SnowfallState();
}

class _SnowfallState extends State<_Snowfall> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 24));

  static final List<_Flake> _flakes = List.generate(34, (i) {
    double r(int n) => ((math.sin(i * 12.9898 + n * 78.233) * 43758.5453) % 1 + 1) % 1;
    return _Flake(
      x: r(1),
      size: 1.2 + r(2) * 2.4,
      speed: 1 + (r(3) * 2).floor() + r(3),
      phase: r(4),
      drift: (r(5) - 0.5) * 30,
      opacity: 0.35 + r(6) * 0.6,
    );
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: CustomPaint(painter: _SnowPainter(_c, _flakes)),
    );
  }
}

class _Flake {
  final double x, size, speed, phase, drift, opacity;
  const _Flake({
    required this.x,
    required this.size,
    required this.speed,
    required this.phase,
    required this.drift,
    required this.opacity,
  });
}

class _SnowPainter extends CustomPainter {
  final Animation<double> t;
  final List<_Flake> flakes;
  _SnowPainter(this.t, this.flakes) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final f in flakes) {
      // Whole-number speeds keep each flake's path seamless when the loop restarts.
      final p = (t.value * f.speed.floorToDouble() + f.phase) % 1;
      final y = p * (size.height + 20) - 10;
      final x = f.x * size.width + math.sin(p * math.pi * 4) * f.drift;
      paint.color = Colors.white.withValues(alpha: f.opacity);
      canvas.drawCircle(Offset(x, y), f.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) => false;
}

/// Days / hours / minutes / seconds to the end of 31 December, flipping as they change.
class _SaleCountdown extends StatefulWidget {
  const _SaleCountdown();

  @override
  State<_SaleCountdown> createState() => _SaleCountdownState();
}

class _SaleCountdownState extends State<_SaleCountdown> {
  Duration _left = saleTimeLeft();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _left = saleTimeLeft());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final units = [
      (_left.inDays, "DAYS"),
      (_left.inHours % 24, "HRS"),
      (_left.inMinutes % 60, "MIN"),
      (_left.inSeconds % 60, "SEC"),
    ];
    return Row(
      children: [
        for (final (i, (value, label)) in units.indexed) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(child: _FlipTile(value: value, label: label)),
        ],
      ],
    );
  }
}

class _FlipTile extends StatelessWidget {
  final int value;
  final String label;
  const _FlipTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0.04)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, anim) => AnimatedBuilder(
              animation: anim,
              child: child,
              builder: (context, child) => Transform(
                alignment: Alignment.topCenter,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.004)
                  ..rotateX((1 - anim.value) * -math.pi / 2),
                child: Opacity(opacity: anim.value, child: child),
              ),
            ),
            layoutBuilder: (current, previous) => current ?? const SizedBox.shrink(),
            child: Text(
              value.toString().padLeft(2, '0'),
              key: ValueKey(value),
              style: KuduTypography.headlineMedium.copyWith(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: KuduTypography.labelMedium.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: const Color(0xFF93A1B8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal rail where cards turn in 3D the further they are from the centre.
class _CoverflowRail extends StatefulWidget {
  final List<ProductData> deals;
  const _CoverflowRail({required this.deals});

  @override
  State<_CoverflowRail> createState() => _CoverflowRailState();
}

class _CoverflowRailState extends State<_CoverflowRail> with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  late final AnimationController _enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void initState() {
    super.initState();
    _enter.forward();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const hp = UiConstant.horizontalPadding + 8;
    const gap = 10.0;
    final screen = MediaQuery.sizeOf(context).width;
    final cardWidth = (screen - UiConstant.horizontalPadding * 2 - 10) / 2;
    final still = _reduceMotion(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_scroll, _enter]),
      builder: (context, _) {
        final offset = _scroll.hasClients ? _scroll.offset : 0.0;
        return ListView.separated(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: hp),
          clipBehavior: Clip.none,
          itemCount: widget.deals.length,
          separatorBuilder: (_, __) => const SizedBox(width: gap),
          itemBuilder: (context, i) {
            final centre = hp + i * (cardWidth + gap) + cardWidth / 2 - offset;
            final delta = ((centre - screen / 2) / screen).clamp(-1.0, 1.0);
            // Staggered rise on first appearance.
            final start = (i * 0.08).clamp(0.0, 0.6);
            final rise = Curves.easeOutCubic.transform(
              ((_enter.value - start) / (1 - start)).clamp(0.0, 1.0),
            );
            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..translateByDouble(0, (1 - rise) * 30, 0, 1);
            if (!still) {
              transform
                ..rotateY(-delta * 0.42)
                ..scaleByDouble(1 - delta.abs() * 0.06, 1 - delta.abs() * 0.06, 1, 1);
            }
            return Opacity(
              opacity: rise,
              child: Transform(
                alignment: Alignment.center,
                transform: transform,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _dsNavy.withValues(alpha: 0.22),
                        blurRadius: 24,
                        offset: const Offset(0, 14),
                        spreadRadius: -12,
                      ),
                    ],
                  ),
                  child: ProductCardView1(widget.deals[i]),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// All December deals, with sorting.
class _DecemberSalesScreen extends StatefulWidget {
  final List<ProductData> deals;
  const _DecemberSalesScreen({required this.deals});

  @override
  State<_DecemberSalesScreen> createState() => _DecemberSalesScreenState();
}

class _DecemberSalesScreenState extends State<_DecemberSalesScreen> {
  String _sort = 'saving';

  double _current(ProductData p) {
    final price = double.tryParse(p.price ?? '') ?? 0;
    final d = double.tryParse(p.discountPrice ?? '') ?? 0;
    return d > 0 && d < price ? d : price;
  }

  List<ProductData> get _sorted {
    if (_sort == 'saving') return widget.deals;
    final list = [...widget.deals];
    list.sort((a, b) => _sort == 'low'
        ? _current(a).compareTo(_current(b))
        : _current(b).compareTo(_current(a)));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    const hp = UiConstant.horizontalPadding;
    final deals = _sorted;
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: const KuduAppBar(title: "December Sales"),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(hp, 8, hp, 0),
              child: Stack(
                children: [
                  const Positioned.fill(child: _DecemberBackdrop()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 20, 14, 20),
                    child: _DecemberBannerContent(
                      saving: biggestSaving(widget.deals),
                      count: widget.deals.length,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(hp, 20, hp, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (key, label) in const [
                    ('saving', 'Biggest saving'),
                    ('low', 'Lowest price'),
                    ('high', 'Highest price'),
                  ])
                    KuduChip(
                      label: label,
                      selected: _sort == key,
                      onTap: () => setState(() => _sort = key),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(hp, 0, hp, 40),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
                mainAxisExtent: 292,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => ProductCardView1(deals[i]),
                childCount: deals.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
