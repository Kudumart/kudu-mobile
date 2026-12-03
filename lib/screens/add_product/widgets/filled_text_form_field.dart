part of '../screen.dart';

class _CustomFilledTextFormField extends StatelessWidget {
  final String hint;
  final String? Function(String?)? validator;
  final Function(String?)? onSaved;
  const _CustomFilledTextFormField(
      {required this.hint, this.onSaved, this.validator, super.key});

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: AppUiColor.borderline),
          );
    return TextFormField(
        validator: validator,
        autovalidateMode: AutovalidateMode.onUnfocus,
        onSaved: onSaved,
        decoration: InputDecoration(
          constraints: const BoxConstraints(minHeight: 47, maxHeight: 67),
          hintText: hint,
          hintStyle: const TextStyle(
              fontSize: 14, color: KuduColors.muted, fontWeight: FontWeight.w500),
          filled: true,
          fillColor: AppUiColor.buttonFillGrey200,
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: KuduColors.info),
          ),
        ));
  }
}