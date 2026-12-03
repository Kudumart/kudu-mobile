part of '../screen.dart';

class _TrendingHeader extends StatelessWidget {
  const _TrendingHeader();

  @override
  Widget build(BuildContext context) {
    return KuduSectionHeader(
      title: "Trending now",
      subtitle: "What shoppers are loving this week",
      actionLabel: "See all",
      onAction: () => ProductSearchScreenRoute(
        SearchFilter(category: "Trending", trending: true),
      ).push(context),
    );
  }
}

class _QuickShopHeader extends StatelessWidget {
  const _QuickShopHeader();

  @override
  Widget build(BuildContext context) {
    return KuduSectionHeader(
      title: "Quick shop",
      subtitle: "Fresh listings near you",
      actionLabel: "Browse",
      onAction: () => const CategoriesScreenRoute().push(context),
    );
  }
}
