import 'dart:async';
import 'package:country_state_city/utils/city_utils.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:country_state_city/utils/state_utils.dart';
import 'package:dart_countries/dart_countries.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kudu/models/home/location_model.dart';
import 'package:provider/provider.dart';

import '../../providers/home_provider.dart';

class CreateShippingAddress extends StatefulWidget {
  const CreateShippingAddress({super.key});

  @override
  State<CreateShippingAddress> createState() => _CreateShippingAddressState();
}

class _CreateShippingAddressState extends State<CreateShippingAddress> {
  var formKey = GlobalKey<FormState>();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final countryController = TextEditingController();

  final List<String> availableStates = ["Ontario", "Abuja", "New York"];
  // Cities from the same dataset the vendor delivery zones use, so a customer's
  // city matches a vendor's city-level delivery zone exactly.
  List<String> availableCities = [];
  final Map<String, String> _stateCodes = {};
  String _countryIso = '';

  Future<void> _loadCities() async {
    if (mounted) setState(() => _loadingCities = true);
    try {
      await _loadCitiesInner();
    } finally {
      if (mounted) setState(() => _loadingCities = false);
    }
  }

  Future<void> _loadCitiesInner() async {
    final code = _stateCodes[stateController.text.trim()];
    if (_countryIso.isEmpty || code == null) {
      if (mounted) setState(() => availableCities = []);
      return;
    }
    final cities = await getStateCities(_countryIso, code);
    if (!mounted) return;
    setState(() {
      availableCities = cities.map((c) => c.name).toList();
      final matchingCity = availableCities.firstWhere(
        (c) => c.trim().toLowerCase() == cityController.text.trim().toLowerCase(),
        orElse: () => '',
      );
      if (matchingCity.isNotEmpty) {
        cityController.text = matchingCity;
      } else if (!availableCities.contains(cityController.text.trim())) {
        cityController.text = '';
      }
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<HomeViewModel>(context, listen: false);
      final loc = provider.userData?.location;

      if (loc != null) {
        addressController.text = loc.address ?? "";

        // Country: match user's country or default to Nigeria
        if (loc.country != null && loc.country!.trim().isNotEmpty) {
          final matchedCountry = countries.firstWhere(
            (c) => c.name.trim().toLowerCase() == loc.country!.trim().toLowerCase(),
            orElse: () => countries.firstWhere(
              (c) => c.name.trim().toLowerCase() == 'nigeria',
              orElse: () => countries[0],
            ),
          );
          countryController.text = matchedCountry.name;
        } else {
          final nigeria = countries.firstWhere(
            (c) => c.name.trim().toLowerCase() == 'nigeria',
            orElse: () => countries[0],
          );
          countryController.text = nigeria.name;
        }

        if (loc.state != null && loc.state!.trim().isNotEmpty) {
          stateController.text = loc.state!.trim();
        }
        if (loc.city != null && loc.city!.trim().isNotEmpty) {
          cityController.text = loc.city!.trim();
        }
      } else {
        final nigeria = countries.firstWhere(
          (c) => c.name.trim().toLowerCase() == 'nigeria',
          orElse: () => countries[0],
        );
        countryController.text = nigeria.name;
      }

      if (mounted) setState(() {}); // show prefilled values immediately
      await _afterTransition();
      if (mounted) await getAllStates();
    });
  }

  bool _loadingStates = true;
  bool _loadingCities = false;

  /// Parsing the bundled states/cities data is heavy; doing it while the
  /// page slides in caused visible jank. Wait for the route to settle first.
  Future<void> _afterTransition() async {
    final anim = ModalRoute.of(context)?.animation;
    if (anim == null || anim.status == AnimationStatus.completed) return;
    final done = Completer<void>();
    void listener(AnimationStatus status) {
      if (status == AnimationStatus.completed && !done.isCompleted) {
        done.complete();
      }
    }
    anim.addStatusListener(listener);
    await done.future
        .timeout(const Duration(milliseconds: 900), onTimeout: () {});
    anim.removeStatusListener(listener);
  }

  Future<void> getAllStates() async {
    if (mounted) setState(() => _loadingStates = true);
    String? isoCode;
    if (countryController.text.isNotEmpty) {
      try {
        isoCode = countries
            .firstWhere((element) =>
                element.name.trim().toLowerCase() ==
                countryController.text.trim().toLowerCase())
            .isoCode
            .name;
      } catch (_) {}
    }
    if (isoCode != null) {
      final states = await getStatesOfCountry(isoCode);
      if (states.isNotEmpty) {
        availableStates.clear();
        _countryIso = isoCode;
        _stateCodes.clear();
        for (final s in states) {
          availableStates.add(s.name);
          _stateCodes[s.name] = s.isoCode;
        }
        final matchingState = availableStates.firstWhere(
          (s) => s.trim().toLowerCase() == stateController.text.trim().toLowerCase(),
          orElse: () => '',
        );
        if (matchingState.isNotEmpty) {
          stateController.text = matchingState;
        } else if (availableStates.isNotEmpty) {
          stateController.text = availableStates[0];
        }
        if (mounted) {
          setState(() {});
        }
        await _loadCities();
      }
    }
    if (mounted) setState(() => _loadingStates = false);
  }

  void _pick({
    required String title,
    required List<String> items,
    required String selected,
    required ValueChanged<String> onSelected,
  }) {
    if (items.isEmpty) return;
    FocusScope.of(context).unfocus();
    KuduModal.showSheet(
      context: context,
      title: "Select ${title.toLowerCase()}",
      child: _SearchableList(
        items: items,
        selected: selected,
        hint: "Search ${title.toLowerCase()}",
        onSelected: (v) {
          Navigator.of(context).pop();
          onSelected(v);
        },
      ),
    );
  }

