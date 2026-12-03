part of 'dashboard_layout.dart';

/// Floating deep-navy dock. The active tab expands into an orange pill with
/// its label; the raised centre button opens Categories.
class _KuduDock extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onSelect;

  const _KuduDock({required this.activeIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isCustomer = context.select<HomeViewModel, bool>(
      (m) => m.accountType == null || m.accountType == "Customer",
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
        decoration: BoxDecoration(
          color: KuduColors.navy,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: KuduColors.navyDark.withValues(alpha: 0.24),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _DockItem(
              isActive: activeIndex == 0,
              svgIcon: AppUiIcon.home,
              label: "Home",
              onTap: () => onSelect(0),
            ),
            _DockItem(
              isActive: activeIndex == 1,
              svgIcon: AppUiIcon.chat,
              label: "Chat",
              onTap: () => onSelect(1),
            ),
            KuduPressable(
              onTap: () {
                HapticFeedback.selectionClick();
                const CategoriesScreenRoute().push(context);
              },
              pressedScale: 0.9,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: KuduColors.primary,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.grid_view_rounded,
                  color: Colors.white,
                  size: 21,
                  semanticLabel: 'Categories',
                ),
              ),
            ),
            _DockItem(
              isActive: activeIndex == 2,
              svgIcon: isCustomer ? AppUiIcon.cart : AppUiIcon.storeFront,
              label: isCustomer ? "Cart" : "Store",
              onTap: () => onSelect(2),
            ),
            _DockItem(
              isActive: activeIndex == 3,
              svgIcon: AppUiIcon.user,
              label: "Profile",
              onTap: () => onSelect(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final bool isActive;
  final String svgIcon;
  final String label;
  final VoidCallback onTap;

  const _DockItem({
    required this.isActive,
    required this.svgIcon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: KuduPressable(
        onTap: onTap,
        enableHaptics: false,
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            height: 46,
            padding: EdgeInsets.symmetric(horizontal: isActive ? 14 : 11),
            decoration: BoxDecoration(
              color: isActive ? KuduColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  svgIcon,
                  height: 20,
                  width: 20,
                  colorFilter: ColorFilter.mode(
                    isActive ? Colors.white : KuduColors.textOnDarkMuted,
                    BlendMode.srcIn,
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: isActive
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                            softWrap: false,
                            style: KuduTypography.labelMedium.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ),
    );
  }
}
