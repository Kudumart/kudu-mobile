import 'package:flutter/cupertino.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:kudu/core/colors.dart';
import 'package:kudu/models/currency_model.dart';

class CustomCurrencyDropdownField extends StatefulWidget {
  final List<CurrencyData> values;
  final Widget? hint;
  final Function(CurrencyData?) onSelect;
  final String label;

  const CustomCurrencyDropdownField({
    required this.label,
    required this.values,
    required this.onSelect,
    this.hint,
  });

  @override
  State<CustomCurrencyDropdownField> createState() =>
      _CustomCurrencyDropdownFieldState();
}

class _CustomCurrencyDropdownFieldState
    extends State<CustomCurrencyDropdownField> {
  CurrencyData? _selectedValue;

  @override
  void initState() {
    super.initState();
    // _selectedValue = widget.initialValue;
  }

  // @override
  // void didUpdateWidget(CustomCurrencyDropdownField oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //   if (widget.initialValue != oldWidget.initialValue) {
  //     setState(() {
  //       _selectedValue = widget.initialValue;
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: KuduColors.border),
    );

    return DropdownButtonFormField<CurrencyData>(
      value: _selectedValue,
      hint: widget.hint,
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
          hintStyle: const TextStyle(fontSize: 14, color: AppUiColor.iconBlack),
          labelStyle: const TextStyle(color: KuduColors.muted, fontSize: 12),
          focusedBorder: border,
          enabledBorder: border,
          errorBorder: border,
          focusedErrorBorder: border,
          floatingLabelStyle:
              const TextStyle(color: KuduColors.muted, fontSize: 12)),
      icon: const Icon(
        CupertinoIcons.chevron_down,
        size: 12,
        color: AppUiColor.iconBlack,
      ),
      onChanged: (CurrencyData? newValue) {
        setState(() {
          _selectedValue = newValue;
          widget.onSelect(newValue);
        });
      },
      items: widget.values
          .map<DropdownMenuItem<CurrencyData>>((CurrencyData currency) {
        return DropdownMenuItem<CurrencyData>(
          value: currency,
          child: Text(
            '${currency.name} ${currency.symbol}',
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
    );
  }
}
