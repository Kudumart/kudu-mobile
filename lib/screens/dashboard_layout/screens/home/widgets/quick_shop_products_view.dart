part of '../screen.dart';

class _QuickShopProductsView extends StatefulWidget {
  const _QuickShopProductsView();

  @override
  State<_QuickShopProductsView> createState() => _QuickShopProductsViewState();
}

class _QuickShopProductsViewState extends State<_QuickShopProductsView> {
  var loading = true;
  ProductsListModel? products;
  String? _lastCountry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentCountry = Provider.of<CountryService>(context).selectedCountryValue;
    if (_lastCountry != currentCountry) {
      _lastCountry = currentCountry;
      getProducts();
    }
  }

  Future<void> getProducts() async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }
    products = await Provider.of<HomeViewModel>(context, listen: false).fetchAllProducts(
      context: context,
      force: true,
    );
    loading = false;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return SizedBox(
        height: 330,
        child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 2,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ProductCardView1(ProductData(), isLoading: true),
              );
            }),
      );
    }

    final productList = products?.data ?? [];
    if (productList.isEmpty) {
      final selectedCountry = Provider.of<CountryService>(context, listen: false).selectedCountry;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.xl),
          border: Border.all(color: KuduColors.borderSubtle),
        ),
        child: Row(
          children: [
            Image.asset(AppUiImage.illoBag, height: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nothing listed in ${selectedCountry.label} yet",
                      style: KuduTypography.titleMedium),
                  const SizedBox(height: 2),
                  Text("Try another country from the top bar, or check back soon.",
                      style: KuduTypography.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 330,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: productList.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ProductCardView1(productList[index]),
          );
        },
      ),
    );
  }
}
