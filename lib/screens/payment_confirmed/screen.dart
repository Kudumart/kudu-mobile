import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/app/routes/routes.dart';

import '../../core/images.dart';

class PaymentConfirmed extends StatelessWidget {
  const PaymentConfirmed({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        showBack: false,
        actions: [
          KuduAppBarAction(
            icon: Icons.close_rounded,
            tooltip: 'Close',
            onPressed: () => const HomeScreenRoute().go(context),
          ),
        ],
      ),
      bottomNavigationBar: KuduBottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KuduButton(
              label: "Track my order",
              onPressed: () => const ProfileScreenRoute().go(context),
            ),
            const SizedBox(height: 8),
            KuduButton(
              label: "Continue shopping",
              variant: KuduButtonVariant.ghost,
              onPressed: () => const HomeScreenRoute().go(context),
            ),
          ],
        ),
      ),
      body: const Center(
        child: SingleChildScrollView(
          child: KuduIllustratedState(
            illustration: AppUiImage.illoBag,
            illustrationHeight: 220,
            title: "Payment confirmed",
            message:
                "Thanks for shopping on KuduMart. Your payment is held safely in escrow until you confirm delivery.",
          ),
        ),
      ),
    );
  }
}
