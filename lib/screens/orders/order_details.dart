import 'package:date_format/date_format.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kudu/core/extensions.dart';
import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:provider/provider.dart';

import '../../models/home/order_details.dart';
import '../../models/reviews/review_models.dart';
import '../../core/colors.dart';
import '../../core/images.dart';
import '../../core/shared_widgets/overlay/overlay.dart';
import '../../providers/home_provider.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String? orderId;
  const OrderDetailsScreen({this.orderId, super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderDetails? item;
  bool loading = false;
  late HomeViewModel provider;
  var reviewController = TextEditingController();
  num starCount = 4;

  List<ReviewData> reviews = [];

  @override
  initState() {
    super.initState();
    provider = Provider.of<HomeViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProducts();
      getReviews();
    });
  }

  Future<void> getProducts({String? searchTerm}) async {
    if(mounted){
      setState(() {
        loading = true;
      });
    }
    if((widget.orderId ?? "").trim().isNotEmpty){
      var provider = Provider.of<HomeViewModel>(context, listen: false);
      item = await provider.fetchOrderDetails(context: context,showLoader: false,orderId: widget.orderId ?? "");
    }
    if(mounted){
      setState(() {
        loading = false;
      });
    }
  }
  void getReviews(){
    var provider = Provider.of<HomeViewModel>(context, listen: false);
    provider.fetchUserReviews(context: context, productId: item?.data?.firstOrNull?.product?.id ?? "").then((value) {
      if(mounted){
        if(value != null){
          setState(() {
            reviews = value.data ?? [];
          });
        }
      }
    });
  }

  Future<void> cancelOrder() async {
    AppUiOverlay.showLoadingIndicator(context);
    var provider = Provider.of<HomeViewModel>(context, listen: false);
    var newStatus = "cancelled";
    await Future.forEach((item?.data ?? <OrderDetail>[]), (e) async {
      var response = await provider.updateOrderStatus(context: context, status: newStatus, orderId: e.id ?? "");
      if(response){
        e.status = newStatus;
      }
    });
    AppUiOverlay.dismissLoadingIndicator();
    if(mounted){
      setState(() {
        loading = false;
      });
    }
  }
  Future<void> moveOrderToNextStatus() async {
    AppUiOverlay.showLoadingIndicator(context);
    var provider = Provider.of<HomeViewModel>(context, listen: false);
    var currentStatus = item?.data?.firstOrNull?.status?.toLowerCase();
    var newStatus = "";
    if(currentStatus == "pending") {
      newStatus = "processing";
    }else if(currentStatus == "processing") {
      newStatus = "shipped";
    }else if(currentStatus == "shipped") {
      newStatus = "delivered";
    }
    await Future.forEach((item?.data ?? <OrderDetail>[]), (e) async {
      var response = await provider.updateOrderStatus(context: context, status: newStatus, orderId: e.id ?? "");
      if(response){
        e.status = newStatus;
      }
    });
    AppUiOverlay.dismissLoadingIndicator();
    if(mounted){
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> _showConfirmDeliveryDialog() async {
    final codeController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final ok = await KuduModal.show<bool>(
      context: context,
      title: "Confirm delivery",
      icon: Icons.verified_rounded,
      iconColor: KuduColors.success,
      iconBackground: KuduColors.successSoft,
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter the delivery code you received when your order was shipped. Only confirm after you've received and checked your item — this releases payment to the seller.",
              style: KuduTypography.bodyMedium,
            ),
            const SizedBox(height: 16),
            KuduTextField(
              controller: codeController,
              label: "Delivery code",
              hint: "Enter delivery code",
              textInputAction: TextInputAction.done,
              inputFormatters: [
                TextInputFormatter.withFunction(
                  (oldValue, newValue) =>
                      newValue.copyWith(text: newValue.text.toUpperCase()),
                ),
              ],
              validator: (v) => (v ?? '').trim().isEmpty
                  ? "Enter the code to confirm delivery"
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        KuduButton(
          label: "Not yet",
          variant: KuduButtonVariant.outline,
          size: KuduButtonSize.md,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KuduButton(
          label: "Confirm",
          variant: KuduButtonVariant.success,
          size: KuduButtonSize.md,
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(true);
            }
          },
        ),
      ],
    );

    if (ok == true) {
      AppUiOverlay.showLoadingIndicator(context);
      final code = codeController.text.trim();
      bool anySuccess = false;
      for (final e in (item?.data ?? <OrderDetail>[])) {
        final orderItemId = e.id ?? "";
        if (orderItemId.isNotEmpty) {
          final res = await provider.confirmOrderDelivery(
            context: context,
            orderItemId: orderItemId,
            deliveryCode: code,
          );
          if (res) {
            e.status = "delivered";
            anySuccess = true;
          }
        }
      }
      AppUiOverlay.dismissLoadingIndicator();
      if (anySuccess && mounted) {
        setState(() {});
      }
    }
  }

  bool isDelivered(){
    var itemToReturn = false;
    for (var element in (item?.data ?? [])) {
      if(element.status?.toLowerCase() == "delivered"){
        itemToReturn = true;
      }else{
        itemToReturn = false;
        break;
      }
    }
    return itemToReturn;
  }

  bool isCancelled(){
    var itemToReturn = false;
    for (var element in (item?.data ?? [])) {
      if(element.status?.toLowerCase() == "cancelled"){
        itemToReturn = true;
      }else{
        itemToReturn = false;
        break;
      }
    }
    return itemToReturn;
  }

  bool isProcessing(){
    var itemToReturn = false;
    for (var element in (item?.data ?? [])) {
      if(element.status?.toLowerCase() == "processing"){
        itemToReturn = true;
      }else{
        itemToReturn = false;
        break;
      }
    }
    return itemToReturn;
  }

  bool isPending(){
    var itemToReturn = false;
    for (var element in (item?.data ?? [])) {
      if(element.status?.toLowerCase() == "pending"){
        itemToReturn = true;
      }else{
        itemToReturn = false;
        break;
      }
    }
    return itemToReturn;
  }

  bool isShipped(){
    var itemToReturn = false;
    for (var element in (item?.data ?? [])) {
      if(element.status?.toLowerCase() == "shipped"){
        itemToReturn = true;
      }else{
        itemToReturn = false;
        break;
      }
    }
    return itemToReturn;
  }

  bool isPendingLineActive(){
    return isPending() || isProcessing() || isShipped() || isDelivered();
  }

  bool isProcessingLineActive(){
    return isProcessing() || isShipped() || isDelivered();
  }

  bool isShippedLineActive(){
    return isShipped() || isDelivered();
  }

  bool isDeliveredLineActive(){
    return isDelivered();
  }

  num totalPrice(){
    num total = 0;
    if(item?.data != null){
      for(var i = 0; i < (item?.data?.length ?? 0); i++){
        total += num.tryParse(item?.data?[i].price?.toString() ?? "") ?? 0;
      }
    }
    return total;
  }

  String get currency{
    return item?.data?.firstOrNull?.product?.store?.currency?.symbol ?? "";
  }

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<HomeViewModel>(context, listen: false);
    final items = item?.data ?? <OrderDetail>[];
    final first = items.firstOrNull;
    final isSeller = provider.accountType == 'Vendor' &&
        first?.vendorId == provider.userData?.id;
    final placed =
        DateTime.tryParse(first?.createdAt ?? "")?.toLocal() ?? DateTime.now();
    final orderRef = (first?.orderId ?? widget.orderId ?? "");
    final shortRef = orderRef.length > 8
        ? orderRef.substring(orderRef.length - 8).toUpperCase()
        : orderRef.toUpperCase();

    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Order details",
        subtitle: shortRef.isEmpty ? null : "#$shortRef",
      ),
      body: Builder(builder: (context) {
        if (loading) return const KuduLoader(message: "Loading order…");
        if (items.isEmpty) {
          return const Center(
            child: KuduIllustratedState(
              illustration: AppUiImage.illoBag,
              title: "Order unavailable",
              message: "We couldn't load this order. Pull to refresh or try again later.",
            ),
          );
        }
        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          children: [
            // ── Hero ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: KuduColors.navy,
                borderRadius: KuduRadii.circular(KuduRadii.xl),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KuduEyebrowLabel(
                          "Placed ${formatDate(placed, [d, ' ', M, ' ', yyyy])}",
                          color: KuduColors.primaryLight,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "$currency${totalPrice()}",
                          style: KuduTypography.displayMedium
                              .copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items.length == 1 ? "1 item" : "${items.length} items",
                          style: KuduTypography.bodySmall
                              .copyWith(color: KuduColors.textOnDarkMuted),
                        ),
                      ],
                    ),
                  ),
                  KuduStatusPill(isCancelled()
                      ? "cancelled"
                      : (first?.status ?? "pending")),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Tracker ────────────────────────────────────────────
            _Panel(
              title: "Delivery progress",
              child: isCancelled()
                  ? Row(
                      children: [
                        const Icon(Icons.cancel_outlined,
                            color: KuduColors.danger),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text("This order was cancelled.",
                              style: KuduTypography.titleMedium
                                  .copyWith(color: KuduColors.danger)),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _TrackStep(
                          icon: Icons.receipt_long_rounded,
                          title: "Order placed",
                          caption: "We've received your order",
                          done: isPendingLineActive(),
                          next: isProcessingLineActive(),
                        ),
                        _TrackStep(
                          icon: Icons.inventory_2_outlined,
                          title: "Processing",
                          caption: "The seller is preparing your items",
                          done: isProcessingLineActive(),
                          next: isShippedLineActive(),
                        ),
                        _TrackStep(
                          icon: Icons.local_shipping_outlined,
                          title: "Shipped",
                          caption: "On its way to you",
                          done: isShippedLineActive(),
                          next: isDeliveredLineActive(),
                        ),
                        _TrackStep(
                          icon: Icons.home_rounded,
                          title: "Delivered",
                          caption: "Enjoy your purchase",
                          done: isDeliveredLineActive(),
                          isLast: true,
                        ),
                      ],
                    ),
            ),

            if (isShipped() && !isDelivered()) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: KuduColors.successSoft,
                  borderRadius: KuduRadii.circular(KuduRadii.lg),
                  border: Border.all(
                      color: KuduColors.success.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_rounded,
                            size: 20, color: KuduColors.success),
                        const SizedBox(width: 8),
                        Text("Escrow buyer protection",
                            style: KuduTypography.titleMedium
                                .copyWith(color: KuduColors.success)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Your payment is held safely. Once your item arrives and you've inspected it, confirm delivery to release payment to the seller.",
                      style: KuduTypography.bodySmall
                          .copyWith(color: KuduColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    KuduButton(
                      label: "Confirm delivery",
                      variant: KuduButtonVariant.success,
                      size: KuduButtonSize.md,
                      leadingIcon: Icons.check_circle_outline_rounded,
                      onPressed: _showConfirmDeliveryDialog,
                    ),
                  ],
                ),
              ),
            ],

            if (!isDelivered() && !isCancelled()) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: KuduButton(
                      label: "Cancel order",
                      variant: KuduButtonVariant.outline,
                      size: KuduButtonSize.md,
                      onPressed: () async {
                        final ok = await KuduModal.showConfirm(
                          context: context,
                          title: "Cancel this order?",
                          description:
                              "The seller will be notified and any payment held in escrow will be returned.",
                          confirmLabel: "Cancel order",
                          cancelLabel: "Keep order",
                          isDanger: true,
                        );
                        if (ok) await cancelOrder();
                      },
                    ),
                  ),
                  if (isSeller) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: KuduButton(
                        label: "Advance status",
                        variant: KuduButtonVariant.dark,
                        size: KuduButtonSize.md,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: () async {
                          final ok = await KuduModal.showConfirm(
                            context: context,
                            title: "Move to the next status?",
                            description:
                                "The buyer will see the updated delivery progress.",
                            confirmLabel: "Move on",
                          );
                          if (ok) await moveOrderToNextStatus();
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],

            // ── Items ──────────────────────────────────────────────
            const SizedBox(height: 16),
            _Panel(
              title: "Items in this order",
              child: Column(
                children: [
                  for (var k = 0; k < items.length; k++) ...[
                    if (k > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child:
                            Divider(height: 1, color: KuduColors.borderSubtle),
                      ),
                    Row(
                      children: [
                        AppImage(
                          imgUrl: items[k].product?.imageUrl ??
                              items[k].product?.additionalImages?.firstOrNull ??
                              "",
                          height: 64,
                          width: 64,
                          radius: 14,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                items[k].product?.name ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: KuduTypography.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${items[k].quantity} × $currency${items[k].price}",
                                style: KuduTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        KuduStatusPill(items[k].status ?? "pending"),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            if (reviews.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Panel(
                title: "Your review",
                child: Column(
                  children: [
                    for (final r in reviews)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppImage(
                              imgUrl: "",
                              radius: 360,
                              height: 36,
                              width: 36,
                              usePlaceHolder: true,
                              useTextPlaceholder: true,
                              placeHolderColor: Colors.white,
                              contactName:
                                  "${r.user?.firstName ?? ""} ${r.user?.lastName ?? ""}"
                                      .trim(),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${r.user?.firstName ?? ""} ${r.user?.lastName ?? ""}"
                                        .trim(),
                                    style: KuduTypography.titleMedium,
                                  ),
                                  SizedBox(
                                    height: 18,
                                    child: FittedBox(
                                      alignment: Alignment.centerLeft,
                                      child: StarSelector(
                                          initialValue: r.rating ?? 0),
                                    ),
                                  ),
                                  if ((r.comment ?? "").trim().isNotEmpty)
                                    Text(r.comment!,
                                        style: KuduTypography.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],

            if (isDelivered() && !isSeller && first?.vendorId != provider.userData?.id) ...[
              const SizedBox(height: 16),
              _Panel(
                title: "How was it?",
                subtitle: "Your review helps other buyers shop with confidence.",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StarSelector(
                      initialValue: starCount,
                      onSelected: (num value) =>
                          setState(() => starCount = value),
                    ),
                    const SizedBox(height: 12),
                    KuduTextField(
                      controller: reviewController,
                      hint: "What did you like or dislike?",
                      maxLines: 4,
                    ),
                    const SizedBox(height: 14),
                    KuduButton(
                      label: "Submit review",
                      onPressed: () async {
                        var provider =
                            Provider.of<HomeViewModel>(context, listen: false);
                        var response = await provider.createReview(
                          context: context,
                          productId: items.firstOrNull?.product?.id ?? "",
                          rating: starCount,
                          orderId: items.firstOrNull?.orderId ?? "",
                          comment: reviewController.text,
                        );
                        if (response) {
                          reviewController.clear();
                          if (mounted) setState(() => starCount = 4);
                          getReviews();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

/// White section panel used throughout order details.
class _Panel extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  const _Panel({required this.title, required this.child, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: KuduTypography.titleLarge),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: KuduTypography.bodySmall),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// One row of the vertical delivery tracker.
class _TrackStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String caption;
  final bool done;
  final bool next;
  final bool isLast;

  const _TrackStep({
    required this.icon,
    required this.title,
    required this.caption,
    required this.done,
    this.next = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: done ? KuduColors.primary : KuduColors.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  done ? Icons.check_rounded : icon,
                  size: 17,
                  color: done ? Colors.white : KuduColors.textLight,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: next ? KuduColors.primary : KuduColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 6, bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: KuduTypography.titleMedium.copyWith(
                      color: done ? KuduColors.ink : KuduColors.muted,
                    ),
                  ),
                  Text(caption, style: KuduTypography.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StarSelector extends StatelessWidget {
  const StarSelector({
    super.key,
    this.initialValue = 4,
    this.onSelected,
  });
  final num initialValue;
  final Function(num)? onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: context.height * 0.1,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 1; i <= 5; i++)
            GestureDetector(
              onTap: () {
                if (onSelected != null) {
                  onSelected!(i);
                }
              },
              child: Icon(
                i <= initialValue
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: i <= initialValue ? KuduColors.warning : KuduColors.border,
                size: 38,
              ),
            ),
        ],
      ),
    );
  }
}

class DotIndicator extends StatelessWidget {
  final bool isActive;
  const DotIndicator({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: isActive ? AppUiColor.primary : KuduColors.muted,
        shape: BoxShape.circle,
      ),
    );
  }
}
