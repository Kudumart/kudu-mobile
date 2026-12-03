import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/shared_widgets/product_card_view_1/product_card_view_1.dart';
import 'package:provider/provider.dart';

import '../../models/home/products_list_model.dart';
import '../../models/search_filter.dart';
import '../../core/colors.dart';
import '../../core/constants.dart';
import '../../core/images.dart';
import '../../providers/chat_view_model.dart';
import '../../providers/home_provider.dart';
import '../../services/country_service.dart';

part 'widgets/search_bar.dart';

class ProductSearchScreen extends StatefulWidget {
  final SearchFilter? searchFilter;
  const ProductSearchScreen({this.searchFilter, super.key});

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  final Debouncer _debouncer = Debouncer(milliseconds: 300);
  late TextEditingController searchController;
  ProductsListModel? products;
  bool loading = false;
  String? _lastCountry;

  @override
  void initState() {
    super.initState();
    final initialSearch = Provider.of<HomeViewModel>(context, listen: false).searchValue;
    searchController = TextEditingController(text: initialSearch);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProducts();
    });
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

  Future<void> getProducts({String? searchTerm, bool showLoader = false}) async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    final provider = Provider.of<HomeViewModel>(context, listen: false);
    final query = searchTerm ?? (searchController.text.isNotEmpty ? searchController.text : provider.searchValue);

    if (widget.searchFilter?.isSubCategory ?? false) {
      products = await provider.fetchProductsBySubCategory(
        context: context,
        subCategory: widget.searchFilter?.subCategory ?? "",
        force: true,
        search: query.isEmpty ? null : query,
        isPopular: widget.searchFilter?.trending ?? false,
      );
    } else if (widget.searchFilter?.isCondition ?? false) {
      products = await provider.fetchProductsByCondition(
        context: context,
        condition: widget.searchFilter?.condition ?? "",
        force: true,
        search: query.isEmpty ? null : query,
        isPopular: widget.searchFilter?.trending ?? false,
      );
    } else if (widget.searchFilter?.isMainCategory ?? false) {
      products = await provider.fetchProductsByCategory(
        context: context,
        categoryId: widget.searchFilter?.categoryId ?? "",
        force: true,
        search: query.isEmpty ? null : query,
        isPopular: widget.searchFilter?.trending ?? false,
      );
    } else {
      products = await provider.fetchAllProducts(
        context: context,
        search: query.isEmpty ? null : query,
        force: true,
        isPopular: widget.searchFilter?.trending ?? false,
      );
    }

    if (query.isNotEmpty && products?.data != null) {
      products!.data = provider.sortProductsByRelevance(products!.data!, query);
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (c,result){
        Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
      },
      child: GestureDetector(
          onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
          child: Scaffold(
        backgroundColor: KuduColors.cream,
            appBar: KuduAppBar(
        title: widget.searchFilter?.category ?? "Search",
        onBack: (){
                  Navigator.of(context).pop();
                  Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
                },
        bottom: SearchBarWithFilter(controller: searchController,onChanged: (s){
                _debouncer.run(() {
                  getProducts(searchTerm: s);
                });
              },),
      ),
            body: SafeArea(
                minimum: const EdgeInsets.fromLTRB(UiConstant.horizontalPadding, 12, UiConstant.horizontalPadding, 0),
                child: Builder(
                  builder: (context) {
                    if((products?.data ?? []).isEmpty && !loading){
                      return Center(
                        child: SingleChildScrollView(
                          child: KuduIllustratedState(
                            illustration: AppUiImage.illoBag,
                            title: "Nothing here yet",
                            message: searchController.text.trim().isNotEmpty
                                ? "No results for “${searchController.text.trim()}”. Try a shorter or different keyword."
                                : "We couldn't find products in this category. Check back soon or explore other categories.",
                            actionLabel: "Browse categories",
                            onAction: () => const CategoriesScreenRoute().push(context),
                          ),
                        ),
                      );
                    }

                    if(loading){
                      return SingleChildScrollView(
                        child: Wrap(
                          direction: Axis.horizontal,
                          runSpacing: 16,
                          spacing: 10,
                          children: (["","","","","","","","","",""]).map((product) => ProductCardView1(ProductData(),isLoading: true)).toList(),
                        ),
                      );
                    }

                    final results = products?.data ?? [];
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            results.length == 1 ? "1 result" : "${results.length} results",
                            style: KuduTypography.labelMedium.copyWith(color: KuduColors.muted),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            direction: Axis.horizontal,
                            runSpacing: 16,
                            spacing: 10,
                            children: results.map((product) => ProductCardView1(product)).toList(),
                          ),
                        ],
                      ),
                    );
                  }
                )),
          ),
      ),
    );
  }
}
