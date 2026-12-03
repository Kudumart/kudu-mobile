part of '../screen.dart';

// part of '../my_store_screen.dart';

class _StoreInfoCard extends StatelessWidget {
  final GetStoreModel store;
  const _StoreInfoCard(this.store);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(store.id ?? UniqueKey().toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        final confirmed = await KuduModal.showConfirm(
          context: context,
          title: 'Delete "${store.name ?? 'store'}"?',
          description:
              'All of this store\'s listings will be removed. This can\'t be undone.',
          confirmLabel: 'Delete store',
          isDanger: true,
        );
        if (confirmed && context.mounted) {
          await Provider.of<HomeViewModel>(context, listen: false).deleteStore(
            context: context,
            storeId: store.id!,
          );
        }
        return confirmed;
      },
      background: Container(
        decoration: BoxDecoration(
          color: KuduColors.danger,
          borderRadius: KuduRadii.circular(KuduRadii.lg),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: KuduPressable(
        onTap: () => StoreDetailsScreenRoute(store).push(context),
        pressedScale: 0.98,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: KuduColors.borderSubtle),
            borderRadius: KuduRadii.circular(KuduRadii.lg),
            color: KuduColors.surface,
          ),
          child: Row(
            children: [
              _BuildingIcon(store: store),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            store.name ?? 'Store',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KuduTypography.titleLarge,
                          ),
                        ),
                        if (store.isVerified == true) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded,
                              size: 16, color: KuduColors.info),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.createdAt != null
                          ? "Since ${formatDate(store.createdAt!, [d, " ", M, " ", yyyy])}"
                          : "Tap to manage",
                      style: KuduTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: KuduColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuildingIcon extends StatelessWidget {
  final GetStoreModel store;
  const _BuildingIcon({required this.store});

  @override
  Widget build(BuildContext context) {
    return AppImage(
      radius: 16,
      height: 52,
      width: 52,
      backgroundColor: KuduColors.primarySoft,
      imgUrl: (store.logo?.trim() ?? "").isNotEmpty
          ? store.logo!
          : AppUiIcon.storeFront,
      placeHolderColor: KuduColors.primary,
    );
  }
}
