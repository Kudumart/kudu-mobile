part of '../screen.dart';

class _CustomOutlinedDropdownField extends StatefulWidget {
  final List<String> values;
  final Function(String?) onSelect;
  final String label;
  final String? initialValue;
  final bool enabled;
  const _CustomOutlinedDropdownField(
      {required this.label,
      required this.values,
      required this.onSelect,
      this.initialValue,
      this.enabled = true});

  @override
  State<_CustomOutlinedDropdownField> createState() =>
      _CustomOutlinedDropdownFieldState();
}

class _CustomOutlinedDropdownFieldState
    extends State<_CustomOutlinedDropdownField> {
  String? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant _CustomOutlinedDropdownField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _selectedValue = widget.initialValue;
    }
  }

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
          hintText: "Tap to Select",
          hintStyle: const TextStyle(
              fontSize: 13,
              color: AppUiColor.iconBlack,
              fontWeight: FontWeight.w400),
          labelStyle: const TextStyle(color: KuduColors.muted, fontSize: 12),
          focusedBorder: border,
          enabledBorder: border,
          errorBorder: border,
          focusedErrorBorder: border,
          floatingLabelStyle:
              const TextStyle(color: KuduColors.muted, fontSize: 12)),
      initialValue: _selectedValue,
      icon: const Icon(
        CupertinoIcons.chevron_down,
        size: 12,
        color: AppUiColor.iconBlack,
      ),
      onChanged: widget.enabled
          ? (String? newValue) {
              setState(() {
                _selectedValue = newValue;
                widget.onSelect(newValue);
              });
            }
          : null,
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
