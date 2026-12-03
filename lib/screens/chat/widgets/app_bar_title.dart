part of '../screen.dart';

class _AppBarTitle extends StatelessWidget {
  final String counterpartName;
  final String productName;
  final String? counterpartAvatarUrl;
  const _AppBarTitle(
      {required this.counterpartName,
      this.counterpartAvatarUrl,
      required this.productName});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: KuduColors.primarySoft,
          ),
          child: UserCircleAvatar(counterpartAvatarUrl ?? "",
              circleRadius: 19, imageSize: const Size(38, 38)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                counterpartName.isEmpty ? "Seller" : counterpartName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KuduTypography.titleLarge.copyWith(fontSize: 15),
              ),
              if (productName.isNotEmpty)
                Row(
                  children: [
                    const Icon(Icons.sell_outlined,
                        size: 12, color: KuduColors.primaryDark),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KuduTypography.labelMedium.copyWith(
                          fontSize: 11.5,
                          color: KuduColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
