part of '../../../screen.dart';

class _StoreName extends StatefulWidget {
  final String storeID;
  final Store? store;
  const _StoreName(this.storeID,{this.store, Key? key}) : super(key: key);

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
          return RichText(
              text: TextSpan(
                  text: "Vendor: ",
                  style: const TextStyle(fontSize: 12, color: KuduColors.ink),
                  children: [
                    TextSpan(
                        text: widget.store?.name ?? "Unavailable",
                        style: const TextStyle(
                            fontSize: 12, color: AppUiColor.primary))
                  ]));
        }
        return FutureBuilder(
            future: _fetchStoreNameFuture,
            builder: (_, snapshot) {
              if (snapshot.hasError) {
                log("Error: failed to fetch store name: ${snapshot.error.toString()}");
                return const SizedBox.shrink();
              }

              if (snapshot.hasData) {
                return RichText(
                    text: TextSpan(
                        text: "Vendor: ",
                        style: const TextStyle(fontSize: 12, color: KuduColors.ink),
                        children: [
                      TextSpan(
                          text: snapshot.data!,
                          style: const TextStyle(
                              fontSize: 12, color: AppUiColor.primary))
                    ]));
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
