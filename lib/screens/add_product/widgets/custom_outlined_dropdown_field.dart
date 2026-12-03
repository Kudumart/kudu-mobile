part of '../screen.dart';

class _CustomOutlinedDropdownField extends StatefulWidget {
  final List<String> values;
  final Function(String?) onSelect;
  final Widget? hintText;
  final String label;
  const _CustomOutlinedDropdownField({
    required this.label,
    required this.values,
    required this.onSelect,
    this.hintText,
  });

  @override
  State<_CustomOutlinedDropdownField> createState() =>
      _CustomOutlinedDropdownFieldState();
}

class _CustomOutlinedDropdownFieldState
    extends State<_CustomOutlinedDropdownField> {
  String? _selectedValue;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: KuduColors.border),
    );
    return DropdownButtonFormField<String>(
      validator: (value) {
        return value == null ? "Field is Required" : null;
      },
      hint: widget.hintText,
      style: const TextStyle(
        color: KuduColors.ink,
        fontSize: 14,
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
          isDense: true,
          constraints: const BoxConstraints(minHeight: 53, maxHeight: 75),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          filled: false,
          labelText: widget.label,
          hintStyle: const TextStyle(fontSize: 14, color: AppUiColor.iconBlack),
          labelStyle: const TextStyle(color: KuduColors.muted, fontSize: 12),
          focusedBorder: border,
          enabledBorder: border,
          errorBorder: border,
          focusedErrorBorder: border,
          floatingLabelStyle:
              const TextStyle(color: KuduColors.muted, fontSize: 12)),
      value: _selectedValue,
      icon: const Icon(
        CupertinoIcons.chevron_down,
        size: 12,
        color: AppUiColor.iconBlack,
      ),
      onChanged: (String? newValue) {
        setState(() {
          _selectedValue = newValue;
          widget.onSelect(newValue);
        });
      },
      items: widget.values.map<DropdownMenuItem<String>>((String state) {
        return DropdownMenuItem<String>(
          value: state,
          child: Text(
            state,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
    );
  }
}
