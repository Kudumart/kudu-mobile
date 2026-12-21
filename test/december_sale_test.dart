import 'package:flutter_test/flutter_test.dart';
import 'package:kudu/core/utils/december_sale.dart';
import 'package:kudu/models/home/products_list_model.dart';

ProductData _p(String id, String price, String discount, {num? quantity, String? auction}) =>
    ProductData.fromJson({
      'id': id,
      'price': price,
      'discount_price': discount,
      if (quantity != null) 'quantity': quantity,
      if (auction != null) 'auctionStatus': auction,
    });

void main() {
  test('sale runs for December in Lagos time', () {
    expect(isDecemberSale(DateTime.utc(2026, 12, 21, 12)), isTrue);
    expect(isDecemberSale(DateTime.utc(2026, 11, 30, 22, 59)), isFalse, reason: '23:59 WAT 30 Nov');
    expect(isDecemberSale(DateTime.utc(2026, 11, 30, 23)), isTrue, reason: '00:00 WAT 1 Dec');
    expect(isDecemberSale(DateTime.utc(2026, 12, 31, 22, 59, 59)), isTrue, reason: '23:59:59 WAT 31 Dec');
    expect(isDecemberSale(DateTime.utc(2026, 12, 31, 23)), isFalse, reason: '00:00 WAT 1 Jan');
  });

  test('sale ends at the last second of 31 Dec, Lagos time', () {
    expect(saleEndsAt(DateTime.utc(2026, 12, 21, 12)), DateTime.utc(2026, 12, 31, 22, 59, 59, 999));
    expect(saleTimeLeft(DateTime.utc(2026, 12, 30, 22, 59, 59, 999)), const Duration(days: 1));
    expect(saleTimeLeft(DateTime.utc(2027, 1, 2)), Duration.zero, reason: 'zero outside December');
  });

  test('only discounted, in-stock, non-auction products, biggest saving first', () {
    final products = [
      _p('a', '10000', '9000'),
      _p('b', '10000', '5000'),
      _p('c', '10000', '0'),
      _p('d', '10000', '12000'),
      _p('e', '10000', '2000', quantity: 0),
      _p('f', '20000', '15000'),
      _p('g', '10000', '1000', auction: 'active'),
    ];
    expect(decemberDeals(products).map((p) => p.id), ['b', 'f', 'a']);
    expect(discountPercent(products[1]), 50);
    expect(discountPercent(products[2]), 0);
    expect(biggestSaving(decemberDeals(products)), 50);
    expect(decemberDeals(null), isEmpty);
  });
}
