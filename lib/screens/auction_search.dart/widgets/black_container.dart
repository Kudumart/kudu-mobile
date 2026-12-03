part of '../screen.dart';

/// Search + quick actions header for All Auctions.
class _BlackContainer extends StatelessWidget {
  const _BlackContainer({this.controller});
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: UiConstant.horizontalPadding),
      child: Column(
        children: [
          KuduSearchField(controller: controller, hint: 'Search auctions'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: KuduButton(
                  label: "Sell at auction",
                  size: KuduButtonSize.md,
                  leadingIcon: Icons.gavel_rounded,
                  onPressed: () => VendorSwitch.openStore(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