  void _warn(String message) =>
      KuduToast.show(context, message, type: KuduToastType.warning);

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    if (countryController.text.trim().isEmpty) return _warn("Select your country");
    if (stateController.text.trim().isEmpty) return _warn("Select your state");
    if (cityController.text.trim().isEmpty) return _warn("Select your city");
    if (addressController.text.trim().isEmpty) {
      return _warn("Enter your street address");
    }
    final provider = Provider.of<HomeViewModel>(context, listen: false);
    setState(() => _saving = true);
    final success = await provider.updateShippingAddress(
      context: context,
      location: LocationModel(
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        country: countryController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (success) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Form(
        key: formKey,
        child: Scaffold(
          backgroundColor: KuduColors.cream,
          appBar: KuduAppBar(
            title: "Delivery address",
            subtitle: "Where should we bring your order?",
          ),
          bottomNavigationBar: KuduBottomBar(
            child: KuduButton(
              label: "Save address",
              leadingIcon: Icons.check_rounded,
              isLoading: _saving,
              onPressed: _save,
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: KuduColors.infoSoft,
                  borderRadius: KuduRadii.circular(KuduRadii.lg),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.local_shipping_outlined,
                        size: 20, color: KuduColors.info),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Delivery fees and availability are matched to your city, so pick it from the list where you can.",
                        style: KuduTypography.bodySmall
                            .copyWith(color: KuduColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              KuduCard(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PickerField(
                      label: "Country",
                      value: countryController.text,
                      placeholder: "Select country",
                      onTap: () => _pick(
                        title: "Country",
                        items: countries.map((e) => e.name).toList(),
                        selected: countryController.text,
                        onSelected: (country) {
                          setState(() {
                            countryController.text = country;
                            stateController.clear();
                            cityController.clear();
                            availableStates.clear();
                            availableCities = [];
                          });
                          getAllStates();
                        },
                      ),
                    ),
                    _PickerField(
                      label: "State",
                      value: stateController.text,
                      placeholder: "Select state",
                      loading: _loadingStates,
                      onTap: () => _pick(
                        title: "State",
                        items: availableStates,
                        selected: stateController.text,
                        onSelected: (state) {
                          setState(() {
                            stateController.text = state;
                            cityController.clear();
                          });
                          _loadCities();
                        },
                      ),
                    ),
                    if (_loadingCities || availableCities.isNotEmpty)
                      _PickerField(
                        label: "City",
                        value: cityController.text,
                        placeholder: "Select city",
                        loading: _loadingCities,
                        onTap: () => _pick(
                          title: "City",
                          items: availableCities,
                          selected: cityController.text,
                          onSelected: (city) =>
                              setState(() => cityController.text = city),
                        ),
                      )
                    else ...[
                      const SizedBox(height: 16),
                      KuduTextField(
                        label: "City",
                        hint: "Enter your city",
                        controller: cityController,
                      ),
                    ],
                    const SizedBox(height: 16),
                    KuduTextField(
                      label: "Street address",
                      hint: "e.g. 12 Adeola Odeku Street",
                      controller: addressController,
                      maxLines: 2,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tap-to-open field (looks like KuduTextField) for long option lists.
class _PickerField extends StatelessWidget {
  final String label;
  final String value;
  final String placeholder;
  final bool loading;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: KuduTypography.labelMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: KuduColors.ink,
            ),
          ),
          const SizedBox(height: KuduSpacing.sm),
          KuduPressable(
            onTap: loading ? null : onTap,
            pressedScale: 0.98,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: KuduColors.surfaceMuted,
                borderRadius: KuduRadii.circular(KuduRadii.xxl),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value.isEmpty ? placeholder : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KuduTypography.bodyLarge.copyWith(
                        fontSize: 14.5,
                        color: value.isEmpty ? KuduColors.muted : KuduColors.ink,
                      ),
                    ),
                  ),
                  loading
                      ? const KuduSpinner(size: 16, color: KuduColors.muted)
                      : const Icon(Icons.keyboard_arrow_down_rounded,
                          color: KuduColors.muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Search + lazily built list used inside the picker sheet.
class _SearchableList extends StatefulWidget {
  final List<String> items;
  final String selected;
  final String hint;
  final ValueChanged<String> onSelected;

  const _SearchableList({
    required this.items,
    required this.selected,
    required this.hint,
    required this.onSelected,
  });

  @override
  State<_SearchableList> createState() => _SearchableListState();
}

class _SearchableListState extends State<_SearchableList> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final items = q.isEmpty
        ? widget.items
        : widget.items.where((e) => e.toLowerCase().contains(q)).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KuduSearchField(
          hint: widget.hint,
          onChanged: (v) => setState(() => _q = v),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.5,
          child: items.isEmpty
              ? Center(
                  child: Text("No matches", style: KuduTypography.bodySmall))
              : ListView.builder(
                  itemCount: items.length,
                  itemExtent: 50,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final sel = item == widget.selected;
                    return InkWell(
                      onTap: () => widget.onSelected(item),
                      borderRadius: KuduRadii.circular(KuduRadii.md),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KuduTypography.titleMedium.copyWith(
                                  color: sel
                                      ? KuduColors.primaryDark
                                      : KuduColors.ink,
                                ),
                              ),
                            ),
                            if (sel)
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
}
