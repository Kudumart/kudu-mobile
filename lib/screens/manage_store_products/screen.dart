import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/colors.dart';
import 'package:kudu/core/constants.dart';
import 'package:kudu/core/images.dart';

import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:kudu/models/get_product_model.dart';
import 'package:kudu/models/get_store_model.dart';
import 'package:kudu/providers/store_viewmodel.dart';
import 'package:provider/provider.dart';

import '../../models/enums_and_extensions.dart';
import '../../app/routes/routes.dart';

part 'widgets/product_card.dart';
part 'widgets/checkout_calculator.dart';
part 'widgets/quantity_mutator.dart';
part 'widgets/edit_button.dart';

class StoreProductsScreen extends StatefulWidget {
  final GetStoreModel store;
  const StoreProductsScreen(this.store, {super.key});

  @override
  State<StoreProductsScreen> createState() => _StoreProductsScreenState();
}

class _StoreProductsScreenState extends State<StoreProductsScreen> {
  // final List<Product> products = [
  //   ...sampleProducts,
  //   ...sampleProducts,
  //   ...sampleProducts
  // ];

  late final GetProductModel product;

  @override
  void initState() {
    super.initState();
    product = GetProductModel();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {

    });
  }

  void getProducts(){
    Provider.of<StoreViewModel>(context, listen: false).getVendorsProducts(context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: KuduColors.cream,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await AddProductScreenRoute(
            product,
            storeId: widget.store.id!,
            isEditing: false,
          ).push(context);
          getProducts();
        },
        icon: const Icon(Icons.add_rounded),
        label: Text("New listing",
            style: KuduTypography.labelLarge.copyWith(color: Colors.white)),
      ),
      appBar: KuduAppBar(
        title: "Products",
        subtitle: widget.store.name,
      ),
      // _isLoading
      //     ? ListView.separated(
      //         padding: const EdgeInsets.all(0),
      //         itemBuilder: (context, index) => ShimmerProductCard(),
      //         separatorBuilder: (_, __) => const SizedBox(height: 14),
      //         itemCount: model.getproductsModel
      //             .length, // Show 5 shimmer cards while loading
      //       )
      //     :
      body: Consumer<StoreViewModel>(builder: (context, model, child) {
        return SafeArea(
          minimum: const EdgeInsets.fromLTRB(UiConstant.horizontalPadding, 8, UiConstant.horizontalPadding, 0),
          child: Builder(
                builder: (context) {
                  var hasProducts = model.getproductsModel.any((element) => element.storeId == widget.store.id);
                  if(!hasProducts || model.getproductsModel.isEmpty){
                    return Center(
                      child: SingleChildScrollView(
                        child: KuduIllustratedState(
                          illustration: AppUiImage.illoStore,
                          title: "No listings yet",
                          message: "Add your first product with photos, price and condition. Buyers can find it right away.",
                          actionLabel: "Add a product",
                          onAction: () async {
                            await AddProductScreenRoute(
                              product,
                              storeId: widget.store.id!,
                              isEditing: false,
                            ).push(context);
                            getProducts();
                          },
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemBuilder: (context, index) {
                        final products = model.getproductsModel[index];
                        return _CartProductCard(products, widget.store);
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemCount: model.getproductsModel.length,
                    );
                }
              ),
        );
      }),
    );
  }
}
