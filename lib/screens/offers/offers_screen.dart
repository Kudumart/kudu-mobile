import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/colors.dart';
import '../../core/shared_widgets/overlay/overlay.dart';
import '../../providers/home_provider.dart';
import '../cart/create_shipping_address.dart';
import '../orders/order_main_screen.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  bool _loading = true;
  List<dynamic> _offers = [];

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  Future<void> _loadOffers() async {
    setState(() => _loading = true);
    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final offers = await homeViewModel.fetchMyOffers(context: context);
    if (mounted) {
      setState(() {
        _offers = offers;
        _loading = false;
      });
    }
  }

  String _formatMoney(dynamic amount, [String symbol = "₦"]) {
    final numVal = num.tryParse(amount?.toString() ?? "0") ?? 0;
    return NumberFormat.currency(locale: "en-US", symbol: symbol).format(numVal);
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return KuduColors.success;
      case 'countered':
        return KuduColors.info;
      case 'completed':
        return const Color(0xFF0D9488);
      case 'rejected':
        return KuduColors.danger;
      default:
        return KuduColors.primary;
    }
  }

  String _statusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return "Waiting for Seller";
      case 'countered':
        return "Seller Countered";
      case 'accepted':
        return "Ready for Payment";
      case 'rejected':
        return "Offer Declined";
      case 'completed':
        return "Order Placed";
      default:
        return status ?? "Pending";
    }
  }

  Future<void> _handleRespond(String offerId, String responseStatus) async {
    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final success = await homeViewModel.respondToOffer(
      context: context,
      offerId: offerId,
      status: responseStatus,
    );
    if (success && mounted) {
      await _loadOffers();
    }
  }

  Future<void> _handlePayOffer(dynamic offer) async {
    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final location = homeViewModel.userData?.location;
    final addressText = [
      (location?.address ?? "").trim(),
      (location?.city ?? "").trim(),
      (location?.state ?? "").trim(),
      (location?.country ?? "").trim(),
    ].where((s) => s.isNotEmpty).join(", ");

    if (addressText.isEmpty || (location?.address ?? "").trim().isEmpty) {
      AppUiOverlay().showErrorSnackbarMessage(
        context,
        message: "Please set your delivery address before completing payment",
      );
      await KuduNav.push(context, const CreateShippingAddress());
      return;
    }

    final offerId = offer['id']?.toString() ?? "";
    final payableAmount = (num.tryParse(
          offer['counterPrice']?.toString() ?? offer['offeredPrice']?.toString() ?? "0",
        ) ??
        0).toDouble();

    AppUiOverlay.showLoadingIndicator(context);
    final prepared = await homeViewModel.initiateOfferPayment(
      context: context,
      offerId: offerId,
    );
    AppUiOverlay.dismissLoadingIndicator();

    if (prepared == null) return;

    final refId = prepared['refId']?.toString() ?? "";
    if (refId.isEmpty) {
      if (mounted) {
        AppUiOverlay().showErrorSnackbarMessage(context, message: "Payment session could not be established");
      }
      return;
    }

    final payResult = await homeViewModel.initiatePayment(
      context: context,
      amount: payableAmount,
      reference: refId,
    );

    if (payResult != null && payResult.reference != null && payResult.reference!.isNotEmpty) {
      AppUiOverlay.showLoadingIndicator(context);
      final checkedOut = await homeViewModel.checkoutOffer(
        context: context,
        offerId: offerId,
        refId: payResult.reference!,
        shippingAddress: addressText,
      );
      AppUiOverlay.dismissLoadingIndicator();

      if (checkedOut && mounted) {
        KuduNav.push(context, const OrderMainScreen());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _offers
        .where((o) => (o['status']?.toString().toLowerCase() ?? '') == 'pending')
        .length;
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Offers & negotiations",
        subtitle: _offers.isEmpty
            ? "Prices you've proposed to sellers"
            : pending > 0
                ? "$pending awaiting a reply"
                : "${_offers.length} offers",
      ),
      body: _loading
          ? const KuduLoader(message: "Loading your offers…")
          : RefreshIndicator(
              color: KuduColors.primary,
              onRefresh: _loadOffers,
              child: _offers.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [_buildEmptyState()],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                      itemCount: _offers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _buildOfferCard(_offers[index]),
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return KuduIllustratedState(
      illustration: AppUiImage.illoBag,
      title: "No offers yet",
      message:
          "See something you like? Tap “Make an offer” on a product page to propose your price to the seller.",
      actionLabel: "Browse products",
      onAction: () => const HomeScreenRoute().go(context),
    );
  }

  Widget _buildOfferCard(dynamic offer) {
    final product = offer['product'] as Map<String, dynamic>?;
    final productName = product?['name']?.toString() ?? "Product";
    final productImage = product?['image_url']?.toString() ?? "";
    final originalPrice = product?['price'];
    final offeredPrice = offer['offeredPrice'];
    final counterPrice = offer['counterPrice'];
    final status = offer['status']?.toString() ?? "pending";
    final message = offer['message']?.toString();
    final offerId = offer['id']?.toString() ?? "";

    return Container(
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product info & Status Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (productImage.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      productImage,
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 54,
                        height: 54,
                        color: KuduColors.surfaceMuted,
                        child: const Icon(Icons.image_not_supported_outlined, size: 20),
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Listed: ${_formatMoney(originalPrice)}",
                        style: TextStyle(
                          fontSize: 12,
                          color: KuduColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusLabel(status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _statusColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),

            // Negotiation amounts
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Your Offered Price", style: TextStyle(fontSize: 11, color: KuduColors.muted)),
                      const SizedBox(height: 2),
                      Text(
                        _formatMoney(offeredPrice),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                if (counterPrice != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Seller's Counteroffer", style: TextStyle(fontSize: 11, color: KuduColors.info)),
                        const SizedBox(height: 2),
                        Text(
                          _formatMoney(counterPrice),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: KuduColors.info),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            if (message != null && message.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                "Note: \"$message\"",
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: KuduColors.textSecondary),
              ),
            ],

            // Actions for Countered Status
            if (status == 'countered') ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: KuduColors.danger,
                        side: BorderSide(color: KuduColors.danger.withValues(alpha: 0.35)),
                      ),
                      onPressed: () => _handleRespond(offerId, 'rejected'),
                      child: const Text("Decline"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppUiColor.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _handleRespond(offerId, 'accepted'),
                      child: const Text("Accept Counter"),
                    ),
                  ),
                ],
              ),
            ],

            // Actions for Accepted Status (Ready for Payment)
            if (status == 'accepted') ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KuduColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.payment_rounded, size: 18),
                  label: Text("Pay ${_formatMoney(counterPrice ?? offeredPrice)} & Order"),
                  onPressed: () => _handlePayOffer(offer),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
