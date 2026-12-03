import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';

import '../installments/installments_screen.dart';
import '../orders/order_main_screen.dart';

/// Confirmation shown after a successful checkout (full payment or
/// installment deposit). Replaces jumping straight into the Orders list.
class OrderPlacedScreen extends StatelessWidget {
  final String amountPaid;
  final int itemCount;
  final bool isInstallment;
  final bool isPickup;
  final bool isPayOnDelivery;
  final String? podNote;

  const OrderPlacedScreen({
    super.key,
    required this.amountPaid,
    required this.itemCount,
    this.isInstallment = false,
    this.isPickup = false,
    this.isPayOnDelivery = false,
    this.podNote,
  });

  void _continueShopping(BuildContext context) {
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    const HomeScreenRoute().go(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _continueShopping(context);
      },
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        appBar: KuduAppBar(
          showBack: false,
          actions: [
            KuduAppBarAction(
              icon: Icons.close_rounded,
              tooltip: 'Close',
              onPressed: () => _continueShopping(context),
            ),
          ],
        ),
        bottomNavigationBar: KuduBottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KuduButton(
                label: isInstallment ? "View my plan" : "Track my order",
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () => KuduNav.replace(
                  context,
                  isInstallment
                      ? const InstallmentsScreen()
                      : const OrderMainScreen(),
                ),
              ),
              const SizedBox(height: 6),
              KuduButton(
                label: "Continue shopping",
                variant: KuduButtonVariant.ghost,
                onPressed: () => _continueShopping(context),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: KuduIllustratedState(
                illustration: AppUiImage.illoBag,
                illustrationHeight: 190,
                title: isInstallment ? "Your plan is active" : "Order placed!",
                message: isInstallment
                    ? "Your deposit is in. We've reserved your item — pay the remaining installments on time to receive it."
                    : isPayOnDelivery
                        ? "No payment needed now. Have $amountPaid ready in cash or for a POS transfer when your order ${isPickup ? 'is picked up' : 'arrives'}."
                        : "Thanks for shopping on KuduMart. The seller has been notified and will start preparing your order.",
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: KuduColors.surface,
                borderRadius: KuduRadii.circular(KuduRadii.xl),
                border: Border.all(color: KuduColors.borderSubtle),
              ),
              child: Column(
                children: [
                  KuduInfoRow(
                    label: isInstallment
                        ? "Deposit paid"
                        : isPayOnDelivery
                            ? (isPickup ? "Pay on pickup" : "Pay on delivery")
                            : "Amount paid",
                    value: amountPaid,
                    emphasize: true,
                  ),
                  KuduInfoRow(
                    label: "Items",
                    value: itemCount == 1 ? "1 item" : "$itemCount items",
                  ),
                  KuduInfoRow(
                    label: "Fulfilment",
                    value: isPickup ? "Store pickup" : "Door delivery",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: KuduColors.successSoft,
                borderRadius: KuduRadii.circular(KuduRadii.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined,
                      size: 20, color: KuduColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isPayOnDelivery
                          ? (podNote ??
                              "Pay in cash or via POS transfer when your order arrives or at pickup.")
                          : "Payment is held in escrow. Confirm delivery from your order once it arrives to release it to the seller.",
                      style: KuduTypography.bodySmall
                          .copyWith(color: KuduColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
