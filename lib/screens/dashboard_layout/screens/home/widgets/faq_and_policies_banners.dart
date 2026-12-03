part of '../screen.dart';

class _FaqBanner extends StatelessWidget {
  const _FaqBanner();

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: () => const FAQScreenRoute().push(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: KuduColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: KuduColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                size: 21,
                color: KuduColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text("Help & FAQs", style: KuduTypography.titleMedium),
            const SizedBox(height: 3),
            Text(
              "Quick answers & support",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KuduTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PoliciesBanner extends StatelessWidget {
  const _PoliciesBanner();

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: () => const PrivacyPolicyScreenRoute().push(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: KuduColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: KuduColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.verified_user_outlined,
                size: 21,
                color: KuduColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text("Buyer Protection", style: KuduTypography.titleMedium),
            const SizedBox(height: 3),
            Text(
              "Returns, privacy & terms",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KuduTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
