part of '../screen.dart';

class _AuctionByCategoriesHeader extends StatefulWidget {
  const _AuctionByCategoriesHeader();

  @override
  State<_AuctionByCategoriesHeader> createState() =>
      _AuctionByCategoriesHeaderState();
}

class _AuctionByCategoriesHeaderState
    extends State<_AuctionByCategoriesHeader> {
  int _active = 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _UsageCategory(
              name: "Popular",
              isActive: _active == 0,
              onPressed: () => _setActiveIndex(0),
            ),
            const SizedBox(width: 8),
            _UsageCategory(
                name: "Live Auctions",
                isActive: _active == 1,
                onPressed: () => _setActiveIndex(1)),
            const SizedBox(width: 5),
            _UsageCategory(
                name: "Upcoming Auctions",
                isActive: _active == 2,
                onPressed: () => _setActiveIndex(2)),
            const SizedBox(width: 5),
            _UsageCategory(
                name: "Today's Selection",
                isActive: _active == 3,
                onPressed: () => _setActiveIndex(3)),
          ],
        ),
      ),
    );
  }

  _setActiveIndex(int index) {
    setState(() => _active = index);
  }
}

class _UsageCategory extends StatelessWidget {
  final String name;
  final bool isActive;
  final Function() onPressed;
  const _UsageCategory(
      {required this.name, required this.onPressed, required this.isActive});

  @override
  Widget build(BuildContext context) {
    const constraints =
        BoxConstraints(minWidth: 66, maxHeight: 33, minHeight: 32.9);
    if (isActive) {
      return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          alignment: Alignment.center,
          constraints: constraints,
          decoration: BoxDecoration(
              color: AppUiColor.primary,
              borderRadius: BorderRadius.circular(5)),
          child: Text(name,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.white)));
    }
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        constraints: constraints,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppUiColor.borderline),
            borderRadius: KuduRadii.circular(KuduRadii.lg)),
        child: Text(
          name,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: KuduColors.muted),
        ),
      ),
    );
  }
}
