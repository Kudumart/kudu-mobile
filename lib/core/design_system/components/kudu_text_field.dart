import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/kudu_colors.dart';
import '../tokens/kudu_spacing.dart';
import '../tokens/kudu_typography.dart';
import 'kudu_pressable.dart';

/// Unified, editable text input field for KuduMart Mobile.
/// Uses a clean soft-grey pill style with optional split password eye cap.
class KuduTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isPassword;
  final bool readOnly;
  final int maxLines;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  const KuduTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.isPassword = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.inputFormatters,
    this.onChanged,
    this.onTap,
    this.borderRadius,
  });

  @override
  State<KuduTextField> createState() => _KuduTextFieldState();
}

class _KuduTextFieldState extends State<KuduTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ??
        KuduRadii.circular(widget.maxLines > 1 ? KuduRadii.lg : KuduRadii.xxl);

    // Split pill password field: rounded left input + crisp 3px gap + rounded right eye cap
    if (widget.isPassword) {
      const leftRadius = BorderRadius.horizontal(
        left: Radius.circular(KuduRadii.xxl),
        right: Radius.circular(4),
      );
      const rightRadius = BorderRadius.horizontal(
        left: Radius.circular(4),
        right: Radius.circular(KuduRadii.xxl),
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: KuduTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: KuduColors.ink,
              ),
            ),
            const SizedBox(height: KuduSpacing.sm),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildField(
                  borderRadius: leftRadius,
                  obscureText: _obscure,
                ),
              ),
              const SizedBox(width: 3),
              KuduPressable(
                onTap: () => setState(() => _obscure = !_obscure),
                pressedScale: 0.94,
                child: Container(
                  width: 56,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: KuduColors.surfaceMuted,
                    borderRadius: rightRadius,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: KuduColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: KuduTypography.labelMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: KuduColors.ink,
            ),
          ),
          const SizedBox(height: KuduSpacing.sm),
        ],
        _buildField(borderRadius: radius, obscureText: false),
      ],
    );
  }

  Widget _buildField({
    required BorderRadius borderRadius,
    required bool obscureText,
  }) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: obscureText,
      readOnly: widget.readOnly,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      style: KuduTypography.bodyLarge.copyWith(
        color: KuduColors.ink,
        fontSize: 14.5,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        helperText: widget.helperText,
        helperStyle: KuduTypography.bodySmall,
        hintStyle: KuduTypography.bodyMedium.copyWith(
          color: KuduColors.muted,
          fontSize: 14.5,
        ),
        filled: true,
        fillColor: KuduColors.surfaceMuted,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.isPassword ? null : widget.suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: KuduColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: KuduColors.danger, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: KuduColors.danger, width: 1.5),
        ),
      ),
    );
  }
}

/// Side-by-side split pill inputs (e.g. First Name | Last Name) separated by a crisp 3px gap.
class KuduSplitPillRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const KuduSplitPillRow({
    super.key,
    required this.left,
    required this.right,
  });

  static const BorderRadius leftRadius = BorderRadius.horizontal(
    left: Radius.circular(KuduRadii.xxl),
    right: Radius.circular(4),
  );

  static const BorderRadius rightRadius = BorderRadius.horizontal(
    left: Radius.circular(4),
    right: Radius.circular(KuduRadii.xxl),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 3),
        Expanded(child: right),
      ],
    );
  }
}
