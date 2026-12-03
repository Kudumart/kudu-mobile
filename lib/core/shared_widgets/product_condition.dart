import 'package:flutter/material.dart';
import 'package:kudu/models/enums_and_extensions.dart';

/// Condition pill on product images. Each condition has its own calm colour
/// (no red — red reads as a warning, not a condition).
class ProductConditionBanner extends StatelessWidget {
  final ProductCondition status;
  const ProductConditionBanner(this.status, {super.key});

  // (background, border, text)
  static (Color, Color, Color) paletteFor(ProductCondition status) =>
      switch (status) {
        // Green — new
        ProductCondition.brandNew => (
            const Color(0xFFDCFCE7),
            const Color(0xFF86EFAC),
            const Color(0xFF15803D),
          ),
        // Blue — restored / serviced
        ProductCondition.refurbished => (
            const Color(0xFFDBEAFE),
            const Color(0xFF93C5FD),
            const Color(0xFF1D4ED8),
          ),
        // Warm amber — pre-owned
        ProductCondition.fairlyused || ProductCondition.fairlyforeign => (
            const Color(0xFFFEF3C7),
            const Color(0xFFFCD34D),
            const Color(0xFF92400E),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = paletteFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        status.printableName(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
