part of '../../../screen.dart';

class _StoreName extends StatefulWidget {
  final String storeID;
  final Store? store;
  const _StoreName(this.storeID, {this.store, super.key});

  @override
  State<_StoreName> createState() => _StoreNameState();
}

class _StoreNameState extends State<_StoreName> {
  late final Future<String> _fetchStoreNameFuture;

  @override
  void initState() {
    super.initState();
    _fetchStoreNameFuture = _fetchStoreName();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        if(widget.store != null){
          return Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(CupertinoIcons.person_fill,
                  color: KuduColors.ink, size: 22),
              const SizedBox(width: 5),
              Expanded(
                child: Text(widget.store?.name ?? "Unavailable",
                    style: const TextStyle(
                        fontSize: 14, color: AppUiColor.textBlue),maxLines: 1,overflow: TextOverflow.ellipsis),
              )
            ],
          );
        }
        return FutureBuilder(
            future: _fetchStoreNameFuture,
            builder: (_, snapshot) {
              if (snapshot.hasError) {
                log("Error: failed to fetch store name: ${snapshot.error.toString()}");
                return const SizedBox.shrink();
              }

              if (snapshot.hasData) {
                return Row(
                  children: [
                    const Icon(CupertinoIcons.person_fill,
                        color: KuduColors.ink, size: 22),
                    const SizedBox(width: 5),
                    Text(snapshot.data!,
                        style: const TextStyle(
                            fontSize: 14, color: AppUiColor.textBlue))
                  ],
                );
              }

              return Shimmer.fromColors(
                baseColor: KuduColors.border,
                highlightColor: KuduColors.surfaceMuted,
                child: Container(
                  height: 20,
                  width: 100,
                  decoration: BoxDecoration(
                    color: KuduColors.border,
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                ),
              );
            });
      }
    );
  }

  Future<String> _fetchStoreName() {
    return Future.delayed(const Duration(seconds: 2)).then((_) => "Unavailable");
  }
}
