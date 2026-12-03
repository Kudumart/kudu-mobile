part of '../screen.dart';

class _ImagesPreview extends StatelessWidget {
  final List<String>? imagesUrl;
  final ProductCondition? condition;
  final bool isVerified;

  const _ImagesPreview(
    this.imagesUrl, {
    this.condition,
    this.isVerified = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 365,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: KuduColors.surfaceMuted,
            child: CarouselAppImage(
              imgUrls: imagesUrl ?? [],
              height: double.infinity,
              width: double.infinity,
              radius: 0,
              containerHeight: double.infinity,
              containerWidth: double.infinity,
              fit: BoxFit.cover,
              backgroundColor: KuduColors.surfaceMuted,
            ),
          ),

          // Soft top & bottom gradient scrims so floating pills & badges stay crisp
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 110,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.32),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 90,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Photo counter pill (sits cleanly above the overlapping white sheet)
          Positioned(
            left: 16,
            bottom: 34,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: KuduColors.navy.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_library_outlined,
                      size: 13, color: Colors.white),
                  const SizedBox(width: 5),
                  Text(
                    "${imagesUrl?.length ?? 0} photos",
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Condition & Verified pills at bottom-right
          Positioned(
            right: 16,
            bottom: 34,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (condition != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      condition == ProductCondition.brandNew
                          ? "Brand New"
                          : "Pre-owned",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: KuduColors.navy,
                      ),
                    ),
                  ),
                if (isVerified) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: KuduColors.navy.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 13,
                          color: KuduColors.primaryLight,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "Verified",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
