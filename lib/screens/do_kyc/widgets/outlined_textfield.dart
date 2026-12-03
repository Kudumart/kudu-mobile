part of '../screen.dart';

class _CustomOutlinedTextField extends StatelessWidget {
  final String label;
  final String hint;
  final String? Function(String?) validator;
  final int? maxLines;
  final TextEditingController controller;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;

  const _CustomOutlinedTextField({
    required this.label,
    required this.validator,
    required this.hint,
    this.maxLines,
    required this.controller,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.inputFormatters,
    this.prefixText,
  });

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6.0),
      borderSide: const BorderSide(color: KuduColors.border),
    );
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUnfocus,
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        constraints: BoxConstraints(
            minHeight: 58, maxHeight: maxLines == null ? 75 : 130),
        labelText: label,
        labelStyle: const TextStyle(
          color: KuduColors.muted,
          fontSize: 12,
        ),
        hintText: hint,
        prefixText: prefixText,
        hintStyle: const TextStyle(
            fontSize: 13,
            color: AppUiColor.iconBlack,
            fontWeight: FontWeight.w400),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelStyle: const TextStyle(color: KuduColors.muted, fontSize: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      ),
      style: const TextStyle(
          color: AppUiColor.iconBlack,
          fontSize: 14,
          fontWeight: FontWeight.w500),
    );
  }
}
