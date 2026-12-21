import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/images.dart';
import 'package:intl/intl.dart';
import 'package:kudu/models/home/cart_list_model.dart';
import 'package:provider/provider.dart';

import '../../models/search_filter.dart';
import '../../core/constants.dart';
import '../../core/design_system/design_system.dart';
import '../../core/shared_widgets/app_image.dart';
import '../../app/routes/routes.dart';
import '../../providers/home_provider.dart';
import 'create_shipping_address.dart';
import '../checkout/order_placed_screen.dart';
import '../../core/shared_widgets/overlay/overlay.dart';

class CartScreen extends StatefulWidget {
  final SearchFilter? searchFilter;
  final bool isInShell;
  const CartScreen({this.searchFilter, this.isInShell = false, super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  CartListModel? products;
  bool loading = false;
  bool checkingOut = false;
  late HomeViewModel provider;

  // Checkout Options
  String deliveryMethod = 'delivery'; // 'delivery' or 'pickup'
  bool useWallet = false;
  bool isLayaway = false;
  int depositPercentage = 25; // 20, 25, 30, 50
  String tenureId = '1_month'; // '1_month', '2_months', '3_months'
  Map<String, dynamic>? installmentConfig;
  double deliveryFee = 0.0;
  bool loadingDeliveryFee = false;

  // Pay on Delivery
  Map<String, dynamic>? podConfig;
  List<Map<String, dynamic>> cartCharges = [];
  bool isPod = false;

  // CRM Coupon
  final TextEditingController _couponController = TextEditingController();
  String? appliedCouponCode;
  double couponDiscount = 0.0;
  bool validatingCoupon = false;
  String? couponError;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => couponError = "Please enter a coupon code.");
      return;
    }
    setState(() {
      validatingCoupon = true;
      couponError = null;
    });
    final res = await provider.validateCoupon(context: context, code: code);
    if (!mounted) return;
    if (res == null || res['_error'] != null) {
      setState(() {
        validatingCoupon = false;
        appliedCouponCode = null;
        couponDiscount = 0.0;
        couponError = res?['_error']?.toString() ?? "Invalid coupon code.";
      });
      return;
    }
    final discount = (num.tryParse('${res['discountAmount'] ?? 0}') ?? 0).toDouble();
    setState(() {
      validatingCoupon = false;
      appliedCouponCode = res['code']?.toString() ?? code;
      couponDiscount = discount;
      couponError = null;
    });
    AppUiOverlay().showSuccessSnackbarMessage(
      context,
      message: "Coupon $appliedCouponCode applied! Saved ${_formatMoney(discount)}",
    );
  }

  void _removeCoupon() {
    _couponController.clear();
    setState(() {
      appliedCouponCode = null;
      couponDiscount = 0.0;
      couponError = null;
    });
  }

  bool get isNairaCart => currency == '₦' || currency == '#';
  bool get podEnabled => podConfig?['enabled'] == true && isNairaCart;
  double get podFee =>
      (num.tryParse('${podConfig?['podFee'] ?? 0}') ?? 0).toDouble();

  /// Port of the web's calculateNairaQuote charge bands.
  double get productCharges {
    double total = 0;
    for (final item in products?.data ?? <CartData>[]) {
      final unit = item.itemPrice.toDouble();
      final qty = item.quantity?.toInt() ?? 0;
      for (final c in cartCharges) {
        final min = (num.tryParse('${c['minimum_product_amount'] ?? 0}') ?? 0)
            .toDouble();
        final maxRaw = c['maximum_product_amount'];
        final max = maxRaw == null
            ? double.infinity
            : (num.tryParse('$maxRaw') ?? double.infinity).toDouble();
        if (unit >= min && unit <= max) {
          final type = c['calculation_type']?.toString();
          final perUnit = type == 'fixed'
              ? (num.tryParse('${c['charge_amount'] ?? 0}') ?? 0).toDouble()
              : type == 'percentage'
                  ? unit *
                      (num.tryParse('${c['charge_percentage'] ?? 0}') ?? 0) /
                      100
                  : 0.0;
          total += perUnit * qty;
          break;
        }
      }
    }
    return total;
  }

  double get effectiveCouponDiscount {
    if (isLayaway || appliedCouponCode == null || couponDiscount <= 0) return 0.0;
    final gross = itemsSubtotal + effectiveDeliveryFee;
    return couponDiscount > gross ? gross : couponDiscount;
  }

  double get podTotal {
    final raw = itemsSubtotal + productCharges + effectiveDeliveryFee + podFee - effectiveCouponDiscount;
    return raw > 0 ? raw : 0.0;
  }

  /// Why POD can't be used for this cart (null when it can).
  String? get podBlockReason {
    if (!podEnabled) return "Currently unavailable";
    final hasDropship = (products?.data ?? [])
        .any((e) => (e.dropshipProductSkuId ?? '').isNotEmpty);
    if (podConfig?['excludeDropship'] != false && hasDropship) {
      return "Not available for international items";
    }
    final cap = (num.tryParse('${podConfig?['maxOrderAmount'] ?? 0}') ?? 0)
        .toDouble();
    if (cap > 0 && podTotal > cap) return "Orders up to ${_formatMoney(cap)} only";
    final states = (podConfig?['allowedStates'] as List? ?? [])
        .map((e) => e.toString().trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
    if (deliveryMethod == 'delivery' && states.isNotEmpty) {
      final mine =
          (provider.userData?.location?.state ?? '').trim().toLowerCase();
      final ok = mine.isNotEmpty &&
          states.any((t) => mine == t || mine.contains(t) || t.contains(mine));
      if (!ok) return "Available in ${(podConfig?['allowedStates'] as List).join(', ')}";
    }
    return null;
  }

  bool get payOnDelivery => isPod && podBlockReason == null;

  double get minInstallmentAmount {
    return (num.tryParse(installmentConfig?['min_order_amount']?.toString() ?? "25000") ?? 25000).toDouble();
  }

  double get maxInstallmentAmount {
    return (num.tryParse(installmentConfig?['max_order_amount']?.toString() ?? "2000000") ?? 2000000).toDouble();
  }

  bool get isInstallmentEligible {
    final mode = installmentConfig?['system_mode']?.toString();
    if (mode == 'disabled') return false;
    final itemsCount = products?.data?.length ?? 0;
    // Layaway installment plans lock and reserve a single product line
    if (itemsCount != 1) return false;
    return itemsSubtotal >= minInstallmentAmount && itemsSubtotal <= maxInstallmentAmount;
  }

  @override
  void initState() {
    super.initState();
    provider = Provider.of<HomeViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProducts();
      _loadInstallmentConfig();
      _loadPodConfig();
    });
  }

  Future<void> _loadInstallmentConfig() async {
    final cfg = await provider.fetchInstallmentConfig();
    if (mounted && cfg != null) {
      setState(() {
        installmentConfig = cfg;
        if (!isInstallmentEligible && isLayaway) {
          isLayaway = false;
        }
      });
    }
  }

  Future<void> _loadPodConfig() async {
    final results = await Future.wait([
      provider.fetchPodSettings(),
      provider.fetchCartCharges(),
    ]);
    if (!mounted) return;
    setState(() {
      podConfig = results[0] as Map<String, dynamic>?;
      cartCharges = results[1] as List<Map<String, dynamic>>;
    });
  }

  Future<void> _updateDeliveryFee() async {
    if (products == null || (products?.data ?? []).isEmpty) {
      if (mounted) setState(() => deliveryFee = 0.0);
      return;
    }
    setState(() => loadingDeliveryFee = true);
    final fee = await provider.fetchDeliveryFee(countryCode: 'NG');
    if (mounted) {
      setState(() {
        deliveryFee = fee;
        loadingDeliveryFee = false;
      });
    }
  }

  Future<void> getProducts({String? searchTerm}) async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }
    var provider = Provider.of<HomeViewModel>(context, listen: false);
    products = await provider.fetchCart(context: context);
    if (mounted) {
      setState(() {
        loading = false;
        if (!isInstallmentEligible && isLayaway) {
          isLayaway = false;
        }
      });
      _updateDeliveryFee();
    }
  }

  double get itemsSubtotal {
    return (products?.data ?? []).fold(
      0.0,
      (previousValue, element) =>
          previousValue +
          (element.itemPrice.toDouble() * (element.quantity?.toInt() ?? 0)),
    );
  }

  double get effectiveDeliveryFee {
    return deliveryMethod == 'delivery' ? deliveryFee : 0.0;
  }

  double get orderTotal {
    final raw = itemsSubtotal + effectiveDeliveryFee - effectiveCouponDiscount;
    return raw > 0 ? raw : 0.0;
  }

  double get totalPrice => itemsSubtotal;

  String get currency {
    return (products?.data ?? []).isNotEmpty
        ? products?.data?.first.product?.store?.currency?.symbol ?? "₦"
        : "₦";
  }

  double get walletBalance {
    return num.tryParse(provider.userData?.wallet?.toString() ?? "0")
            ?.toDouble() ??
        0.0;
  }

  double get layawayDepositAmount {
    return (orderTotal * depositPercentage) / 100;
  }

  double get layawayRemainingBalance {
    return orderTotal - layawayDepositAmount;
  }

  double get walletDeduction {
    if (!useWallet || walletBalance <= 0) return 0.0;
    final base = isLayaway ? layawayDepositAmount : orderTotal;
    return walletBalance > base ? base : walletBalance;
  }

  double get amountPayableToday {
    final base = isLayaway ? layawayDepositAmount : orderTotal;
    final net = base - walletDeduction;
    return net > 0 ? net : 0.0;
  }

  String get shippingAddress {
    var location = provider.userData?.location;
    var address = (location?.address ?? "").trim();
    var city = (location?.city ?? "").trim();
    var state = (location?.state ?? "").trim();
    var country = (location?.country ?? "").trim();
    var parts = <String>[];
    if (address.isNotEmpty) parts.add(address);
    if (city.isNotEmpty) parts.add(city);
    if (state.isNotEmpty) parts.add(state);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(", ");
  }

  bool get hasStreetAddress {
    var location = provider.userData?.location;
    return (location?.address ?? "").trim().isNotEmpty;
  }

  String _formatMoney(double amount) {
    return NumberFormat.currency(locale: "en-US", symbol: currency).format(amount);
  }

  Future<void> _showOrderPlaced({required bool installment}) async {
    if (!mounted) return;
    KuduNav.push(
      context,
      OrderPlacedScreen(
        amountPaid: _paidLabel,
        itemCount: _paidItems,
        isInstallment: installment,
        isPayOnDelivery: _paidPod && !installment,
        podNote: podConfig?['note']?.toString(),
        isPickup: deliveryMethod == 'pickup',
      ),
    );
  }

  String _paidLabel = "";
  bool _paidPod = false;
  int _paidItems = 0;

  Future<void> _handleCheckout() async {
    // Snapshot before the cart is refreshed (and emptied) after payment.
    _paidLabel = _formatMoney(payOnDelivery ? podTotal : amountPayableToday);
    _paidPod = payOnDelivery;
    _paidItems = (products?.data ?? []).fold<int>(
        0, (sum, e) => sum + (e.quantity?.toInt() ?? 1));
    if (deliveryMethod == 'delivery' &&
        (shippingAddress.trim().isEmpty || !hasStreetAddress)) {
      AppUiOverlay().showErrorSnackbarMessage(context,
          message:
              "Please provide your full delivery address (including street address) before checking out");
      await KuduNav.push(context, const CreateShippingAddress());
      if (mounted) setState(() {});
      return;
    }

    if (totalPrice <= 0) {
      AppUiOverlay().showErrorSnackbarMessage(context,
          message: "Your cart has no payable items");
      return;
    }

    if (payOnDelivery) {
      setState(() => checkingOut = true);
      AppUiOverlay.showLoadingIndicator(context);
      try {
        final ok = await provider.placePayOnDeliveryOrder(
          context: context,
          shippingAddress:
              deliveryMethod == 'pickup' ? "Store Pickup" : shippingAddress,
          isPickup: deliveryMethod == 'pickup',
          deliveryFee: effectiveDeliveryFee,
          productCharges: productCharges,
          couponCode: appliedCouponCode,
        );
        AppUiOverlay.dismissLoadingIndicator();
        if (ok && mounted) {
          await getProducts();
          _showOrderPlaced(installment: false);
        }
      } finally {
        AppUiOverlay.dismissLoadingIndicator();
        if (mounted) setState(() => checkingOut = false);
      }
      return;
    }

    setState(() => checkingOut = true);
    AppUiOverlay.showLoadingIndicator(context);

    try {
      if (isLayaway) {
        final firstItem = (products?.data ?? []).first;
        final productId = firstItem.productId ?? firstItem.product?.id ?? "";
        final qty = firstItem.quantity?.toInt() ?? 1;

        final prepared = await provider.prepareInstallmentCheckout(
          context: context,
          productId: productId,
          quantity: qty,
          tenureId: tenureId,
          depositPercentage: depositPercentage,
          shippingAddress:
              deliveryMethod == 'pickup' ? "Store Pickup" : shippingAddress,
          deliveryMethod: deliveryMethod,
          deliveryFee: effectiveDeliveryFee,
          useWallet: useWallet,
        );

        AppUiOverlay.dismissLoadingIndicator();

        if (prepared == null) {
          setState(() => checkingOut = false);
          return;
        }

        final isPureWallet = prepared['paidWithWallet'] == true;
        final refId = prepared['refId']?.toString() ?? "";
        final payAmount =
            (num.tryParse(prepared['amountToPay']?.toString() ?? "0") ?? 0)
                .toDouble();

        final payload = {
          "refId": refId,
          "productId": productId,
          "quantity": qty,
          "tenureId": tenureId,
          "depositPercentage": depositPercentage,
          "shippingAddress":
              deliveryMethod == 'pickup' ? "Store Pickup" : shippingAddress,
          "deliveryMethod": deliveryMethod,
          "deliveryFee": effectiveDeliveryFee,
          "useWallet": useWallet,
        };

        if (isPureWallet && refId.isNotEmpty) {
          AppUiOverlay.showLoadingIndicator(context);
          final confirmed = await provider.confirmInstallmentCheckout(
              context: context, payload: payload);
          AppUiOverlay.dismissLoadingIndicator();
          if (confirmed && mounted) {
            await getProducts();
            _showOrderPlaced(installment: true);
          }
        } else {
          final payResult = await provider.initiatePayment(
            context: context,
            amount: payAmount > 0 ? payAmount : layawayDepositAmount,
            reference: refId,
          );

          if (payResult != null &&
              payResult.reference != null &&
              payResult.reference!.isNotEmpty) {
            payload["refId"] = payResult.reference!;
            AppUiOverlay.showLoadingIndicator(context);
            final confirmed = await provider.confirmInstallmentCheckout(
                context: context, payload: payload);
            AppUiOverlay.dismissLoadingIndicator();
            if (confirmed && mounted) {
              await getProducts();
              _showOrderPlaced(installment: true);
            }
          }
        }
      } else {
        final prepared = await provider.prepareCheckoutNaira(
          context: context,
          deliveryMethod: deliveryMethod,
          useWallet: useWallet,
          couponCode: appliedCouponCode,
        );

        AppUiOverlay.dismissLoadingIndicator();

        if (prepared == null) {
          setState(() => checkingOut = false);
          return;
        }

        final isPureWallet = prepared['paidWithWallet'] == true;
        final refId = prepared['refId']?.toString() ?? "";
        final payAmount =
            (num.tryParse(prepared['amountToPay']?.toString() ?? "0") ?? 0)
                .toDouble();

        if (isPureWallet && refId.isNotEmpty) {
          AppUiOverlay.showLoadingIndicator(context);
          final res = await provider.confirmProductCheckout(
            context: context,
            address:
                deliveryMethod == 'pickup' ? "Store Pickup" : shippingAddress,
            reference: refId,
            deliveryMethod: deliveryMethod,
            useWallet: useWallet,
            couponCode: appliedCouponCode,
          );
          AppUiOverlay.dismissLoadingIndicator();
          if (res && mounted) {
            await getProducts();
            _showOrderPlaced(installment: false);
          }
        } else {
          final payResult = await provider.initiatePayment(
            context: context,
            amount: payAmount > 0 ? payAmount : amountPayableToday,
            reference: refId,
          );

          if (payResult != null &&
              payResult.reference != null &&
              payResult.reference!.isNotEmpty) {
            AppUiOverlay.showLoadingIndicator(context);
            final res = await provider.confirmProductCheckout(
              context: context,
              address:
                  deliveryMethod == 'pickup' ? "Store Pickup" : shippingAddress,
              reference: payResult.reference!,
              deliveryMethod: deliveryMethod,
              useWallet: useWallet,
              couponCode: appliedCouponCode,
            );
            AppUiOverlay.dismissLoadingIndicator();
            if (res && mounted) {
              await getProducts();
              _showOrderPlaced(installment: false);
            }
          }
        }
      }
    } catch (e) {
      AppUiOverlay.dismissLoadingIndicator();
      if (mounted) {
        AppUiOverlay()
            .showErrorSnackbarMessage(context, message: "Checkout error: $e");
      }
    } finally {
      if (mounted) setState(() => checkingOut = false);
    }
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = products?.data ?? [];
    final hasItems = items.isNotEmpty;

    return Scaffold(
      backgroundColor: KuduColors.cream,
      extendBody: !widget.isInShell,
      body: loading && !hasItems
          ? const KuduLoader(message: "Loading your cart…")
          : !hasItems
              ? Center(
                  child: SingleChildScrollView(
                    child: KuduIllustratedState(
                      illustration: AppUiImage.illoBag,
                      illustrationHeight: 180,
                      title: "Your cart is empty",
                      message:
                          "Discover verified products, live auctions and flexible installment deals across KuduMart.",
                      actionLabel: "Start shopping",
                      onAction: () => KuduNav.goHome(context),
                      secondaryLabel: "View saved items",
                      onSecondary: () =>
                          const BookmarkedProductsScreenRoute().push(context),
                    ),
                  ),
                )
              : RefreshIndicator(
                  color: KuduColors.primary,
                  onRefresh: getProducts,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      UiConstant.horizontalPadding,
                      16,
                      UiConstant.horizontalPadding,
                      widget.isInShell ? 24 : 112,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Item count header
                        Row(
                          children: [
                            Text(
                              "${items.length} ${items.length == 1 ? 'item' : 'items'}",
                              style: KuduTypography.headlineMedium,
                            ),
                            const Spacer(),
                            Text(
                              _formatMoney(itemsSubtotal),
                              style: KuduTypography.titleLarge
                                  .copyWith(color: KuduColors.navy),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        ...items.map(
                          (product) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CartItem(
                              key: ValueKey(product.id),
                              cartData: product,
                              onOneAdded: () async {
                                final p = Provider.of<HomeViewModel>(context,
                                    listen: false);
                                await p.updateProductInCart(
                                  context: context,
                                  cartId: product.id ?? "",
                                  quantity: (product.quantity?.toInt() ?? 0) + 1,
                                );
                                await getProducts();
                              },
                              onOneRemoved: () async {
                                final p = Provider.of<HomeViewModel>(context,
                                    listen: false);
                                await p.updateProductInCart(
                                  context: context,
                                  cartId: product.id ?? "",
                                  quantity: (product.quantity?.toInt() ?? 0) - 1,
                                );
                                await getProducts();
                              },
                              onRemoved: () async {
                                final ok = await KuduModal.showConfirm(
                                  context: context,
                                  title: "Remove from cart?",
                                  description:
                                      "“${product.product?.name ?? 'This item'}” will be removed from your cart.",
                                  confirmLabel: "Remove",
                                  isDanger: true,
                                );
                                if (!ok || !context.mounted) return false;
                                final p = Provider.of<HomeViewModel>(context,
                                    listen: false);
                                await p.removeProductFromCart(
                                  context: context,
                                  cartId: product.id ?? "",
                                );
                                await getProducts();
                                return true;
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),
                        _stepTitle(1, "How do you want it?"),
                        const SizedBox(height: 10),
                        _sectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _optionCard(
                                      selected: deliveryMethod == 'delivery',
                                      icon: Icons.local_shipping_outlined,
                                      title: "Door delivery",
                                      caption: loadingDeliveryFee
                                          ? "Calculating…"
                                          : deliveryFee > 0
                                              ? _formatMoney(deliveryFee)
                                              : "To your address",
                                      onTap: () => setState(
                                          () => deliveryMethod = 'delivery'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _optionCard(
                                      selected: deliveryMethod == 'pickup',
                                      icon: Icons.storefront_outlined,
                                      title: "Store pickup",
                                      caption: "Free",
                                      onTap: () => setState(
                                          () => deliveryMethod = 'pickup'),
                                    ),
                                  ),
                                ],
                              ),
                              if (deliveryMethod == 'delivery') ...[
                                const SizedBox(height: 12),
                                _addressRow(),
                              ],
                            ],
                          ),
                        ),

                        if (isInstallmentEligible || podEnabled) ...[
                          const SizedBox(height: 22),
                          _stepTitle(2, "How do you want to pay?"),
                          const SizedBox(height: 10),
                          _sectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _payRow(
                                  selected: !isLayaway && !payOnDelivery,
                                  icon: Icons.credit_card_rounded,
                                  title: "Pay now",
                                  caption: "Card, transfer or wallet · secured by escrow",
                                  onTap: () => setState(() {
                                    isLayaway = false;
                                    isPod = false;
                                  }),
                                ),
                                if (podEnabled) ...[
                                  const SizedBox(height: 8),
                                  _payRow(
                                    selected: payOnDelivery,
                                    icon: Icons.payments_outlined,
                                    title: deliveryMethod == 'pickup'
                                        ? "Pay on pickup"
                                        : "Pay on delivery",
                                    caption: podBlockReason ??
                                        (podFee > 0
                                            ? "Cash or POS on arrival · ${_formatMoney(podFee)} fee"
                                            : "Cash or POS transfer on arrival"),
                                    enabled: podBlockReason == null,
                                    onTap: () => setState(() {
                                      isPod = true;
                                      isLayaway = false;
                                      useWallet = false;
                                    }),
                                  ),
                                ],
                                if (isInstallmentEligible) ...[
                                  const SizedBox(height: 8),
                                  _payRow(
                                    selected: isLayaway,
                                    icon: Icons.calendar_month_outlined,
                                    title: provider.installmentOptionLabel,
                                    caption: "Deposit today, pay the rest monthly",
                                    onTap: () => setState(() {
                                      isLayaway = true;
                                      isPod = false;
                                    }),
                                  ),
                                ],
                                if (payOnDelivery) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: KuduColors.infoSoft,
                                      borderRadius:
                                          KuduRadii.circular(KuduRadii.md),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.info_outline_rounded,
                                            size: 18, color: KuduColors.info),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            podConfig?['note']?.toString() ??
                                                "Pay in cash or via POS transfer when your order arrives.",
                                            style: KuduTypography.bodySmall
                                                .copyWith(
                                                    color: KuduColors
                                                        .textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (isLayaway) ...[
                                  const SizedBox(height: 16),
                                  Text("Deposit today",
                                      style: KuduTypography.labelMedium
                                          .copyWith(color: KuduColors.muted)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [20, 25, 30, 50]
                                        .map((pct) => KuduChip(
                                              label: "$pct%",
                                              selected: depositPercentage == pct,
                                              onTap: () => setState(
                                                  () => depositPercentage = pct),
                                            ))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 14),
                                  Text("Pay the rest over",
                                      style: KuduTypography.labelMedium
                                          .copyWith(color: KuduColors.muted)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      {"id": "1_month", "label": "1 month · 2x"},
                                      {"id": "2_months", "label": "2 months · 3x"},
                                      {"id": "3_months", "label": "3 months · 4x"},
                                    ]
                                        .map((t) => KuduChip(
                                              label: t['label']!,
                                              selected: tenureId == t['id'],
                                              onTap: () => setState(
                                                  () => tenureId = t['id']!),
                                            ))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: KuduColors.primarySoft,
                                      borderRadius:
                                          KuduRadii.circular(KuduRadii.md),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Today",
                                                  style: KuduTypography.bodySmall),
                                              Text(
                                                  _formatMoney(
                                                      layawayDepositAmount),
                                                  style: KuduTypography.titleLarge),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.arrow_forward_rounded,
                                            size: 18,
                                            color: KuduColors.primaryDark),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text("Later",
                                                  style: KuduTypography.bodySmall),
                                              Text(
                                                  _formatMoney(
                                                      layawayRemainingBalance),
                                                  style: KuduTypography.titleLarge),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if (walletBalance > 0 && !payOnDelivery) ...[
                          const SizedBox(height: 12),
                          _sectionCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: KuduColors.successSoft,
                                    borderRadius: KuduRadii.circular(12),
                                  ),
                                  child: const Icon(
                                      Icons.account_balance_wallet_outlined,
                                      size: 20,
                                      color: KuduColors.success),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Use wallet balance",
                                          style: KuduTypography.titleMedium),
                                      Text(
                                          "${_formatMoney(walletBalance)} available",
                                          style: KuduTypography.bodySmall),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: useWallet,
                                  activeTrackColor: KuduColors.primary,
                                  onChanged: (val) =>
                                      setState(() => useWallet = val),
                                ),
                              ],
                            ),
                          ),
                        ],

                        if (isNairaCart && !isLayaway) ...[
                          const SizedBox(height: 14),
                          _sectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.local_offer_outlined,
                                        size: 16, color: KuduColors.primary),
                                    const SizedBox(width: 6),
                                    Text("Have a coupon code?",
                                        style: KuduTypography.titleMedium),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (appliedCouponCode != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: KuduColors.success.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "$appliedCouponCode (−${_formatMoney(effectiveCouponDiscount)})",
                                            style: KuduTypography.titleMedium
                                                .copyWith(color: KuduColors.success),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: _removeCoupon,
                                          child: const Icon(Icons.close,
                                              size: 18, color: KuduColors.success),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _couponController,
                                          textCapitalization:
                                              TextCapitalization.characters,
                                          onChanged: (_) {
                                            if (couponError != null) {
                                              setState(() => couponError = null);
                                            }
                                          },
                                          decoration: InputDecoration(
                                            hintText: "Enter coupon code",
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 11),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              borderSide: const BorderSide(
                                                  color: KuduColors.border),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: validatingCoupon
                                            ? null
                                            : _applyCoupon,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: KuduColors.navy,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                        ),
                                        child: validatingCoupon
                                            ? const SizedBox(
                                                width: 14,
                                                height: 14,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white),
                                              )
                                            : const Text("Apply"),
                                      ),
                                    ],
                                  ),
                                if (couponError != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    couponError!,
                                    style: KuduTypography.bodySmall
                                        .copyWith(color: Colors.red.shade700),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        _stepTitle(isInstallmentEligible || podEnabled ? 3 : 2, "Order summary"),
                        const SizedBox(height: 10),
                        _sectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              KuduInfoRow(
                                  label: "Items (${items.length})",
                                  value: _formatMoney(itemsSubtotal)),
                              KuduInfoRow(
                                label: "Delivery",
                                value: deliveryMethod == 'pickup'
                                    ? "Free · pickup"
                                    : (loadingDeliveryFee
                                        ? "Calculating…"
                                        : _formatMoney(effectiveDeliveryFee)),
                              ),
                              if (payOnDelivery && productCharges > 0)
                                KuduInfoRow(
                                  label: "Product charges",
                                  value: _formatMoney(productCharges),
                                ),
                              if (payOnDelivery && podFee > 0)
                                KuduInfoRow(
                                  label: "Pay on delivery fee",
                                  value: _formatMoney(podFee),
                                ),
                              if (effectiveCouponDiscount > 0)
                                KuduInfoRow(
                                  label: "Coupon ($appliedCouponCode)",
                                  value: "− ${_formatMoney(effectiveCouponDiscount)}",
                                  valueColor: KuduColors.success,
                                ),
                              if (useWallet && walletDeduction > 0)
                                KuduInfoRow(
                                  label: "Wallet",
                                  value: "− ${_formatMoney(walletDeduction)}",
                                  valueColor: KuduColors.success,
                                ),
                              if (isLayaway)
                                KuduInfoRow(
                                  label: "Paid later",
                                  value: _formatMoney(layawayRemainingBalance),
                                ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Divider(
                                    height: 1, color: KuduColors.borderSubtle),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      payOnDelivery
                                          ? "Pay on arrival"
                                          : isLayaway
                                              ? "Due today ($depositPercentage%)"
                                              : "Total",
                                      style: KuduTypography.titleLarge,
                                    ),
                                  ),
                                  Text(
                                    _formatMoney(payOnDelivery
                                        ? podTotal
                                        : amountPayableToday),
                                    style: KuduTypography.headlineLarge
                                        .copyWith(color: KuduColors.navy),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.shield_outlined,
                                size: 16, color: KuduColors.success),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Your payment is held in escrow and only released to the seller after you confirm delivery.",
                                style: KuduTypography.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: !hasItems
          ? null
          : Padding(
              // In the Cart tab the shell already reports the dock's height
              // as bottom padding, so SafeArea lifts the bar above it; we
              // only add a small gap.
              padding: EdgeInsets.only(bottom: widget.isInShell ? 10 : 0),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: KuduColors.navy,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: KuduColors.navyDark.withValues(alpha: 0.22),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Amount shrinks to fit instead of overflowing on
                      // very large totals; the button keeps a sane minimum.
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6, right: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payOnDelivery
                                    ? "Pay on arrival"
                                    : isLayaway
                                        ? "Due today"
                                        : "Total",
                                style: KuduTypography.bodySmall.copyWith(
                                    fontSize: 11,
                                    color: KuduColors.textOnDarkMuted),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _formatMoney(payOnDelivery
                                      ? podTotal
                                      : amountPayableToday),
                                  maxLines: 1,
                                  style: KuduTypography.titleLarge
                                      .copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: KuduButton(
                          label: payOnDelivery
                              ? "Place order"
                              : isLayaway
                                  ? provider.installmentActionLabel
                                  : "Checkout",
                          size: KuduButtonSize.md,
                          isLoading: checkingOut,
                          trailingIcon: Icons.lock_outline_rounded,
                          onPressed: checkingOut ? null : _handleCheckout,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _stepTitle(int n, String title) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: KuduColors.navy,
            shape: BoxShape.circle,
          ),
          child: Text("$n",
              style: KuduTypography.labelMedium.copyWith(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 10),
        Text(title, style: KuduTypography.titleLarge),
      ],
    );
  }

  Widget _optionCard({
    required bool selected,
    required IconData icon,
    required String title,
    required String caption,
    required VoidCallback onTap,
  }) {
    return KuduPressable(
      onTap: onTap,
      pressedScale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? KuduColors.primarySoft : KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.md),
          border: Border.all(
            color: selected ? KuduColors.primary : KuduColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    size: 20,
                    color: selected ? KuduColors.primary : KuduColors.navy),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 18,
                  color: selected ? KuduColors.primary : KuduColors.textLight,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KuduTypography.titleMedium),
            Text(caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KuduTypography.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _payRow({
    required bool selected,
    required IconData icon,
    required String title,
    required String caption,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: KuduPressable(
        onTap: enabled ? onTap : null,
        pressedScale: 0.98,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? KuduColors.primarySoft : KuduColors.surface,
            borderRadius: KuduRadii.circular(KuduRadii.md),
            border: Border.all(
              color: selected ? KuduColors.primary : KuduColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? KuduColors.surface : KuduColors.surfaceMuted,
                  borderRadius: KuduRadii.circular(12),
                ),
                child: Icon(icon,
                    size: 20,
                    color: selected ? KuduColors.primary : KuduColors.navy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: KuduTypography.titleMedium),
                    Text(
                      caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: KuduTypography.bodySmall.copyWith(
                        color: enabled ? KuduColors.muted : KuduColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? KuduColors.primary : KuduColors.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addressRow() {
    final missing = shippingAddress.isEmpty || !hasStreetAddress;
    return KuduPressable(
      onTap: () async {
        await KuduNav.push(context, const CreateShippingAddress());
        if (mounted) {
          setState(() {});
          _updateDeliveryFee();
        }
      },
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: missing ? KuduColors.warningSoft : KuduColors.cream,
          borderRadius: KuduRadii.circular(KuduRadii.md),
          border: Border.all(
            color: missing
                ? KuduColors.warning.withValues(alpha: 0.5)
                : KuduColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: missing ? Colors.white : KuduColors.surface,
                borderRadius: KuduRadii.circular(12),
              ),
              child: Icon(
                missing ? Icons.add_location_alt_outlined : Icons.location_on_outlined,
                size: 20,
                color: missing ? const Color(0xFF9A6700) : KuduColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    missing ? "Add delivery address" : "Deliver to",
                    style: KuduTypography.labelMedium.copyWith(
                      color: missing ? const Color(0xFF9A6700) : KuduColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shippingAddress.isEmpty
                        ? "Needed to calculate delivery"
                        : (hasStreetAddress
                            ? shippingAddress
                            : "Add your street address · $shippingAddress"),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KuduTypography.titleMedium.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              missing ? "Add" : "Change",
              style: KuduTypography.labelMedium.copyWith(
                color: KuduColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartItem extends StatefulWidget {
  const CartItem({
    super.key,
    required this.cartData,
    this.onRemoved,
    this.onOneAdded,
    this.onOneRemoved,
  });
  final CartData cartData;
  final Future<bool> Function()? onRemoved;
  final Future<void> Function()? onOneAdded;
  final Future<void> Function()? onOneRemoved;

  @override
  State<CartItem> createState() => _CartItemState();
}

class _CartItemState extends State<CartItem> {
  int quantity = 1;
  /// Which control is waiting on the server: 'add', 'minus', 'remove'.
  String? _busy;

  Future<void> _run(String what, Future<void> Function()? action) async {
    if (_busy != null || action == null) return;
    setState(() => _busy = what);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  void initState() {
    super.initState();
    quantity = widget.cartData.quantity?.toInt() ?? 1;
  }

  @override
  void didUpdateWidget(covariant CartItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final updatedQty = widget.cartData.quantity?.toInt() ?? 1;
    if (updatedQty != quantity) {
      quantity = updatedQty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.cartData.product;
    final symbol = product?.store?.currency?.symbol ?? "₦";
    final lineTotal = widget.cartData.itemPrice.toDouble() * quantity;
    final formattedPrice =
        NumberFormat.currency(locale: "en-US", symbol: symbol).format(lineTotal);
    final imageUrl = product?.imageUrl ??
        (product?.additionalImages?.isNotEmpty == true
            ? product!.additionalImages!.first
            : "");

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: AppImage(
              imgUrl: imageUrl,
              height: 86,
              width: 86,
              fit: BoxFit.cover,
              borderColor: Colors.transparent,
              borderWidth: 0,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product?.name ?? "Product",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: KuduColors.ink,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    KuduPressable(
                      onTap: _busy != null
                          ? null
                          : () => _run('remove', widget.onRemoved),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: _busy == 'remove'
                            ? const KuduSpinner(size: 16, color: KuduColors.danger)
                            : const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: KuduColors.muted,
                              ),
                      ),
                    ),
                  ],
                ),
                if (widget.cartData.selectedVariant != null) ...[
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: KuduColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      widget.cartData.selectedVariant!.label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: KuduColors.ink,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formattedPrice,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: KuduColors.navy,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: KuduColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          KuduPressable(
                            onTap: _busy != null
                                ? null
                                : () async {
                                    if (quantity <= 1) {
                                      await _run('remove', widget.onRemoved);
                                      return;
                                    }
                                    await _run('minus', widget.onOneRemoved);
                                  },
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: KuduColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                  quantity <= 1
                                      ? Icons.delete_outline_rounded
                                      : Icons.remove_rounded,
                                  size: 16,
                                  color: quantity <= 1
                                      ? KuduColors.danger
                                      : KuduColors.navy),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: _busy == 'add' || _busy == 'minus'
                                ? const KuduSpinner(size: 14, color: KuduColors.navy)
                                : Text(
                              "$quantity",
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: KuduColors.ink,
                              ),
                            ),
                          ),
                          KuduPressable(
                            onTap: _busy != null
                                ? null
                                : () => _run('add', widget.onOneAdded),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: KuduColors.navy,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add_rounded,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
