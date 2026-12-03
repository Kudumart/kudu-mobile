part of '../screen.dart';

class _DoBView extends StatefulWidget {
  final String? date;
  final Function(String)? onDateSelected;

  const _DoBView(this.date, {this.onDateSelected});

  @override
  State<_DoBView> createState() => _DoBViewState();
}

class _DoBViewState extends State<_DoBView> {
  String? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.date;
  }

  @override
  void didUpdateWidget(covariant _DoBView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) selectedDate = widget.date;
  }

  Future<void> _showDatePicker(BuildContext context) async {
    final current = _parseDob(selectedDate);
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current != null && current.isBefore(now)
          ? current
          : DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: "Date of birth",
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: KuduColors.primary,
            onPrimary: Colors.white,
            onSurface: KuduColors.ink,
            surface: KuduColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => selectedDate = picked.toIso8601String());
      widget.onDateSelected?.call(selectedDate!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dob = _parseDob(selectedDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Date of birth",
          style: KuduTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: KuduColors.ink,
          ),
        ),
        const SizedBox(height: KuduSpacing.sm),
        KuduPressable(
          onTap: () => _showDatePicker(context),
          pressedScale: 0.98,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: KuduColors.surfaceMuted,
              borderRadius: KuduRadii.circular(KuduRadii.xxl),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    dob == null
                        ? "Select your date of birth"
                        : DateFormat('d MMMM yyyy').format(dob),
                    style: KuduTypography.bodyLarge.copyWith(
                      fontSize: 14.5,
                      color: dob == null ? KuduColors.muted : KuduColors.ink,
                    ),
                  ),
                ),
                const Icon(Icons.calendar_month_outlined,
                    size: 20, color: KuduColors.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
