part of '../screen.dart';

class _ReviewsSection extends StatelessWidget {
  final List<ReviewData> reviews;
  const _ReviewsSection({required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Customer Reviews",
              style: KuduTypography.titleLarge,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: KuduColors.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                "${reviews.length}",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: KuduColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reviews.length,
          separatorBuilder: (_, __) => const Divider(height: 22),
          itemBuilder: (_, index) {
            final review = reviews[index];
            final reviewerName =
                "${review.user?.firstName ?? ""} ${review.user?.lastName ?? ""}"
                    .trim();
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage(
                  imgUrl: "",
                  fit: BoxFit.cover,
                  borderColor: KuduColors.border,
                  radius: 360,
                  height: 36,
                  width: 36,
                  usePlaceHolder: true,
                  useTextPlaceholder: true,
                  placeHolderColor: KuduColors.surfaceMuted,
                  contactName: reviewerName.isEmpty ? "?" : reviewerName,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              reviewerName.isEmpty ? "Verified Buyer" : reviewerName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: KuduColors.ink,
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(5, (i) {
                              return Icon(
                                Icons.star_rounded,
                                color: i + 1 <= (review.rating ?? 0)
                                    ? const Color(0xFFF59E0B)
                                    : KuduColors.border,
                                size: 15,
                              );
                            }),
                          ),
                        ],
                      ),
                      if ((review.comment ?? "").trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          review.comment ?? "",
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: KuduColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
