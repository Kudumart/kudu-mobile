import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/models/enums_and_extensions.dart';
import 'package:kudu/models/search_filter.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:provider/provider.dart';
import 'package:kudu/models/home/categories_model.dart';

import '../../providers/home_provider.dart';


class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

/// Two-pane category browser: category rail on the left, the selected
/// category's sub-categories on the right. Opened from the dock's centre
/// button and from "All" on Home.
class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _activeId;
  late final Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _future = Provider.of<HomeViewModel>(context, listen: false)
        .fetchCategories(context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Categories",
        subtitle: "Browse everything on KuduMart",
        actions: [
          KuduAppBarAction(
            icon: Icons.search_rounded,
            tooltip: "Search",
            onPressed: () =>
                ProductSearchScreenRoute(SearchFilter(isSearch: true))
                    .push(context),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final c in const [
                  ProductCondition.brandNew,
                  ProductCondition.refurbished,
                  ProductCondition.fairlyused,
                ]) ...[
                  KuduChip(
                    label: c.printableName(),
                    icon: c == ProductCondition.brandNew
                        ? Icons.auto_awesome_rounded
                        : c == ProductCondition.refurbished
                            ? Icons.build_circle_outlined
                            : Icons.recycling_rounded,
                    onTap: () => ProductSearchScreenRoute(SearchFilter(
                      category: c.printableName(),
                      subCategory: c.printableName(),
                      condition: c.apiName,
                      isCondition: true,
                    )).push(context),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder(
              initialData: Provider.of<HomeViewModel>(context, listen: false)
                  .categoriesModel,
              future: _future,
              builder: (context, snapshot) {
                final categories = (snapshot.data?.data as List?)
                        ?.cast<CategoryData>() ??
                    <CategoryData>[];
                if (categories.isEmpty) {
                  return snapshot.connectionState == ConnectionState.waiting
                      ? const KuduLoader(message: "Loading categories…")
                      : const KuduIllustratedState(
                          illustration: AppUiImage.illoBag,
                          title: "No categories yet",
                          message: "Pull down on Home to refresh and try again.",
                        );
                }
                final active = categories.firstWhere(
                  (c) => c.id == _activeId,
                  orElse: () => categories.first,
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Category rail ──
                    Container(
                      width: 108,
                      margin: const EdgeInsets.only(left: 20, bottom: 20),
                      decoration: BoxDecoration(
                        color: KuduColors.surface,
                        borderRadius: KuduRadii.circular(KuduRadii.xl),
                        border: Border.all(color: KuduColors.borderSubtle),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: categories.length,
                        itemBuilder: (context, i) {
                          final c = categories[i];
                          final selected = c.id == active.id;
                          return _RailItem(
                            label: c.name ?? "",
                            image: c.image ?? "",
                            selected: selected,
                            onTap: () => setState(() => _activeId = c.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // ── Sub-categories ──
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _SubCategoryPane(
                          key: ValueKey(active.id),
                          category: active,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  const _RailItem({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: onTap,
      enableHaptics: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? KuduColors.primarySoft : Colors.transparent,
          borderRadius: KuduRadii.circular(KuduRadii.md),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? KuduColors.surface : KuduColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                KuduCategoryIcon.forName(label),
                size: 20,
                color: selected ? KuduColors.primary : KuduColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: KuduTypography.labelMedium.copyWith(
                fontSize: 11,
                color: selected ? KuduColors.primaryDark : KuduColors.textSecondary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubCategoryPane extends StatelessWidget {
  final CategoryData category;
  const _SubCategoryPane({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final subs = category.subCategories ?? [];
    return ListView(
      padding: const EdgeInsets.only(right: 20, bottom: 24),
      children: [
        KuduPressable(
          onTap: () => ProductSearchScreenRoute(SearchFilter(
            category: category.name,
            categoryId: category.id,
            isMainCategory: true,
          )).push(context),
          pressedScale: 0.98,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KuduColors.navy,
              borderRadius: KuduRadii.circular(KuduRadii.lg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KuduTypography.titleLarge
                            .copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Shop all",
                        style: KuduTypography.labelMedium
                            .copyWith(color: KuduColors.primaryLight),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded,
                    color: KuduColors.primaryLight, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (subs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              "No sub-categories yet — tap above to see everything.",
              style: KuduTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: subs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, i) {
              final sub = subs[i];
              return KuduPressable(
                onTap: () => ProductSearchScreenRoute(SearchFilter(
                  category: sub.name,
                  subCategory: sub.name,
                  isSubCategory: true,
                )).push(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: KuduColors.surface,
                    borderRadius: KuduRadii.circular(KuduRadii.lg),
                    border: Border.all(color: KuduColors.borderSubtle),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const [
                              KuduColors.pastelPeach,
                              KuduColors.pastelBlue,
                              KuduColors.pastelSage,
                              KuduColors.pastelRose,
                              KuduColors.pastelLavender,
                            ][i % 5],
                            borderRadius: KuduRadii.circular(KuduRadii.md),
                          ),
                          child: Icon(
                            KuduCategoryIcon.forName(
                                "${sub.name ?? ''} ${category.name ?? ''}"),
                            size: 30,
                            color: KuduColors.navy,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sub.name ?? "",
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: KuduTypography.labelMedium.copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
