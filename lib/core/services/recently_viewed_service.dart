import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:kudu/core/services/utility_storage_service.dart';
import 'package:kudu/models/home/products_list_model.dart';

/// A product the user opened recently (kept on-device, newest first).
class RecentItem {
  final String id;
  final String name;
  final String image;
  final double price;
  final double? originalPrice;
  final String currency;

  const RecentItem({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.currency,
    this.originalPrice,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
        'price': price,
        'originalPrice': originalPrice,
        'currency': currency,
      };

  factory RecentItem.fromJson(Map<String, dynamic> j) => RecentItem(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        image: j['image']?.toString() ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        originalPrice: (j['originalPrice'] as num?)?.toDouble(),
        currency: j['currency']?.toString() ?? '₦',
      );
}

/// "Continue where you left off" store, mirroring the web's
/// recentlyViewed util. Listen to [items] to rebuild when it changes.
abstract class RecentlyViewedService {
  static const _key = 'recentlyViewedProducts';
  static const _max = 12;
  static final ValueNotifier<List<RecentItem>> items =
      ValueNotifier<List<RecentItem>>(_read());

  static List<RecentItem> _read() {
    try {
      final raw = StorageService().getString(_key);
      if (raw == null || raw.isEmpty) return [];
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((e) => RecentItem.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.id.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static void _write(List<RecentItem> list) {
    StorageService()
        .addString(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
    items.value = List.unmodifiable(list);
  }

  static void record(ProductData p) {
    final id = p.id ?? '';
    if (id.isEmpty || p.isAuction) return;
    final price = double.tryParse(p.price ?? '') ?? 0;
    final discount = double.tryParse(p.discountPrice ?? '') ?? 0;
    final hasDiscount = discount > 0 && discount < price;
    final image = p.imageUrl ??
        (p.additionalImages?.isNotEmpty == true
            ? p.additionalImages!.first.toString()
            : '');
    final entry = RecentItem(
      id: id,
      name: p.name ?? '',
      image: image,
      price: hasDiscount ? discount : price,
      originalPrice: hasDiscount ? price : null,
      currency: p.store?.currency?.symbol ?? '₦',
    );
    final list = [entry, ...items.value.where((e) => e.id != id)];
    _write(list.take(_max).toList());
  }

  static void clear() => _write([]);
}
