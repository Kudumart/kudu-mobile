import 'package:flutter/material.dart';
import 'package:kudu/app/auth_gate.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/shared_widgets/overlay/overlay.dart';
import 'package:kudu/models/enums_and_extensions.dart';
import 'package:kudu/providers/home_provider.dart';
import 'package:provider/provider.dart';

/// Single entry point for "Sell on KuduMart" / "My store" everywhere.
///
/// * Guest            → seller-flavoured AuthGate sheet
/// * Vendor           → Store tab
/// * Customer         → confirm switching to a vendor account, then KYC
abstract class VendorSwitch {
  static Future<void> openStore(BuildContext context) async {
    if (!AuthGate.require(
      context,
      title: 'Start selling on KuduMart',
      message:
          'Open a seller account to list products, run auctions and get paid securely.',
      userType: UserType.vendor,
    )) {
      return;
    }

    final model = Provider.of<HomeViewModel>(context, listen: false);
    if (model.accountType == 'Vendor') {
      const MyStoreScreenRoute().go(context);
      return;
    }
    await promptBecomeVendor(context);
  }

  static Future<void> promptBecomeVendor(BuildContext context) async {
    final confirmed = await KuduModal.showConfirm(
      context: context,
      title: 'Switch to a vendor account',
      description:
          'You\'ll be able to open a store, list products and run auctions. '
          'We\'ll ask you to complete a quick KYC check next.',
      confirmLabel: 'Switch & continue',
      cancelLabel: 'Not now',
    );
    if (!confirmed || !context.mounted) return;

    final ok = await Provider.of<HomeViewModel>(context, listen: false)
        .becomeVendor(context: context);
    if (ok && context.mounted) {
      const DoKYCScreenRoute().push(context);
      AppUiOverlay().showSuccessSnackbarMessage(
        context,
        message: "You're now a vendor — complete your KYC to start selling",
      );
    }
  }
}
