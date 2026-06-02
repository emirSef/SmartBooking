import 'package:flutter/material.dart';

import '../models/reference_data_models.dart';

Future<CityFormData?> showCityFormDialog({
  required BuildContext context,
  required List<CountryItem> countries,
  CityItem? city,
}) {
  if (countries.isEmpty) {
    return showDialog<CityFormData>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No countries available'),
        content: const Text('Seed data must include at least one active country.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  return showDialog<CityFormData>(
    context: context,
    builder: (context) => _CityFormDialog(
      countries: countries,
      city: city,
    ),
  );
}

class _CityFormDialog extends StatefulWidget {
  const _CityFormDialog({
    required this.countries,
    this.city,
  });

  final List<CountryItem> countries;
  final CityItem? city;

  @override
  State<_CityFormDialog> createState() => _CityFormDialogState();
}

class _CityFormDialogState extends State<_CityFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String? _selectedCountryId;
  late bool _isActive;

  bool get _isEdit => widget.city != null;

  @override
  void initState() {
    super.initState();
    final city = widget.city;
    _nameController = TextEditingController(text: city?.name ?? '');
    _selectedCountryId = city?.countryId ?? widget.countries.first.id;
    _isActive = city?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false) || _selectedCountryId == null) {
      return;
    }

    Navigator.of(context).pop(
      CityFormData(
        countryId: _selectedCountryId!,
        name: _nameController.text,
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit City' : 'Create City'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedCountryId,
                  decoration: const InputDecoration(labelText: 'Country'),
                  items: widget.countries
                      .map(
                        (country) => DropdownMenuItem<String>(
                          value: country.id,
                          child: Text(country.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _selectedCountryId = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Country is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'City name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'City name is required.';
                    }
                    return null;
                  },
                ),
                if (_isEdit) ...[
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEdit ? 'Save Changes' : 'Create City'),
        ),
      ],
    );
  }
}
