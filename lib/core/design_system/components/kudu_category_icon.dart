import 'package:flutter/material.dart';

/// App-drawn icon for a marketplace category, chosen from keywords in its
/// name. Used instead of backend category images so every tile shares one
/// visual style.
abstract class KuduCategoryIcon {
  static const List<(List<String>, IconData)> _rules = [
    (['health', 'wellness', 'medic', 'pharm', 'safety'], Icons.health_and_safety_outlined),
    (['beauty', 'cosmetic', 'skin', 'hair', 'personal care'], Icons.face_retouching_natural_outlined),
    (['phone', 'tablet', 'mobile'], Icons.smartphone_rounded),
    (['computer', 'laptop', 'pc'], Icons.laptop_mac_rounded),
    (['electronic', 'tv', 'audio', 'camera', 'gadget'], Icons.devices_other_rounded),
    (['grocer', 'food', 'drink', 'beverage', 'supermarket'], Icons.local_grocery_store_outlined),
    (['fashion', 'cloth', 'apparel', 'wear', 'shoe', 'bag'], Icons.checkroom_rounded),
    (['jewel', 'watch', 'accessor'], Icons.watch_outlined),
    (['furniture', 'home', 'kitchen', 'living', 'decor', 'appliance'], Icons.chair_outlined),
    (['vehicle', 'car', 'auto', 'motor', 'bike'], Icons.directions_car_outlined),
    (['property', 'real estate', 'house', 'land', 'apartment', 'rent'], Icons.home_work_outlined),
    (['baby', 'kid', 'child', 'toy'], Icons.child_friendly_outlined),
    (['sport', 'fitness', 'gym', 'outdoor'], Icons.sports_soccer_outlined),
    (['game', 'gaming', 'console'], Icons.sports_esports_outlined),
    (['music', 'instrument'], Icons.music_note_outlined),
    (['book', 'stationer', 'education', 'office'], Icons.menu_book_outlined),
    (['pet', 'animal'], Icons.pets_outlined),
    (['agric', 'farm', 'garden', 'plant'], Icons.agriculture_outlined),
    (['tool', 'industrial', 'equipment', 'machine', 'hardware', 'building', 'construction'], Icons.handyman_outlined),
    (['job', 'service'], Icons.work_outline_rounded),
    (['art', 'craft', 'collect'], Icons.palette_outlined),
  ];

  static IconData forName(String? name) {
    final n = (name ?? '').toLowerCase();
    for (final (keys, icon) in _rules) {
      if (keys.any(n.contains)) return icon;
    }
    return Icons.category_outlined;
  }
}
