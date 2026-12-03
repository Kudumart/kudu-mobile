part of '../screen.dart';

class _InformationContainer extends StatelessWidget {
  final List<DataItem> information;
  const _InformationContainer(this.information);

  @override
  Widget build(BuildContext context) {
    final List<_DataItemView> items = [];
    final lastItemIndex = information.length - 1;
    for (int i = 0; i < information.length; i++) {
      items.add(_DataItemView(
        information[i],
        showBottomBorder: i < lastItemIndex,
      ));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: KuduRadii.circular(KuduRadii.xl),
        color: KuduColors.surface,
        border: Border.all(color: KuduColors.borderSubtle),
      ),
      child: Column(
        children: items,
      ),
    );
  }
}

class _DataItemView extends StatelessWidget {
  final DataItem item;
  final bool showBottomBorder;
  const _DataItemView(this.item, {this.showBottomBorder = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
          border: showBottomBorder
              ? const Border(bottom: BorderSide(color: KuduColors.borderSubtle))
              : null),
      child: Row(
        children: [
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: KuduTypography.bodySmall),
              const SizedBox(height: 2),
              Text(
                item.value.isEmpty ? "—" : item.value,
                style: KuduTypography.titleMedium,
              ),
            ],
          )),
          if ((item.actionText ?? "").isNotEmpty)
            KuduBadge(label: item.actionText!, tone: KuduBadgeTone.primary)
        ],
      ),
    );
  }
}

class DataItem {
  final String value;
  final String name;
  final String? actionText;
  final Function()? onClickActionText;

  DataItem({
    required this.value,
    required this.name,
    this.actionText,
    this.onClickActionText,
  }) : assert((actionText == null && onClickActionText == null) ||
            (actionText != null && onClickActionText != null));
}
