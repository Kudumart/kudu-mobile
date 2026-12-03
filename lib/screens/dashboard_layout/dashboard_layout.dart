import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:kudu/app/auth_gate.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/providers/home_provider.dart';
import 'package:provider/provider.dart';
import 'package:kudu/screens/cart/cart_main_screen.dart';

part 'bottom_nav_bar.dart';

/// Tab shell: Home · Chat · [Categories] · Cart/Store · Profile.
/// (Cart opens as a full-screen page for buyers; Store is a tab for vendors.)
///
/// Navigation rules (keep these consistent app-wide):
/// * Tabs switch with `goBranch` and keep their state.
/// * Re-tapping the active tab pops it back to its root.
/// * Guests tapping a members-only tab get the [AuthGate] sheet.
/// * The centre button opens Categories as a pushed screen.
class DashboardLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const DashboardLayout({required this.navigationShell, super.key});

  static const int _home = 0, _messages = 1, _commerce = 2;

  void _onSelect(BuildContext context, int branch) {
    final isCustomer =
        Provider.of<HomeViewModel>(context, listen: false).accountType ==
            "Customer";

    if (branch != _home &&
        !AuthGate.require(
          context,
          title: switch (branch) {
            _messages => 'Your conversations live here',
            _commerce => isCustomer || !AuthGate.isLoggedIn
                ? 'Your cart is waiting'
                : 'Your store lives here',
            _ => 'Sign in to see your profile',
          },
          message: switch (branch) {
            _messages =>
              'Sign in to chat with sellers, negotiate prices and follow up on orders.',
            _commerce =>
              'Sign in to keep items in your cart across devices and check out securely.',
            _ =>
              'Sign in to manage orders, saved items, installments and settings.',
          },
        )) {
      return;
    }

    HapticFeedback.selectionClick();

    if (branch == _commerce) {
      // Buyers: the cart is a focused checkout flow, opened full-screen
      // (back button, no dock). Vendors: the Store tab.
      if (isCustomer) {
        KuduNav.push(context, const CartMainScreen());
      } else {
        const MyStoreScreenRoute().go(context);
      }
      return;
    }

    navigationShell.goBranch(
      branch,
      initialLocation: branch == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: KuduColors.cream,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: _KuduDock(
          activeIndex: navigationShell.currentIndex,
          onSelect: (i) => _onSelect(context, i),
        ),
      ),
    );
  }
}
