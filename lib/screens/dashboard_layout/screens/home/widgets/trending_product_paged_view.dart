part of '../screen.dart';

class _TrendingProductPagedView extends StatefulWidget {
  const _TrendingProductPagedView();

  @override
  State<_TrendingProductPagedView> createState() =>
      _TrendingProductPagedViewState();
}

class _TrendingProductPagedViewState extends State<_TrendingProductPagedView> {
  final PageController _pageController = PageController();
  List<_TwoProductsRowPage>? _twoProductsPerPage;
  int _activeIndex = 0;
  int length = 2;

  String? _lastCountry;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentCountry = Provider.of<CountryService>(context).selectedCountryValue;
    if (_lastCountry != currentCountry) {
      _lastCountry = currentCountry;
      getProducts();
    }
  }

  ProductsListModel? products;
  Future<void> getProducts() async {
    products = await Provider.of<HomeViewModel>(context, listen: false).fetchAllProducts(
      context: context,
      isPopular: true,
      force: true,
    );
    if (products?.data?.isNotEmpty ?? false) {
      final list = products?.data ?? [];
      _twoProductsPerPage = [];
      for (var index = 0; index < list.length; index += 2) {
        final end = index + 2 < list.length ? index + 2 : list.length;
        _twoProductsPerPage!.add(
          _TwoProductsRowPage(list.sublist(index, end)),
        );
      }
      length = _twoProductsPerPage?.length ?? 2;
    } else {
      _twoProductsPerPage = [];
      length = 0;
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = _twoProductsPerPage?.length ?? length;
    return SizedBox(
      height: 335,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PageView(
                  controller: _pageController,
                  onPageChanged: _changeActiveIndex,
                  children: _twoProductsPerPage ?? [
                    _TwoProductsRowPage([ProductData(), ProductData()], loading: true),
                    _TwoProductsRowPage([ProductData(), ProductData()], loading: true),
                  ],
                ),
                if (totalPages > 1 && _activeIndex > 0)
                  Positioned(
                    left: 2,
                    child: _NavArrowButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  ),
                if (totalPages > 1 && _activeIndex < totalPages - 1)
                  Positioned(
                    right: 2,
                    child: _NavArrowButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (totalPages > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(totalPages.clamp(0, 8), (i) {
                final active = i == _activeIndex.clamp(0, 7);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: active ? 20 : 6,
                  decoration: BoxDecoration(
                    color: active ? KuduColors.navy : KuduColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  _changeActiveIndex(int newIndex) {
    setState(() => _activeIndex = newIndex);
  }
}

class _NavArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: KuduShadows.card,
      ),
      child: KuduIconButton(
        icon: icon,
        size: 36,
        iconSize: 22,
        onPressed: onTap,
      ),
    );
  }
}

class _TwoProductsRowPage extends StatelessWidget {
  final List<ProductData> products;
  final bool loading;
  const _TwoProductsRowPage(this.products,{this.loading = false});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      ProductCardView1(products[0],isLoading: loading),
      const SizedBox(width: 10),
      if (products.length > 1) ProductCardView1(products[1],isLoading: loading),
    ]);
  }
}
