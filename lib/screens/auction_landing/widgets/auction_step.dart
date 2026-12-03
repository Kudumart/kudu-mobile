part of '../screen.dart';

class _AuctionStep extends StatelessWidget {
  final int number;
  final IconData icon;
  final String name;
  final String explanation;
  const _AuctionStep({
    required this.number,
    required this.icon,
    required this.name,
    required this.explanation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: KuduColors.primarySoft,
                  borderRadius: KuduRadii.circular(14),
                ),
                child: Icon(icon, color: KuduColors.primary, size: 22),
              ),
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: KuduColors.navy,
                    shape: BoxShape.circle,
                    border: Border.all(color: KuduColors.surface, width: 2),
                  ),
                  child: Text(
                    "$number",
                    style: KuduTypography.labelMedium.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: KuduTypography.titleMedium),
                const SizedBox(height: 2),
                Text(explanation, style: KuduTypography.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
