part of '../screen.dart';

class _FormFields extends StatefulWidget {
  final UserData userProfile;
  const _FormFields(this.userProfile);

  @override
  State<_FormFields> createState() => _FormFieldsState();
}

class _FormFieldsState extends State<_FormFields> {
  late UserData _userProfile;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  String _selectedCountry = '';
  String _selectedState = '';
  String _selectedCity = '';
  String? _selectedDate;
  String _selectedGender = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _userProfile = widget.userProfile;

    if (_userProfile != null) {
      _firstNameController.text = _userProfile.firstName!;
      _lastNameController.text = _userProfile.lastName!;
      _emailController.text = _userProfile.email!;
      _phoneNumberController.text = _userProfile.phoneNumber!;
      _selectedDate = _parseDob(_userProfile.dateOfBirth)?.toIso8601String();
      _selectedGender = _userProfile.gender ?? '';
    }
    if (_userProfile.location != null) {
      try {
        var location = _userProfile.location;
        _selectedCountry = location?.country ?? '';
        _selectedState = location?.state ?? '';
        _selectedCity = location?.city ?? '';
      } catch (e) {
        print('Error parsing location: $e');
      }
      print(_selectedCountry);
    }
  }

  void _handleDateSelection(String date) {
    setState(() => _selectedDate = date);
  }

  /// API/web format for dateOfBirth.
  String? _apiDate(String? iso) {
    final d = _parseDob(iso);
    return d == null ? null : DateFormat('yyyy-MM-dd').format(d);
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await Provider.of<ProfileViewModel>(context, listen: false).updateProfile(
        context: context,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        dateOfBirth: _apiDate(_selectedDate) ?? '',
        gender: _selectedGender,
        country: _selectedCountry,
        state: _selectedState,
        city: _selectedCity,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionLabel("Personal details"),
          KuduCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: KuduTextField(
                        label: "First name",
                        hint: "John",
                        controller: _firstNameController,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? "Required"
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KuduTextField(
                        label: "Last name",
                        hint: "Doe",
                        controller: _lastNameController,
                        textInputAction: TextInputAction.done,
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? "Required"
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _DoBView(_selectedDate, onDateSelected: _handleDateSelection),
                const SizedBox(height: 16),
                Text(
                  "Gender",
                  style: KuduTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: KuduColors.ink,
                  ),
                ),
                const SizedBox(height: KuduSpacing.sm),
                _GenderSelector(
                  selectedGender: _selectedGender,
                  onChanged: (value) => setState(() => _selectedGender = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel("Location"),
          _StyledLocationPicker(
            selectedCountry: _selectedCountry,
            selectedState: _selectedState,
            selectedCity: _selectedCity,
            onCountryChanged: (value) =>
                setState(() => _selectedCountry = value),
            onStateChanged: (value) => setState(() => _selectedState = value),
            onCityChanged: (value) => setState(() => _selectedCity = value),
          ),
          const SizedBox(height: 18),
          KuduButton(
            label: "Save changes",
            leadingIcon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: 28),
          const _SectionLabel("Sign-in & contact"),
          KuduMenuGroup(
            children: [
              KuduMenuTile(
                icon: Icons.mail_outline_rounded,
                title: "Email address",
                subtitle: _emailController.text.isEmpty
                    ? "Not set"
                    : _emailController.text,
                trailing: Text(
                  "Change",
                  style: KuduTypography.labelMedium.copyWith(
                    color: KuduColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => const NewEmailScreenRoute().push(context),
              ),
              KuduMenuTile(
                icon: Icons.phone_outlined,
                title: "Phone number",
                subtitle: (_userProfile.phoneNumber ?? '').isEmpty
                    ? "Not set"
                    : _userProfile.phoneNumber!,
                trailing: Text(
                  "Change",
                  style: KuduTypography.labelMedium.copyWith(
                    color: KuduColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => const NewPhoneNumberRoute().push(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10),
        child: Text(
          text.toUpperCase(),
          style: KuduTypography.eyebrow
              .copyWith(color: KuduColors.muted, fontSize: 10.5),
        ),
      );
}

/// Accepts ISO (yyyy-MM-dd…), dd-MM-yyyy (older app saves) or an epoch in ms.
DateTime? _parseDob(dynamic raw) {
  if (raw == null) return null;
  final str = raw.toString().trim();
  if (str.isEmpty || str == 'null') return null;
  final iso = DateTime.tryParse(str);
  if (iso != null) return iso;
  final asInt = int.tryParse(str);
  if (asInt != null) {
    return DateTime.fromMillisecondsSinceEpoch(
        str.length <= 10 ? asInt * 1000 : asInt);
  }
  try {
    return DateFormat('dd-MM-yyyy').parseStrict(str);
  } catch (_) {
    return null;
  }
}

class _StyledLocationPicker extends StatelessWidget {
  final String selectedCountry;
  final String selectedState;
  final String selectedCity;
  final Function(String) onCountryChanged;
  final Function(String) onStateChanged;
  final Function(String) onCityChanged;

  const _StyledLocationPicker({
    required this.selectedCountry,
    required this.selectedState,
    required this.selectedCity,
    required this.onCountryChanged,
    required this.onStateChanged,
    required this.onCityChanged,
  });

  void _openList(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String selected,
    required ValueChanged<String> onSelected,
  }) {
    KuduModal.showSheet(
      context: context,
      title: title,
      child: _LocationPickerDialog(
        title: title,
        items: items,
        selectedItem: selected,
        searchHint: "Search ${title.toLowerCase().replaceFirst('select ', '')}",
        onSelected: (v) {
          onSelected(v);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KuduMenuGroup(
      children: [
        KuduMenuTile(
          icon: Icons.public_rounded,
          title: "Country",
          subtitle: selectedCountry.isEmpty ? "Select country" : selectedCountry,
          onTap: () {
            showCountryPicker(
              context: context,
              showPhoneCode: false,
              countryListTheme: CountryListThemeData(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(KuduRadii.xxl)),
                bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.75,
                textStyle: KuduTypography.bodyLarge
                    .copyWith(color: KuduColors.ink, fontSize: 14.5),
                inputDecoration: InputDecoration(
                  hintText: 'Search country',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: KuduColors.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: KuduRadii.circular(KuduRadii.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              onSelect: (country) {
                onCountryChanged(country.name);
                onStateChanged('');
                onCityChanged('');
              },
            );
          },
        ),
        KuduMenuTile(
          icon: Icons.map_outlined,
          title: "State",
          subtitle: selectedState.isEmpty ? "Select state" : selectedState,
          onTap: () {
            if (selectedCountry.isEmpty) {
              KuduToast.show(context, 'Select a country first',
                  type: KuduToastType.warning);
              return;
            }
            _openList(
              context,
              title: "Select state",
              items: statesByCountry[selectedCountry] ?? [],
              selected: selectedState,
              onSelected: (v) {
                onStateChanged(v);
                onCityChanged('');
              },
            );
          },
        ),
        KuduMenuTile(
          icon: Icons.location_city_outlined,
          title: "City",
          subtitle: selectedCity.isEmpty ? "Select city" : selectedCity,
          onTap: () {
            if (selectedState.isEmpty) {
              KuduToast.show(context, 'Select a state first',
                  type: KuduToastType.warning);
              return;
            }
            _openList(
              context,
              title: "Select city",
              items: citiesByState[selectedState]?['cities'] ?? [],
              selected: selectedCity,
              onSelected: onCityChanged,
            );
          },
        ),
      ],
    );
  }
}

class _LocationPickerDialog extends StatefulWidget {
  final String title;
  final List<String> items;
  final String selectedItem;
  final Function(String) onSelected;
  final String searchHint;

  const _LocationPickerDialog({
    required this.title,
    required this.items,
    required this.selectedItem,
    required this.onSelected,
    required this.searchHint,
  });

  @override
  State<_LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<_LocationPickerDialog> {
  late TextEditingController _searchController;
  late List<String> _filteredItems;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredItems = widget.items;
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KuduSearchField(
          controller: _searchController,
          hint: widget.searchHint,
          onChanged: _filterItems,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.5,
          ),
          child: _filteredItems.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text("No matches", style: KuduTypography.bodySmall),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = _filteredItems[index];
                    final selected = item == widget.selectedItem;
                    return InkWell(
                      onTap: () => widget.onSelected(item),
                      borderRadius: KuduRadii.circular(KuduRadii.md),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 13),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: KuduTypography.titleMedium.copyWith(
                                  color: selected
                                      ? KuduColors.primaryDark
                                      : KuduColors.ink,
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check_rounded,
                                  size: 20, color: KuduColors.primary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _GenderSelector extends StatelessWidget {
  final String selectedGender;
  final Function(String) onChanged;

  const _GenderSelector({
    required this.selectedGender,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final g in const ['Male', 'Female', 'Other'])
          KuduChip(
            label: g,
            selected: selectedGender == g,
            icon: switch (g) {
              'Male' => Icons.male_rounded,
              'Female' => Icons.female_rounded,
              _ => Icons.person_outline_rounded,
            },
            onTap: () => onChanged(g),
          ),
      ],
    );
  }
}
