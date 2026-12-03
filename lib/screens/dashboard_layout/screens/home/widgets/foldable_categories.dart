part of '../screen.dart';

/// Two-row horizontal shelf of categories: tinted icon squares with a short
/// label underneath. Swipe for more; "All" in the header opens the browser.
class _FoldableProductCategories extends StatelessWidget {
  const _FoldableProductCategories();

  static const _tints = [
    KuduColors.pastelPeach,
    KuduColors.pastelBlue,
    KuduColors.pastelSage,
    KuduColors.pastelRose,
    KuduColors.pastelLavender,
    KuduColors.primarySoft,
  ];

  static const double _itemWidth = 76;
  static const double _rowHeight = 104;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HomeViewModel>(context, listen: false);
    return FutureBuilder(
      initialData: provider.categoriesModel,
      future: provider.fetchCategories(context: context),
      builder: (context, snapshot) {
        final data = snapshot.data?.data ?? [];
        final loading = data.isEmpty &&
            snapshot.connectionState == ConnectionState.waiting;
        if (data.isEmpty && !loading) return const SizedBox.shrink();

        final count = loading ? 8 : data.length;
        final columns = (count / 2).ceil();

        return SizedBox(
          height: _rowHeight * 2 + 8,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: columns,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, col) {
              return Column(
                children: [
                  for (final i in [col * 2, col * 2 + 1])
                    if (i < count)
                      SizedBox(
                        height: _rowHeight,
                        width: _itemWidth,
                        child: loading
                            ? const _CategorySkeleton()
                            : _Category(
                                name: data[i].name ?? "",
                                categoryId: data[i].id ?? "",
                                tint: _tints[i % _tints.length],
                              ),
                      ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: KuduColors.border,
      highlightColor: KuduColors.surface,
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: KuduColors.border,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 52,
            height: 10,
            decoration: BoxDecoration(
              color: KuduColors.border,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }
}

class _Category extends StatelessWidget {
  final String name;
  final String categoryId;
  final Color tint;

  const _Category({
    required this.name,
    required this.categoryId,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: () => ProductSearchScreenRoute(SearchFilter(
        category: name,
        categoryId: categoryId,
        isMainCategory: categoryId.isNotEmpty,
      )).push(context),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(
              KuduCategoryIcon.forName(name),
              size: 26,
              color: KuduColors.navy,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: KuduTypography.labelMedium.copyWith(
              fontSize: 11,
              height: 1.2,
              color: KuduColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
