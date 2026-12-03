part of '../screen.dart';

class _CompleteKYCContainer extends StatelessWidget {
  final UserData userProfile;
  const _CompleteKYCContainer({required this.userProfile});

  @override
  Widget build(BuildContext context) {
    final isPending = userProfile.kycStatus == 'pending';
    final needsChanges = userProfile.kycStatus == 'rejected' ||
        userProfile.kycStatus == 'changes_requested';
    final title = isPending
        ? 'KYC under review'
        : needsChanges
            ? 'KYC changes requested'
            : 'Get your business verified';
    final message = isPending
        ? 'Your details are being reviewed. We will notify you when a decision has been made.'
        : needsChanges
            ? 'Open your KYC form to update only the details that need attention.'
            : 'Complete the KYC form to become a verified vendor on Kudu';
    final buttonText = isPending
        ? 'View KYC'
        : needsChanges
            ? 'Fix KYC details'
            : 'Complete KYC';
    return GestureDetector(
      onTap: () {
        userProfile.accountType == "Vendor"
            ? const DoKYCScreenRoute().push(context)
            : VendorSwitch.promptBecomeVendor(context);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KuduColors.navy,
          borderRadius: KuduRadii.circular(KuduRadii.xl),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KuduEyebrowLabel(
                    isPending ? "In review" : "Verification",
                    color: KuduColors.primaryLight,
                  ),
                  const SizedBox(height: 6),
                  Text(title,
                      style: KuduTypography.titleLarge
                          .copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(message,
                      style: KuduTypography.bodySmall
                          .copyWith(color: KuduColors.textOnDarkMuted)),
                  const SizedBox(height: 12),
                  KuduBadge(
                    label: buttonText,
                    tone: KuduBadgeTone.light,
                    icon: Icons.arrow_forward_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(AppUiImage.illoStore, height: 86),
          ],
        ),
      ),
    );
  }
}
