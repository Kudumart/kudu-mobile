part of '../screen.dart';

class _CartProductCard extends StatelessWidget {
  final GetProductModel product;
  final GetStoreModel store;

  const _CartProductCard(
    this.product,
    this.store,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 9),
      decoration: BoxDecoration(
          borderRadius: KuduRadii.circular(KuduRadii.lg),
          border: Border.all(color: KuduColors.border)),
      child: Row(
        children: [
          // product image
          AppImage(
            imgUrl: product.imageUrl ?? product.additionalImages?.firstOrNull ?? "",
            height: 97,
            width: 97,
            fit: BoxFit.cover,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: _ProductInfo(
              name: product.name!,
              condition: product.condition?.toProductCondition.printableName() ?? "",
              formattedPrice: product.price!,
            ),
          ),
          const SizedBox(width: 24),
          _EditAndRemove(
            product: product,
            store: store,
          )
        ],
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final String name;
  final String condition;
  final String formattedPrice;
  const _ProductInfo({
    required this.name,
    required this.condition,
    required this.formattedPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name,
            maxLines: 2,
            overflow: TextOverflow.fade,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(condition,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: KuduColors.muted)),
        const Expanded(child: SizedBox()),
        Text(formattedPrice,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))
      ],
    );
  }
}

class _EditAndRemove extends StatelessWidget {
  final GetProductModel product;
  final GetStoreModel store;
  const _EditAndRemove({
    required this.product,
    required this.store,
  });

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    final ok = await KuduModal.showConfirm(
      context: context,
      title: 'Delete "${product.name ?? 'this product'}"?',
      description:
          "It will be removed from your store and buyers won't be able to find it.",
      confirmLabel: 'Delete',
      isDanger: true,
    );
    if (!ok || !context.mounted) return;
    if (product.isAuction) {
      Provider.of<StoreViewModel>(context, listen: false).deleteAuctionProduct(
        context: context,
        productId: product.id!,
      );
    } else {
      Provider.of<StoreViewModel>(context, listen: false).deleteProduct(
        context: context,
        productId: product.id!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        InkResponse(
          onTap: () => _showDeleteConfirmation(context),
          child: const Icon(
            Icons.delete,
            color: Color.fromARGB(255, 240, 113, 59),
            size: 16,
          ),
        ),
        _EditButton(store, product),
      ],
    );
  }
}
