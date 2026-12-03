part of '../screen.dart';

class _EmptyStoreView extends StatelessWidget {
  const _EmptyStoreView();

  @override
  Widget build(BuildContext context) {
    return KuduIllustratedState(
      illustration: AppUiImage.illoStore,
      illustrationHeight: 190,
      title: "Open your first store",
      message:
          "Reach buyers across KuduMart. Create a store, add products and start receiving orders and bids.",
      actionLabel: "Create my store",
      onAction: () => openCreateStoreSheet(context),
    );
  }
}
