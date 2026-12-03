part of '../screen.dart';

class _AppBar extends StatelessWidget {
  final HomeViewModel provider;

  const _AppBar({
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final isVendor = provider.accountType?.toLowerCase() == 'vendor';
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: UiConstant.horizontalPadding),
      child: Row(
        children: [
          KuduPressable(
            onTap: () {
              if (AuthGate.require(context)) {
                const ProfileScreenRoute().go(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: KuduColors.primary,
              ),
              child: provider.photo != null
                  ? UserCircleAvatar(
                      provider.photo,
                      circleRadius: 20,
                      imageSize: const Size(40, 40),
                    )
                  : ClipOval(
                      child: Image.asset(
                        AppUiImage.userAvatar,
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _timeGreeting(),
                  style: KuduTypography.bodySmall.copyWith(
                    color: KuduColors.textOnDarkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  provider.firstName != null
                      ? "${_formatUserName()} 👋"
                      : "Welcome to KuduMart",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KuduTypography.headlineMedium
                      .copyWith(color: Colors.white),
                ),
                if (isVendor) ...[
                  const SizedBox(height: 4),
                  _KycStatusBadge(
                    status: provider.kycStatus,
                    onTap: () => const ProfileScreenRoute().go(context),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          const CountrySelectDropdown(isDark: true),
          const SizedBox(width: 8),
          if (isVendor) ...[
            KuduAppBarAction(
              icon: Icons.shopping_bag_outlined,
              tooltip: 'My cart',
              onDark: true,
              onPressed: () => KuduNav.push(context, const CartMainScreen()),
            ),
            const SizedBox(width: 8),
          ],
          KuduAppBarAction(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            onDark: true,
            onPressed: () {
              if (AuthGate.require(context,
                  title: 'Stay in the loop',
                  message:
                      'Sign in to get order updates, bid alerts and messages from sellers.')) {
                const NotificationsScreenRoute().push(context);
              }
            },
          ),
        ],
      ),
    );
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good morning";
    if (hour < 17) return "Good afternoon";
    return "Good evening";
  }

  String _formatUserName() {
    final nameParts = provider.firstName!.split(' ');
    if (nameParts.length > 1) {
      // If the name has multiple parts (e.g., first and last name)
      for (final part in nameParts) {
        if (part.length <= 8) {
          return part;
        }
      }
    }

    if (provider.firstName!.length <= 8) {
      return provider.firstName!;
    }

    // If the name is a single part or all parts are longer than 8 characters
    return "${provider.firstName!.substring(0, 8)}.";
  }
}

class _KycStatusBadge extends StatelessWidget {
  final String? status;
  final VoidCallback onTap;

  const _KycStatusBadge({required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final normalized = status?.toLowerCase();
    late final String label;
    late final Color foreground;
    late final Color background;
    late final IconData icon;

    switch (normalized) {
      case 'approved':
      case 'verified':
        label = 'Verified';
        foreground = const Color(0xFF067647);
        background = const Color(0xFFECFDF3);
        icon = Icons.verified_outlined;
        break;
      case 'pending':
      case 'under_review':
        label = 'Under Review';
        foreground = const Color(0xFFB54708);
        background = const Color(0xFFFFFAEB);
        icon = Icons.schedule_outlined;
        break;
      case 'rejected':
      case 'changes_requested':
        label = 'Changes Requested';
        foreground = const Color(0xFFB42318);
        background = const Color(0xFFFEF3F2);
        icon = Icons.error_outline;
        break;
      default:
        label = 'Unverified';
        foreground = const Color(0xFFC4320A);
        background = const Color(0xFFFFF4ED);
        icon = Icons.shield_outlined;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 145),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: foreground.withValues(alpha: .22)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: foreground),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right, size: 13, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
