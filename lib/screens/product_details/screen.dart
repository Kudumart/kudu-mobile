import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/services/recently_viewed_service.dart';
import 'package:kudu/app/auth_gate.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:html/parser.dart';
import 'package:intl/intl.dart';
import 'package:kudu/core/services/utility_storage_service.dart';
import 'package:kudu/models/chat/conversation_list.dart';
import 'package:kudu/models/enums_and_extensions.dart';
import 'package:kudu/core/colors.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/constants.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/utils/helpers.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:kudu/core/shared_widgets/app_button.dart';
import '../../core/shared_widgets/app_image.dart';
import '../../core/shared_widgets/overlay/overlay.dart';
import '../../models/home/products_list_model.dart';
import '../../models/reviews/review_models.dart';
import '../../core/images.dart';
import '../../core/shared_widgets/product_card_view_2.dart';
import '../../providers/chat_view_model.dart';
import '../../providers/home_provider.dart';
import '../cart/cart_main_screen.dart';

part 'widgets/contact_seller_buttons.dart';
part 'widgets/location_and_usage_status.dart';
part 'widgets/cart_button.dart';
part 'widgets/images_view.dart';
part 'widgets/rating.dart';
part 'widgets/reviews_section.dart';
part 'widgets/shipping_cost.dart';
part 'widgets/similar_products.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productID;
  const ProductDetailsScreen({required this.productID, super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int cartCount = 0;
  ProductData? product;
  List<ProductData> vendorProducts = [];
  late HomeViewModel homeViewModel;

  @override
  initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProduct();
    });
  }

  @override
  void didUpdateWidget(covariant ProductDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productID != widget.productID) {
      getProduct();
    }
  }

  Future<void> getProduct() async {
    if (homeViewModel.installmentConfig == null) {
      homeViewModel.fetchInstallmentConfig();
    }
    product = await Provider.of<HomeViewModel>(context, listen: false).fetchProduct(context: context, productId: widget.productID);
    if (product != null) RecentlyViewedService.record(product!);
    if (product?.variants != null && product!.variants!.isNotEmpty) {
      if (product!.variants!.length == 1) {
        selectedVariantIndex = 0;
      }
    }
    loadCartCount();
    final vId = product?.vendor?.id ?? product?.vendorId ?? "";
    if (vId.isNotEmpty) {
      final vProds = await Provider.of<HomeViewModel>(context, listen: false).fetchProductsByVendor(context: context, vendorId: vId);
      vendorProducts = vProds.where((p) => p.id != (product?.id ?? widget.productID)).toList();
    }
    if(mounted){
      setState(() {

      });
    }
  }

  Future<void> loadCartCount() async {
    cartCount = await Provider.of<HomeViewModel>(context, listen: false).getItemCountInCart(context: context);
    if(mounted){
      setState(() {

      });
    }
  }

  List<String> get productImages{
    var listToReturn = <String>[];
    if(product != null && product?.imageUrl != null){
      listToReturn.add(product?.imageUrl ?? "");
    }
    if(product != null && product?.additionalImages != null){
     product?.additionalImages?.forEach((e){
        listToReturn.add(e.toString());
     });
    }
    listToReturn = listToReturn.toSet().toList();
    return listToReturn;
  }

  int? selectedVariantIndex;

  ProductVariant? get selectedVariant {
    if (product?.variants != null &&
        selectedVariantIndex != null &&
        selectedVariantIndex! >= 0 &&
        selectedVariantIndex! < product!.variants!.length) {
      return product!.variants![selectedVariantIndex!];
    }
    return null;
  }

  bool get isCurrentVariantSoldOut {
    if (selectedVariant != null) {
      return selectedVariant!.skuAvailableStock != null && selectedVariant!.skuAvailableStock! <= 0;
    }
    return product?.isSoldOut ?? false;
  }

  String formatPrice() {
    final symbol = product?.store?.currency?.symbol ?? homeViewModel.currencySymbol;
    final format = NumberFormat.currency(locale: "en-US", symbol: symbol);

    if (product?.variants != null && product!.variants!.isNotEmpty) {
      if (selectedVariant != null) {
        final p = num.tryParse(selectedVariant!.skuPrice ?? "") ?? 0;
        return format.format(p);
      }
      final prices = product!.variants!
          .map((v) => num.tryParse(v.skuPrice ?? ""))
          .whereType<num>()
          .where((p) => p > 0)
          .toList();
      if (prices.isNotEmpty) {
        prices.sort();
        if (prices.first < prices.last) {
          return "From ${format.format(prices.first)}";
        }
        return format.format(prices.first);
      }
    }

    return format.format(num.tryParse(product?.price ?? "") ?? 0);
  }

  String formatDiscountPrice() {
    final symbol = product?.store?.currency?.symbol ?? homeViewModel.currencySymbol;
    final format = NumberFormat.currency(locale: "en-US", symbol: symbol);
    return format.format(num.tryParse(product?.discountPrice ?? "") ?? 0);
  }

  bool hasDiscount() {
    if (selectedVariant != null) {
      final offer = num.tryParse(selectedVariant!.offerSalePrice ?? "") ?? 0;
      final sku = num.tryParse(selectedVariant!.skuPrice ?? "") ?? 0;
      return offer > 0 && offer < sku;
    }
    final disc = num.tryParse(product?.discountPrice ?? "") ?? 0;
    final price = num.tryParse(product?.price ?? "") ?? 0;
    return disc > 0 && disc < price;
  }

  String formatCurrentPrice() {
    final symbol = product?.store?.currency?.symbol ?? homeViewModel.currencySymbol;
    final format = NumberFormat.currency(locale: "en-US", symbol: symbol);

    if (product?.variants != null && product!.variants!.isNotEmpty) {
      if (selectedVariant != null) {
        final offer = num.tryParse(selectedVariant!.offerSalePrice ?? "") ?? 0;
        final sku = num.tryParse(selectedVariant!.skuPrice ?? "") ?? 0;
        if (offer > 0 && offer < sku) {
          return format.format(offer);
        }
        return format.format(sku);
      }
      final prices = product!.variants!
          .map((v) {
            final offer = num.tryParse(v.offerSalePrice ?? "") ?? 0;
            final sku = num.tryParse(v.skuPrice ?? "") ?? 0;
            return (offer > 0 && offer < sku) ? offer : sku;
          })
          .whereType<num>()
          .where((p) => p > 0)
          .toList();
      if (prices.isNotEmpty) {
        prices.sort();
        if (prices.first < prices.last) {
          return "From ${format.format(prices.first)}";
        }
        return format.format(prices.first);
      }
    }

    if (hasDiscount()) {
      return formatDiscountPrice();
    }
    return formatPrice();
  }

  String formatOriginalPrice() {
    final symbol = product?.store?.currency?.symbol ?? homeViewModel.currencySymbol;
    final format = NumberFormat.currency(locale: "en-US", symbol: symbol);
    if (selectedVariant != null) {
      final sku = num.tryParse(selectedVariant!.skuPrice ?? "") ?? 0;
      return format.format(sku);
    }
    return format.format(num.tryParse(product?.price ?? "") ?? 0);
  }

  int getDiscountPercentage() {
    num orig = 0;
    num curr = 0;
    if (selectedVariant != null) {
      orig = num.tryParse(selectedVariant!.skuPrice ?? "") ?? 0;
      curr = num.tryParse(selectedVariant!.offerSalePrice ?? "") ?? 0;
    } else {
      orig = num.tryParse(product?.price ?? "") ?? 0;
      curr = num.tryParse(product?.discountPrice ?? "") ?? 0;
    }
    if (orig > 0 && curr > 0 && curr < orig) {
      return (((orig - curr) / orig) * 100).round();
    }
    return 0;
  }

  bool get isVehicleOrProperty {
    final subCatName = product?.subCategory?.name?.toLowerCase() ?? "";
    final name = product?.name?.toLowerCase() ?? "";
    if (subCatName.contains("vehicle") || subCatName.contains("car") || subCatName.contains("auto") || subCatName.contains("truck")) return true;
    if (subCatName.contains("property") || subCatName.contains("house") || subCatName.contains("real estate") || subCatName.contains("land") || subCatName.contains("apartment") || subCatName.contains("building")) return true;
    if (name.contains("toyota") || name.contains("mercedes") || name.contains("honda") || name.contains("hyundai") || name.contains("duplex") || name.contains("mansion") || name.contains("bedroom apartment")) return true;
    return false;
  }

  String get description{
    var description = product?.description;
    var otherDetails = product?.specification;
    if((description ?? "").isEmpty && (otherDetails ?? "").isEmpty){
      return "Seller didn't provide any description of this product at this time. Kindly reach out to the seller to get more direct and up-to-date information about the product";
    }
    return "${description?.trim()}";
  }

  String get location{
    if(product?.store == null){
      return "Not Available";
    }
    if(product?.store?.location == null){
      return "Not Available";
    }
    try{
      var city = product?.store?.location?.city?.toString().trim() ?? "";
      var state = product?.store?.location?.state?.toString().trim() ?? "";
      var country = product?.store?.location?.country?.toString().trim() ?? "";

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

  bool get isLoggedIn =>
      StorageService().getBool('isLoggedIn') == true ||
      (StorageService().getString('token')?.isNotEmpty ?? false) ||
      homeViewModel.isLoggedIn;

  int quantityToAdd = 1;
  bool _addingToCart = false;
  bool _buyingNow = false;
  bool _togglingSaved = false;

  Future<void> addToCart() async {
    final variants = product?.variants;
    if (variants != null && variants.isNotEmpty) {
      if (selectedVariantIndex == null) {
        AppUiOverlay().showErrorSnackbarMessage(context,
            message: "Please select an option before adding to cart");
        return;
      }
      if (isCurrentVariantSoldOut) {
        AppUiOverlay().showErrorSnackbarMessage(context,
            message: "The selected option is sold out");
        return;
      }
    }

    final variant = selectedVariant;
    var response = await homeViewModel.addProductToCart(
      productId: product?.id ?? "",
      quantity: quantityToAdd > 0 ? quantityToAdd : 1,
      skuId: variant?.skuId,
      skuAttr: variant?.skuAttr,
      context: context,
    );
    if(response){
      if(mounted){
        setState(() {
          quantityToAdd = 1;
        });
      }
    }
  }

  Future<void> handleBuyNow() async {
    if (_buyingNow || _addingToCart) return;
    if (!isLoggedIn) {
      AuthGate.show(context);
      return;
    }
    setState(() => _buyingNow = true);
    try {
      await _buyNow();
    } finally {
      if (mounted) setState(() => _buyingNow = false);
    }
  }

  Future<void> _buyNow() async {
    if (isLoggedIn) {
      final variants = product?.variants;
      if (variants != null && variants.isNotEmpty) {
        if (selectedVariantIndex == null) {
          AppUiOverlay().showErrorSnackbarMessage(context,
              message: "Please select an option before proceeding");
          return;
        }
        if (isCurrentVariantSoldOut) {
          AppUiOverlay().showErrorSnackbarMessage(context,
              message: "The selected option is sold out");
          return;
        }
      }

      if (quantityToAdd == 0) quantityToAdd = 1;
      final variant = selectedVariant;
      var response = await homeViewModel.addProductToCart(
        productId: product?.id ?? "",
        quantity: quantityToAdd,
        skuId: variant?.skuId,
        skuAttr: variant?.skuAttr,
        context: context,
      );
      if (response) {
        await loadCartCount();
        if (mounted) {
          KuduNav.push(context, const CartMainScreen());
        }
      }
    } else {
      AuthGate.show(context);
    }
  }

  void _openMakeOfferModal(BuildContext context) {
    final offerPriceController = TextEditingController();
    final offerMessageController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Make an Offer",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "Listed Price: ${formatCurrentPrice()}",
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: offerPriceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "Your Offered Price (${homeViewModel.currencySymbol})",
                  prefixText: "${homeViewModel.currencySymbol} ",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: const Color(0xFFF9F9F9),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: offerMessageController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: "Message to seller (optional)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: const Color(0xFFF9F9F9),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: AppButton(
                  text: 'Submit Offer',
                  variant: AppButtonVariant.primary,
                  onPressed: () async {
                    final price = double.tryParse(offerPriceController.text.replaceAll(',', '').trim());
                    if (price == null || price <= 0) {
                      AppUiOverlay().showErrorSnackbarMessage(context, message: "Please enter a valid offer price");
                      return;
                    }
                    Navigator.pop(ctx);
                    if (isLoggedIn) {
                      await homeViewModel.submitProductOffer(
                        context: context,
                        productId: product?.id ?? widget.productID,
                        offeredPrice: price,
                        message: offerMessageController.text.trim(),
                      );
                    } else {
                      AuthGate.show(context);
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openContactSellerModal(BuildContext context) {
    final phone = product?.sellerPhoneNumber ?? "";
    final email = product?.vendor?.email ?? "";
    final vendorName = "${product?.vendor?.firstName ?? ''} ${product?.vendor?.lastName ?? ''}".trim();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Contact Seller",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              if (vendorName.isNotEmpty) ...[
                Text(
                  "Vendor: $vendorName",
                  style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),
              ],
              if (phone.isNotEmpty) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppUiColor.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.phone_rounded, color: AppUiColor.primary, size: 22),
                  ),
                  title: const Text("Phone Call", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  subtitle: Text(phone, style: const TextStyle(color: Colors.black87, fontSize: 13)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  onTap: () {
                    Navigator.pop(ctx);
                    launchUrl(Uri.parse("tel:$phone"));
                  },
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF25D366), size: 22),
                  ),
                  title: const Text("WhatsApp", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  subtitle: Text("Chat on WhatsApp ($phone)", style: const TextStyle(color: Colors.black87, fontSize: 13)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  onTap: () {
                    Navigator.pop(ctx);
                    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
                    launchUrl(Uri.parse("https://wa.me/$cleanPhone"));
                  },
                ),
                const Divider(height: 12),
              ],
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.message_outlined, color: Colors.blue, size: 22),
                ),
                title: const Text("In-App Chat", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                subtitle: const Text("Send a direct message on Kudumart", style: TextStyle(color: Colors.black87, fontSize: 13)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                onTap: () {
                  Navigator.pop(ctx);
                  if (isLoggedIn) {
                    final chatViewModel = Provider.of<ChatViewModel>(context, listen: false);
                    if (chatViewModel.userDataService.userData?.id == product?.vendor?.id) {
                      AppUiOverlay().showErrorSnackbarMessage(context, message: "You can't message yourself");
                      return;
                    }
                    var conversationListData = ConversationListData(
                      receiverId: product?.vendor?.id,
                      productId: product?.id,
                      product: ChatProduct(
                        id: product?.id,
                        name: product?.name,
                      ),
                      receiverUser: ReceiverUser(
                        id: product?.vendor?.id,
                        firstName: product?.vendor?.firstName,
                        lastName: product?.vendor?.lastName,
                        email: product?.vendor?.email,
                        phoneNumber: product?.sellerPhoneNumber,
                        photo: product?.vendor?.photo,
                      ),
                    );
                    ChatScreenRoute(conversationListData).push(context);
                  } else {
                    AuthGate.show(context);
                  }
                },
              ),
              if (email.isNotEmpty) ...[
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.email_outlined, color: Colors.purple, size: 22),
                  ),
                  title: const Text("Email Seller", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  subtitle: Text(email, style: const TextStyle(color: Colors.black87, fontSize: 13)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  onTap: () {
                    Navigator.pop(ctx);
                    launchUrl(Uri.parse("mailto:$email"));
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> removeFromCart() async{}

  bool isInBookMarks = false;

  @override
  Widget _floatingCircleButton({
    required Widget child,
    required VoidCallback onTap,
  }) {
    return KuduPressable(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          border: Border.all(color: KuduColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _trustRow({
    required IconData icon,
    required Color tint,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          height: 36,
          width: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: KuduColors.ink,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: KuduColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSoldOut = product?.isSoldOut ?? false;
    final bool isDirectContactOnly = isVehicleOrProperty ||
        (product?.vendor?.isVerified != true && product?.admin != true);
    final bool hasReviews = (product?.reviews ?? []).isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        extendBody: true,
        body: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Immersive edge-to-edge hero gallery
                  _ImagesPreview(
                    productImages,
                    condition: product?.condition?.toProductCondition ??
                        ProductCondition.brandNew,
                    isVerified: product?.isVerified == true,
                  ),

                  // Architectural overlapping pure-white product sheet
                  Transform.translate(
                    offset: const Offset(0, -22),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: KuduColors.surface,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        UiConstant.horizontalPadding,
                        22,
                        UiConstant.horizontalPadding,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Eyebrow subcategory + location row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (product?.subCategory?.name != null &&
                                  product!.subCategory!.name!.isNotEmpty)
                                Text(
                                  product!.subCategory!.name!.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: KuduColors.muted,
                                    letterSpacing: 1.0,
                                  ),
                                )
                              else
                                const SizedBox.shrink(),
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: KuduColors.muted,
                                    ),
                                    const SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: KuduColors.muted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Editorial Product Title
                          Text(
                            product?.name ?? "",
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: KuduColors.ink,
                              height: 1.25,
                              letterSpacing: -0.45,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Price + Discount + Stock pills
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              Text(
                                formatCurrentPrice(),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: KuduColors.navy,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              if (hasDiscount()) ...[
                                Text(
                                  formatOriginalPrice(),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: KuduColors.muted,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: KuduColors.muted,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: KuduColors.primarySoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    "-${getDiscountPercentage()}%",
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: KuduColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: !isSoldOut
                                      ? KuduColors.surfaceMuted
                                      : KuduColors.dangerSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  !isSoldOut
                                      ? (product?.quantity != null
                                          ? "In Stock · ${product?.quantity}"
                                          : "In Stock")
                                      : "Sold Out",
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: !isSoldOut
                                        ? KuduColors.ink
                                        : KuduColors.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Rating bar
                          const SizedBox(height: 10),
                          _Rating(
                            product?.averageRating ?? 0,
                            totalReviews: product?.totalReviews ?? 0,
                          ),

                          // Flexible Payment Highlight Pill (Installments / Pay on Delivery)
                          if ((double.tryParse(product?.price ?? "0") ?? 0) >=
                              25000) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 11),
                              decoration: BoxDecoration(
                                color: KuduColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: KuduColors.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_month_rounded,
                                    size: 18,
                                    color: KuduColors.navy,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      homeViewModel.installmentBadgeText,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: KuduColors.navy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Variant Selector (Pill chips)
                          if (product?.variants != null &&
                              product!.variants!.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Text(
                              "Choose Option",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: KuduColors.ink,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(
                                  product!.variants!.length, (index) {
                                final variant = product!.variants![index];
                                final isSelected =
                                    selectedVariantIndex == index;
                                final isVariantSoldOut =
                                    variant.skuAvailableStock != null &&
                                        variant.skuAvailableStock! <= 0;
                                return KuduPressable(
                                  onTap: () => setState(
                                      () => selectedVariantIndex = index),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? KuduColors.navy
                                          : KuduColors.surface,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isSelected
                                            ? KuduColors.navy
                                            : KuduColors.border,
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          variant.label,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: isVariantSoldOut
                                                ? KuduColors.muted
                                                : (isSelected
                                                    ? Colors.white
                                                    : KuduColors.ink),
                                            decoration: isVariantSoldOut
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        if (variant.skuPrice != null) ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            NumberFormat.currency(
                                              locale: "en-US",
                                              symbol: product?.store?.currency
                                                      ?.symbol ??
                                                  homeViewModel.currencySymbol,
                                            ).format(
                                                num.tryParse(variant.skuPrice!) ??
                                                    0),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: isSelected
                                                  ? KuduColors.primaryLight
                                                  : KuduColors.muted,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                            if (selectedVariant != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                isCurrentVariantSoldOut
                                    ? "This option is sold out"
                                    : "${selectedVariant!.skuAvailableStock ?? product?.quantity ?? 1} available in stock",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isCurrentVariantSoldOut
                                      ? KuduColors.danger
                                      : KuduColors.success,
                                ),
                              ),
                            ],
                          ],

                          // Clean Secondary Action Pills (Make Offer + Contact Seller)
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: KuduPressable(
                                  onTap: () => _openMakeOfferModal(context),
                                  child: Container(
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: KuduColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                          color: KuduColors.borderSubtle),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.local_offer_outlined,
                                            size: 16, color: KuduColors.ink),
                                        SizedBox(width: 6),
                                        Text(
                                          "Make an Offer",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: KuduColors.ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: KuduPressable(
                                  onTap: () => _openContactSellerModal(context),
                                  child: Container(
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: KuduColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                          color: KuduColors.borderSubtle),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.chat_bubble_outline_rounded,
                                            size: 16, color: KuduColors.ink),
                                        SizedBox(width: 6),
                                        Text(
                                          "Contact Seller",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: KuduColors.ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Bento Trust Guarantee Card
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: KuduColors.cream,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: KuduColors.borderSubtle),
                            ),
                            child: Column(
                              children: [
                                _trustRow(
                                  icon: Icons.verified_user_outlined,
                                  tint: KuduColors.surface,
                                  iconColor: KuduColors.navy,
                                  title: "Kudu Purchase Protection",
                                  subtitle:
                                      "100% verified sellers & secure checkout",
                                ),
                                const SizedBox(height: 12),
                                _trustRow(
                                  icon: Icons.local_shipping_outlined,
                                  tint: KuduColors.surface,
                                  iconColor: KuduColors.navy,
                                  title: "Tracked Dispatch & Pickup",
                                  subtitle:
                                      "Pay online, on delivery, or in installments",
                                ),
                                const SizedBox(height: 12),
                                _trustRow(
                                  icon: Icons.replay_rounded,
                                  tint: KuduColors.surface,
                                  iconColor: KuduColors.navy,
                                  title: "Return Policy",
                                  subtitle: product?.returnPolicy != null &&
                                          product!.returnPolicy!.isNotEmpty
                                      ? product!.returnPolicy!
                                      : "7-day return eligibility on qualifying orders",
                                ),
                              ],
                            ),
                          ),

                          // Warranty Card (if present)
                          if (product?.warranty != null &&
                              (product?.warranty ?? "").isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: KuduColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border:
                                    Border.all(color: KuduColors.borderSubtle),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Warranty",
                                      style: KuduTypography.titleLarge),
                                  const SizedBox(height: 6),
                                  Text(
                                    product?.warranty ?? "",
                                    style: KuduTypography.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Description & Specs Card
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: KuduColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: KuduColors.borderSubtle),
                            ),
                            child: DescriptionWidget(
                              key: Key(product?.id ?? ""),
                              description: description,
                              specs: product?.specification,
                            ),
                          ),

                          // Reviews Card (only rendered when reviews exist)
                          if (hasReviews) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: KuduColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border:
                                    Border.all(color: KuduColors.borderSubtle),
                              ),
                              child: _ReviewsSection(
                                  reviews: product?.reviews ?? []),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Vendor & Similar Products on warm cream canvas
                  _VendorProductsSection(
                    productID: product?.id ?? widget.productID,
                    vendorProducts: vendorProducts,
                  ),
                  _SimilarProducts(
                    productID: product?.id ?? widget.productID,
                    similarProducts: product?.recommendedProducts ?? [],
                  ),
                  const SizedBox(height: 108),
                ],
              ),
            ),

            // Floating Frosted-White Top Action Header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: UiConstant.horizontalPadding,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _floatingCircleButton(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: KuduColors.ink,
                        ),
                      ),
                      Row(
                        children: [
                          _floatingCircleButton(
                            onTap: () async {
                              final link =
                                  "https://kudumart.com/product/${product?.id ?? widget.productID}";
                              final price = product?.price != null
                                  ? " (${formatCurrentPrice()})"
                                  : "";
                              final shareText =
                                  "Check out ${product?.name ?? 'this product'}$price on KuduMart: $link";
                              await Clipboard.setData(
                                  ClipboardData(text: shareText));
                              if (context.mounted) {
                                AppUiOverlay().showSuccessSnackbarMessage(
                                  context,
                                  message:
                                      "Product link & details copied to clipboard",
                                );
                              }
                            },
                            child: const Icon(
                              Icons.ios_share_rounded,
                              size: 18,
                              color: KuduColors.ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _floatingCircleButton(
                            onTap: () async {
                              if (_togglingSaved) return;
                              if (isLoggedIn) {
                                setState(() => _togglingSaved = true);
                                try {
                                if (isInBookMarks) {
                                  final ok = await homeViewModel
                                      .removeProductFromBookmarks(
                                    context: context,
                                    productId:
                                        product?.id ?? widget.productID,
                                  );
                                  if (ok && mounted) {
                                    setState(() => isInBookMarks = false);
                                  }
                                } else {
                                  final ok = await homeViewModel
                                      .addProductToBookmarks(
                                    context: context,
                                    productId:
                                        product?.id ?? widget.productID,
                                  );
                                  if (ok && mounted) {
                                    setState(() => isInBookMarks = true);
                                  }
                                }
                                } finally {
                                  if (mounted) {
                                    setState(() => _togglingSaved = false);
                                  }
                                }
                              } else {
                                AuthGate.show(context);
                              }
                            },
                            child: _togglingSaved
                                ? const KuduSpinner(size: 16, color: KuduColors.danger)
                                : Icon(
                              isInBookMarks
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 19,
                              color: isInBookMarks
                                  ? KuduColors.danger
                                  : KuduColors.ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Badge(
                            isLabelVisible: cartCount > 0,
                            backgroundColor: KuduColors.primary,
                            label: Text(
                              cartCount.toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            child: _floatingCircleButton(
                              onTap: () =>
                                  KuduNav.push(context, const CartMainScreen()),
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                size: 19,
                                color: KuduColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // Signature Floating Deep-Navy Bottom Purchase Dock
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: KuduColors.navy,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: KuduColors.navyDark.withValues(alpha: 0.24),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: isDirectContactOnly
                ? Row(
                    children: [
                      Expanded(
                        child: KuduPressable(
                          onTap: () => _openContactSellerModal(context),
                          child: Container(
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: KuduColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.phone_outlined,
                                    size: 17, color: Colors.white),
                                SizedBox(width: 7),
                                Text(
                                  "Contact Seller",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      // Pill Quantity Stepper
                      Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: KuduColors.navySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KuduPressable(
                              onTap: () {
                                if (quantityToAdd > 1) {
                                  setState(() => quantityToAdd--);
                                }
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 8),
                                child: Icon(Icons.remove_rounded,
                                    size: 17, color: Colors.white),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                "$quantityToAdd",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            KuduPressable(
                              onTap: () => setState(() => quantityToAdd++),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 8),
                                child: Icon(Icons.add_rounded,
                                    size: 17, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Add to Cart pill icon-button
                      KuduPressable(
                        onTap: (_addingToCart || _buyingNow)
                            ? null
                            : () async {
                                if (!isLoggedIn) {
                                  AuthGate.show(context);
                                  return;
                                }
                                setState(() => _addingToCart = true);
                                try {
                                  await addToCart();
                                  await loadCartCount();
                                } finally {
                                  if (mounted) {
                                    setState(() => _addingToCart = false);
                                  }
                                }
                              },
                        child: Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _addingToCart
                                  ? const KuduSpinner(size: 18, color: Colors.white)
                                  : const Icon(Icons.add_shopping_cart_rounded,
                                      size: 18, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                "Cart",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Primary Buy Now Pill CTA
                      Expanded(
                        child: KuduPressable(
                          onTap: handleBuyNow,
                          child: Container(
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: KuduColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: _buyingNow
                                ? const KuduSpinner(size: 20, color: Colors.white)
                                : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.bolt_rounded,
                                    size: 18, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  "Buy now",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class DescriptionWidget extends StatefulWidget {
  const DescriptionWidget({
    super.key,
    required this.description,
    this.specs,
  });
  final String description;
  final String? specs;

  @override
  State<DescriptionWidget> createState() => _DescriptionWidgetState();
}

class _DescriptionWidgetState extends State<DescriptionWidget> {
  String textToShow = "";
  String totalText = "";
  bool showMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      parseHtml();
    });
  }

  void parseHtml(){
    try{
      var document = parse(widget.description);
      var description = parse(document.body!.text).documentElement?.text ?? "";
      totalText = description;
      if(totalText.length > 200) {
        textToShow = totalText.substring(0, 200);
      }else{
        textToShow = totalText;
      }
    }catch(_){
      totalText = widget.description;
      if(totalText.length > 200) {
        textToShow = totalText.substring(0, 200);
      }else{
        textToShow = totalText;
      }
    }
    if(mounted){
      setState(() {

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Description",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppUiColor.iconBlack,
          ),
        ),
        RichText(
          text: TextSpan(
            text: showMore ? totalText : textToShow,
            style: const TextStyle(
              fontSize: 16,
              color: AppUiColor.iconBlack,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        if(widget.specs != null && widget.specs!.isNotEmpty && showMore)...[
          const Text(
            "Specifications",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppUiColor.iconBlack,
            ),
          ),
          const SizedBox(height: 5),
          HtmlWidget(
            widget.specs ?? "",
            textStyle: const TextStyle(
              fontSize: 14,
              color: AppUiColor.iconBlack,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
        if(totalText.length > 200 || (widget.specs ?? "").isNotEmpty)...[
          const SizedBox(height: 10),
          InkWell(
            onTap: () {
              setState(() {
                showMore = !showMore;
              });
            },
            child: Text(
              showMore ? "Show Less" : "Show More",
              style: const TextStyle(
                fontSize: 14,
                color: AppUiColor.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    this.onPressed,
    this.icon,
    this.label,
    this.bgColor,
    this.borderColor,
    this.enabled = true,
  });
  final Function()? onPressed;
  final Widget? icon;
  final Widget? label;
  final Color? bgColor;
  final Color? borderColor;
  final bool enabled;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: !widget.enabled ? null : () async {
        if(mounted){
          setState(() {
            isLoading = true;
          });
        }
        await widget.onPressed?.call();
        if(mounted){
          setState(() {
            isLoading = false;
          });
        }
      },
      icon: isLoading ? const SizedBox() : widget.icon ?? const SizedBox(),
      label: isLoading ? const SizedBox(height:25,width: 25,child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      )) : (widget.label ?? const SizedBox()),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: widget.enabled ? (widget.borderColor ?? AppUiColor.primary) : Colors.grey),
        backgroundColor: widget.enabled ? (widget.bgColor ?? AppUiColor.primary) : Colors.grey,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
      ),
    );
  }
}
