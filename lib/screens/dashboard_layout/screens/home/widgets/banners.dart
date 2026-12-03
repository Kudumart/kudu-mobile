part of '../screen.dart';

class BannerData {
  final String? assetUrl;
  final String? eyebrow;
  final String? title;
  final String? cta;
  final bool darkText;
  final VoidCallback? onTap;
  final AdvertData? data;

  BannerData({
    this.assetUrl,
    this.eyebrow,
    this.title,
    this.cta,
    this.darkText = false,
    this.onTap,
    this.data,
  });
}

class _Banners extends StatefulWidget {
  const _Banners();

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  List<AdvertData> adverts = [];
  int _activeSlide = 0;

  List<BannerData> _editorialSlides(BuildContext context) => [
        BannerData(
          assetUrl: 'assets/images/home_hero_shop.jpg',
          eyebrow: 'VERIFIED FINDS',
          title: 'Curated tech,\nfashion & more.',
          cta: 'Shop trending',
          darkText: false,
          onTap: () => ProductSearchScreenRoute(
            SearchFilter(category: "Trending", trending: true),
          ).push(context),
        ),
        BannerData(
          assetUrl: 'assets/images/home_hero_auctions.jpg',
          eyebrow: 'LIVE AUCTIONS',
          title: 'Bid smart.\nWin big today.',
          cta: 'Explore bids',
          darkText: false,
          onTap: () => const AuctionLandingScreenRoute().push(context),
        ),
        BannerData(
          assetUrl: 'assets/images/home_hero_pay.jpg',
          eyebrow: 'FLEXIBLE PAYMENTS',
          title: 'Pay on delivery\nor split it.',
          cta: 'Browse deals',
          darkText: true,
          onTap: () {
            Provider.of<HomeViewModel>(context, listen: false)
                .fetchCategories(context: context);
            const CategoriesScreenRoute().push(context);
          },
        ),
      ];

  @override
  void initState() {
    super.initState();
    // Hero carousel shows only the curated 3D editorial slides.
  }

  Future<void> loadAdverts() async {
    final model = Provider.of<HomeViewModel>(context, listen: false);
    var response = await model.fetchAdverts(context: context);
    final approved = (response?.data ?? [])
        .where((a) => a.showOnHomepage == true && a.status == "approved")
        .toList();
    if (mounted) {
      setState(() => adverts = approved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = <BannerData>[
      ..._editorialSlides(context),
    ];

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 184,
            viewportFraction: 0.91,
            initialPage: 0,
            enableInfiniteScroll: slides.length > 1,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 650),
            autoPlayCurve: Curves.easeOutCubic,
            enlargeCenterPage: true,
            enlargeFactor: 0.14,
            onPageChanged: (index, _) {
              if (mounted) setState(() => _activeSlide = index);
            },
          ),
          items: slides.map((banner) {
            if (banner.data != null) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  onTap: () async {
                    if (banner.data?.productId != null) {
                      ProductDetailsScreenRoute(banner.data?.productId ?? "")
                          .push(context);
                    } else if (banner.data?.link != null) {
                      var uri = Uri.parse(banner.data?.link ?? "");
                      if (await canLaunchUrl(uri)) {
                        launchUrl(uri);
                      }
                    }
                  },
                  child: AppImage(
                    imgUrl: banner.data?.mediaUrl ?? "",
                    height: 184,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    borderColor: Colors.transparent,
                    borderWidth: 0,
                  ),
                ),
              );
            }

            final textColor =
                banner.darkText ? KuduColors.navy : Colors.white;
            final pillBg =
                banner.darkText ? KuduColors.navy : Colors.white;
            final pillFg =
                banner.darkText ? Colors.white : KuduColors.navy;

            return KuduPressable(
              onTap: banner.onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      banner.assetUrl!,
                      fit: BoxFit.cover,
                    ),
                    // Subtle left-side scrim for guaranteed legibility
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: banner.darkText
                              ? [
                                  KuduColors.primarySoft.withValues(alpha: 0.92),
                                  KuduColors.primarySoft.withValues(alpha: 0.35),
                                  Colors.transparent,
                                ]
                              : [
                                  KuduColors.navyDark.withValues(alpha: 0.88),
                                  KuduColors.navyDark.withValues(alpha: 0.35),
                                  Colors.transparent,
                                ],
                          stops: const [0.0, 0.56, 1.0],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: banner.darkText
                                  ? KuduColors.primary.withValues(alpha: 0.14)
                                  : Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              banner.eyebrow ?? '',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: banner.darkText
                                    ? KuduColors.primaryDark
                                    : KuduColors.primaryLight,
                              ),
                            ),
                          ),
                          Text(
                            banner.title ?? '',
                            style: KuduTypography.headlineLarge.copyWith(
                              fontSize: 21,
                              height: 1.15,
                              color: textColor,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: pillBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  banner.cta ?? 'Explore',
                                  style: KuduTypography.labelMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: pillFg,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: pillFg,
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
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final active = i == _activeSlide % slides.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: active ? 22 : 6,
              decoration: BoxDecoration(
                color: active ? KuduColors.primary : KuduColors.navy.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }
}
