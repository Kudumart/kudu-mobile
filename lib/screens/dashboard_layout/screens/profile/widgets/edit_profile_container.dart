part of '../screen.dart';

/// Navy identity card at the top of Profile.
class _EditProfileContainer extends StatelessWidget {
  const _EditProfileContainer();

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(builder: (context, model, child) {
      final name =
          "${model.firstName ?? ''} ${model.lastName ?? ''}".trim();
      final isVendor = model.accountType?.toLowerCase() == 'vendor';
      return KuduPressable(
        onTap: () => const EditProfileScreenRoute().push(context),
        pressedScale: 0.98,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: KuduColors.navy,
            borderRadius: KuduRadii.circular(KuduRadii.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -70,
                top: -80,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: KuduColors.primary.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: KuduColors.primary,
                    ),
                    child: model.photo != null
                        ? UserCircleAvatar(
                            model.photo,
                            circleRadius: 28,
                            imageSize: const Size(56, 56),
                          )
                        : ClipOval(
                            child: Image.asset(AppUiImage.userAvatar,
                                height: 56, width: 56, fit: BoxFit.cover),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? "Your profile" : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KuduTypography.headlineMedium
                              .copyWith(color: Colors.white),
                        ),
                        if ((model.email ?? '').isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            model.email!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KuduTypography.bodySmall.copyWith(
                              color: KuduColors.textOnDarkMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            KuduBadge(
                              label: isVendor ? "Vendor" : "Buyer",
                              tone: KuduBadgeTone.light,
                              icon: isVendor
                                  ? Icons.storefront_rounded
                                  : Icons.person_rounded,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Edit profile",
                              style: KuduTypography.labelMedium.copyWith(
                                color: KuduColors.primaryLight,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                size: 18, color: KuduColors.primaryLight),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}
