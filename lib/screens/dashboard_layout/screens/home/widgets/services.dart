part of '../screen.dart';

/// Home quick-access row. This is the single place for marketplace
/// destinations that aren't tabs (the old side drawer is gone).
class _Services extends StatelessWidget {
  const _Services();

  @override
  Widget build(BuildContext context) {
    final isVendor = context.select<HomeViewModel, bool>(
      (m) => m.accountType == 'Vendor',
    );

    final actions = <_QuickAction>[
      _QuickAction(
        label: "Auctions",
        icon: Icons.gavel_rounded,
        live: true,
        onTap: () => const AuctionLandingScreenRoute().push(context),
      ),
      _QuickAction(
        label: isVendor ? "My store" : "Sell",
        icon: Icons.storefront_rounded,
        highlight: true,
        onTap: () => VendorSwitch.openStore(context),
      ),
      _QuickAction(
        label: "Services",
        icon: Icons.handyman_rounded,
        onTap: () => KuduNav.push(context, const ServicesMarketplaceScreen()),
      ),
      _QuickAction(
        label: "Jobs",
        icon: Icons.work_outline_rounded,
        onTap: () {
          if (AuthGate.require(context,
              title: 'Find work on KuduMart',
              message: 'Sign in to browse and apply for jobs posted by vendors.')) {
            KuduNav.push(context, const JobsSearchScreen());
          }
        },
      ),
      _QuickAction(
        label: "Adverts",
        icon: Icons.campaign_outlined,
        onTap: () {
          if (AuthGate.require(context,
              title: 'Promote with adverts',
              message: 'Sign in to create and manage adverts for your products.')) {
            KuduNav.push(context, const AdvertsScreen());
          }
        },
      ),
      _QuickAction(
        label: "Help",
        icon: Icons.support_agent_rounded,
        onTap: () => const FAQScreenRoute().push(context),
      ),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => _QuickActionTile(action: actions[i]),
      ),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool live;
  final bool highlight;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.live = false,
    this.highlight = false,
  });
}

class _QuickActionTile extends StatelessWidget {
  final _QuickAction action;
  const _QuickActionTile({required this.action});

  @override
  Widget build(BuildContext context) {
    final hl = action.highlight;
    return KuduPressable(
      onTap: action.onTap,
      child: SizedBox(
        width: 66,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 58,
                  width: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hl ? KuduColors.navy : KuduColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: hl ? null : Border.all(color: KuduColors.borderSubtle),
                  ),
                  child: Icon(
                    action.icon,
                    size: 24,
                    color: hl ? KuduColors.primaryLight : KuduColors.navy,
                  ),
                ),
                if (action.live)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: KuduColors.primary,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: KuduColors.cream, width: 2),
                      ),
                      child: Text(
                        'LIVE',
                        style: KuduTypography.labelMedium.copyWith(
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: KuduTypography.labelMedium.copyWith(
                fontSize: 12,
                color: KuduColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
