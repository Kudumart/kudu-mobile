part of '../screen.dart';

class _ProductConditions extends StatelessWidget {
  const _ProductConditions({this.active = -1, this.onSelected});
  final int active;
  final Function(int)? onSelected;

  @override
  Widget build(BuildContext context) {
    const status = ProductCondition.values;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < status.length; i++) ...[
            KuduChip(
              label: status[i].printableName(),
              selected: active == i,
              onTap: () => onSelected?.call(i),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
