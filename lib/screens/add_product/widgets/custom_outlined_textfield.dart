part of '../screen.dart';

class CustomOutlinedTextField extends StatelessWidget {
  final String label;
  final String hint;
  final Function(String?)? onSaved;
  final Function()? onTap;
  final bool? readOnly;
  final String? Function(String?)? validator;
  final int? maxLines;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? helperText;

  const CustomOutlinedTextField({super.key,
    required this.label,
    this.validator,
    required this.hint,
    this.maxLines,
    this.onSaved,
    required this.controller, this.onTap, this.readOnly,
    this.keyboardType,
    this.helperText,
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
      onSaved: onSaved,
      maxLines: maxLines,
      onTap: () {
        if (onTap != null) {
          onTap!();
        }
      },
      readOnly: readOnly ?? false,
      keyboardType: keyboardType ?? TextInputType.text,
      decoration: InputDecoration(
        constraints: BoxConstraints(
            minHeight: 58, maxHeight: maxLines == null ? 85 : 150),
        labelText: label,
        labelStyle: const TextStyle(
          color: KuduColors.muted,
          fontSize: 12,
        ),
        hintText: hint,
        helperText: helperText,
        helperMaxLines: 2,
        helperStyle: const TextStyle(color: KuduColors.muted, fontSize: 11),
        hintStyle: const TextStyle(fontSize: 14, color: AppUiColor.iconBlack),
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
