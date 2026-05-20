import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/listing_filter.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key, required this.initialFilter});

  final ListingFilter initialFilter;

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final _maxRentController = TextEditingController();
  String? _city;
  String? _district;
  String? _neighborhood;
  String? _userType;
  String? _smokingPreference;
  String? _petPreference;
  String? _genderPreference;
  String? _listingType;
  bool _onlyVerified = false;
  bool _onlyUrgent = false;

  @override
  void initState() {
    super.initState();
    final filter = widget.initialFilter;
    _city = filter.city;
    _district = filter.district;
    _neighborhood = filter.neighborhood;
    _maxRentController.text = filter.maxRent?.toString() ?? '';
    _userType = filter.userType;
    _smokingPreference = filter.smokingPreference;
    _petPreference = filter.petPreference;
    _genderPreference = filter.genderPreference;
    _onlyVerified = filter.onlyVerified;
    _onlyUrgent = filter.onlyUrgent;
    _listingType = filter.listingType;
  }

  @override
  void dispose() {
    _maxRentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final districts = _city == null
        ? const <String>[]
        : AppConstants.districts[_city] ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtreler'),
        actions: [TextButton(onPressed: _clear, child: const Text('Temizle'))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _OptionalDropdown(
              label: 'Sehir',
              value: _city,
              items: AppConstants.cities,
              onChanged: (value) {
                setState(() {
                  _city = value;
                  _district = null;
                  _neighborhood = null;
                });
              },
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Ilce',
              value: _district,
              items: districts,
              onChanged: (value) => setState(() => _district = value),
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Mahalle',
              value: _neighborhood,
              items: AppConstants.neighborhoods,
              onChanged: (value) => setState(() => _neighborhood = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _maxRentController,
              decoration: const InputDecoration(
                labelText: 'Maksimum kira',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Ogrenci / calisan',
              value: _userType,
              items: AppConstants.userTypes,
              onChanged: (value) => setState(() => _userType = value),
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Sigara tercihi',
              value: _smokingPreference,
              items: AppConstants.smokingRules,
              onChanged: (value) => setState(() => _smokingPreference = value),
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Evcil hayvan tercihi',
              value: _petPreference,
              items: AppConstants.petOptions,
              onChanged: (value) => setState(() => _petPreference = value),
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Kadin / erkek tercihi',
              value: _genderPreference,
              items: AppConstants.genderPreferences,
              onChanged: (value) => setState(() => _genderPreference = value),
            ),
            const SizedBox(height: 12),
            _OptionalDropdown(
              label: 'Ilan tipi',
              value: _listingType,
              items: AppConstants.listingTypes,
              onChanged: (value) => setState(() => _listingType = value),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _onlyVerified,
              onChanged: (value) => setState(() => _onlyVerified = value),
              title: const Text('Sadece dogrulanmis kullanicilar'),
              secondary: const Icon(Icons.verified_user_outlined),
            ),
            SwitchListTile(
              value: _onlyUrgent,
              onChanged: (value) => setState(() => _onlyUrgent = value),
              title: const Text('Sadece acil ilanlar'),
              secondary: const Icon(Icons.priority_high_rounded),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _apply,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Filtreleri uygula'),
            ),
          ],
        ),
      ),
    );
  }

  void _apply() {
    Navigator.of(context).pop(
      ListingFilter(
        city: _city,
        district: _district,
        neighborhood: _neighborhood,
        maxRent: int.tryParse(_maxRentController.text.trim()),
        userType: _userType,
        smokingPreference: _smokingPreference,
        petPreference: _petPreference,
        genderPreference: _genderPreference,
        onlyVerified: _onlyVerified,
        onlyUrgent: _onlyUrgent,
        listingType: _listingType,
      ),
    );
  }

  void _clear() {
    setState(() {
      _city = null;
      _district = null;
      _neighborhood = null;
      _maxRentController.clear();
      _userType = null;
      _smokingPreference = null;
      _petPreference = null;
      _genderPreference = null;
      _onlyVerified = false;
      _onlyUrgent = false;
      _listingType = null;
    });
  }
}

class _OptionalDropdown extends StatelessWidget {
  const _OptionalDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      initialValue: items.contains(value) ? value : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.tune_rounded),
      ),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('Farketmez')),
        for (final item in items)
          DropdownMenuItem<String?>(value: item, child: Text(item)),
      ],
      onChanged: onChanged,
    );
  }
}
