// December Sales: trending products with a slashed price (discountPrice below
// price) are shown and tagged as December deals for the whole of December,
// Lagos time (WAT, UTC+1). Everything switches itself off on 1 January.
// Same rules as the website (Kudumart_next/src/utils/decemberSale.js).

import '../../models/home/products_list_model.dart';

const Duration _wat = Duration(hours: 1);

DateTime _inLagos(DateTime now) => now.toUtc().add(_wat);

/// True from 1 Dec 00:00 to 31 Dec 23:59:59 Lagos time.
bool isDecemberSale([DateTime? now]) => _inLagos(now ?? DateTime.now()).month == 12;

/// 31 Dec 23:59:59.999 Lagos time of the current sale year (as UTC).
DateTime saleEndsAt([DateTime? now]) {
  final lagos = _inLagos(now ?? DateTime.now());
  return DateTime.utc(lagos.year, 12, 31, 23, 59, 59, 999).subtract(_wat);
}

/// Time until the sale ends; zero outside December.
Duration saleTimeLeft([DateTime? now]) {
  final at = now ?? DateTime.now();
  if (!isDecemberSale(at)) return Duration.zero;
  final left = saleEndsAt(at).difference(at.toUtc());
  return left.isNegative ? Duration.zero : left;
}

/// Percent off, rounded; 0 when the product isn't discounted.
int discountPercent(ProductData p) {
  final price = double.tryParse(p.price ?? '') ?? 0;
  final discount = double.tryParse(p.discountPrice ?? '') ?? 0;
  if (price <= 0 || discount <= 0 || discount >= price) return 0;
  return ((price - discount) / price * 100).round();
}

/// Discounted, in-stock, non-auction products, biggest saving first.
List<ProductData> decemberDeals(Iterable<ProductData>? products) {
  final deals = (products ?? const <ProductData>[])
      .where((p) => !p.isAuction && !p.isSoldOut && discountPercent(p) > 0)
      .toList()
    ..sort((a, b) => discountPercent(b).compareTo(discountPercent(a)));
  return deals;
}

/// Largest percent off among the deals, for "Up to N% off".
int biggestSaving(Iterable<ProductData> deals) =>
    deals.fold(0, (max, p) => discountPercent(p) > max ? discountPercent(p) : max);
