import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/extensions.dart';
import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:shimmer/shimmer.dart';

import '../../../models/enums_and_extensions.dart';
import '../../../models/home/products_list_model.dart';
import '../../colors.dart';
import '../../constants.dart';
import '../../design_system/design_system.dart';
import '../../images.dart';
import '../bookmark_button.dart';
import '../product_condition.dart';
import '../../../app/locator.dart';
import '../../../services/country_service.dart';
import '../../utils/december_sale.dart';

part 'sub_widgets/image_view.dart';
part 'sub_widgets/add_button.dart';
part 'sub_widgets/location.dart';
part 'sub_widgets/price_view.dart';

class ProductCardView1 extends StatelessWidget {
  final ProductData product;
  final bool isLoading;
  final bool showVerifiedStatus;
  final Widget? bottomWidget;
  final num? overridePrice;

  const ProductCardView1(
    this.product, {
    this.isLoading = false,
    this.showVerifiedStatus = true,
    this.bottomWidget,
    this.overridePrice,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: _widthPerProductCard(context),
          height: context.height * 0.3,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(11.0),
          ),
        ),
      );
    }

    return KuduPressable(
      onTap: () {
        if (product.isSoldOut) {
          return;
        }
        if (product.isAuction) {
          BidDetailsScreenRoute(product).push(context);
        } else {
          ProductDetailsScreenRoute(product.id ?? "").push(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        constraints: BoxConstraints(
          maxWidth: _widthPerProductCard(context),
          maxHeight: 292,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: KuduColors.borderSubtle),
          borderRadius: BorderRadius.circular(16),
          color: KuduColors.surface,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ImageView(
                        imageUrls: productImages,
                        status: product.condition?.toProductCondition ?? ProductCondition.brandNew,
                        product: product,
                        showVerifiedStatus: showVerifiedStatus,
                      ),
                    ),
                    // Under the photo, so it doesn't cover the photo count or save button.
                    if (showDecemberTag) _DecemberSaleBand(percent: discountPercent(product)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.name ?? "",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                color: KuduColors.ink,
                fontWeight: FontWeight.w600,
                height: 1.25,
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 6),
            _PriceView(
              formattedPrice: hasDiscount() ? formatDiscountPrice() : formatPrice(),
              originalPrice: hasDiscount() ? formatPrice() : null,
              trailingWidget: bottomWidget,
            ),
          ],
        ),
      ),
    );
  }

  double _widthPerProductCard(BuildContext context) {
    const maxSpacingBetweenProducts = 10;
    return (MediaQuery.sizeOf(context).width -
            (UiConstant.horizontalPadding * 2) -
            maxSpacingBetweenProducts) /
        2;
  }

  List<String> get productImages {
    var listToReturn = <String>[];
    if (product.imageUrl != null) {
      listToReturn.add(product.imageUrl!);
    }
    if (product.additionalImages != null) {
      product.additionalImages!.forEach((e) {
        listToReturn.add(e.toString());
      });
    }
    listToReturn = listToReturn.toSet().toList();
    return listToReturn;
  }

  String formatPrice() {
    final symbol = product.store?.currency?.symbol ?? locator<CountryService>().currencySymbol;
    final format = NumberFormat.currency(locale: "en-US", symbol: symbol);
    if (overridePrice != null && overridePrice! > 0) {
      return format.format(overridePrice);
    }
    return format.format(num.tryParse(product.price ?? "") ?? 0);
  }

  String formatDiscountPrice() {
    final symbol = product.store?.currency?.symbol ?? locator<CountryService>().currencySymbol;
    final format = NumberFormat.currency(locale: "en-US", symbol: symbol);
    return format.format(num.tryParse(product.discountPrice ?? "") ?? 0);
  }

  /// Slashed, in-stock, non-auction products are tagged during December.
  bool get showDecemberTag =>
      hasDiscount() && !product.isSoldOut && !product.isAuction && isDecemberSale();

  bool hasDiscount(){
    if (overridePrice != null) return false;
    final disc = num.tryParse(product.discountPrice ?? "") ?? 0;
    final price = num.tryParse(product.price ?? "") ?? 0;
    return disc > 0 && disc < price;
  }

  String get description{
    var description = product.description;
    var otherDetails = product.specification;
    if((description ?? "").isEmpty && (otherDetails ?? "").isEmpty){
      return "Seller didn't provide any description of this product at this time. Kindly reach out to the seller to get more direct and up-to-date information about the product";
    }

    return "${description?.trim()}\n\n${otherDetails?.trim()}";
  }

  String get location{
    if(product.store == null){
      return "Not Available";
    }
    if(product.store?.location == null){
      return "Not Available";
    }
    try{
      var city = product.store?.location?.city?.toString().trim() ?? "";
      var state = product.store?.location?.state?.toString().trim() ?? "";
      var country = product.store?.location?.country?.toString().trim() ?? "";

      var stringToReturn = city;
      if(city != state && state != ""){
        stringToReturn += ", $state";
      }
      if(city != country && country != ""){
        stringToReturn += ", $country";
      }
      return stringToReturn;
    }catch(_){
      return "Not Available";
    }
  }
}

/// "December Sale  -40%" band across the bottom of the product image.
class _DecemberSaleBand extends StatelessWidget {
  final int percent;
  const _DecemberSaleBand({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [
          Color(0xEB101C33),
          Color(0xDB1C2E52),
          Color(0xE6F36B31),
        ], stops: [0, 0.6, 1]),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard_rounded, size: 11, color: Color(0xFFFFC56B)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              "DECEMBER SALE",
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: KuduTypography.labelMedium.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: Colors.white,
              ),
            ),
          ),
          if (percent > 0)
            Text(
              "-$percent%",
              style: KuduTypography.labelMedium.copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFFFC56B),
              ),
            ),
        ],
      ),
    );
  }
}
