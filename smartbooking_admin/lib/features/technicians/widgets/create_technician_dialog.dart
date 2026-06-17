import 'package:flutter/material.dart';

import '../data/technicians_repository.dart';
import '../models/technician_models.dart';
import 'availability_editor.dart';

Future<CreateTechnicianFormData?> showCreateTechnicianDialog({
  required BuildContext context,
  required TechniciansRepository repository,
}) {
  return showDialog<CreateTechnicianFormData>(
    context: context,
    builder: (context) => _CreateTechnicianDialog(repository: repository),
  );
}

class _CreateTechnicianDialog extends StatefulWidget {
  const _CreateTechnicianDialog({required this.repository});

  final TechniciansRepository repository;

  @override
  State<_CreateTechnicianDialog> createState() => _CreateTechnicianDialogState();
}

class _CreateTechnicianDialogState extends State<_CreateTechnicianDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  List<CityLookupOption> _cities = const [];
  List<ServiceLookupOption> _services = const [];
  final Set<String> _selectedServiceIds = {};
  List<AvailabilityWindow> _availability = AvailabilityWindow.defaultWeek();
  String? _cityId;
  bool _isActive = true;
  bool _isLoadingLookups = true;
  String? _lookupError;

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final results = await Future.wait([
        widget.repository.getCities(),
        widget.repository.getServices(),
      ]);

      if (!mounted) return;

      setState(() {
        _cities = results[0] as List<CityLookupOption>;
        _services = results[1] as List<ServiceLookupOption>;
        _isLoadingLookups = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _lookupError = error.toString();
        _isLoadingLookups = false;
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_cityId == null || _cityId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('City is required.')),
      );
      return;
    }

    if (_selectedServiceIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one service.')),
      );
      return;
    }

    final enabledWindows = _availability.where((window) => window.isAvailable).toList();
    if (enabledWindows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one availability window.')),
      );
      return;
    }

    Navigator.of(context).pop(
      CreateTechnicianFormData(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        phoneNumber: _phoneController.text,
        cityId: _cityId!,
        isActive: _isActive,
        serviceIds: _selectedServiceIds.toList(),
        availability: _availability,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Technician'),
      content: SizedBox(
        width: 720,
        height: 620,
        child: _isLoadingLookups
            ? const Center(child: CircularProgressIndicator())
            : _lookupError != null
                ? Center(child: Text(_lookupError!))
                : Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _firstNameController,
                                  decoration: const InputDecoration(labelText: 'First name'),
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty ? 'Required' : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _lastNameController,
                                  decoration: const InputDecoration(labelText: 'Last name'),
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty ? 'Required' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(labelText: 'Email'),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email is required.';
                              }
                              if (!value.contains('@')) {
                                return 'Enter a valid email.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            decoration: const InputDecoration(labelText: 'Password'),
                            obscureText: true,
                            validator: (value) {
                              if (value == null || value.length < 8) {
                                return 'Password must be at least 8 characters.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            decoration: const InputDecoration(labelText: 'Phone'),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _cityId,
                            decoration: const InputDecoration(labelText: 'City'),
                            items: _cities
                                .map(
                                  (city) => DropdownMenuItem(
                                    value: city.id,
                                    child: Text(city.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() => _cityId = value),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Active account'),
                            value: _isActive,
                            onChanged: (value) => setState(() => _isActive = value),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Services',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _services.map((service) {
                              final selected = _selectedServiceIds.contains(service.id);
                              return FilterChip(
                                label: Text(service.name),
                                selected: selected,
                                onSelected: (value) {
                                  setState(() {
                                    if (value) {
                                      _selectedServiceIds.add(service.id);
                                    } else {
                                      _selectedServiceIds.remove(service.id);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          AvailabilityEditor(
                            windows: _availability,
                            onChanged: (windows) => setState(() => _availability = windows),
                          ),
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
          onPressed: _isLoadingLookups || _lookupError != null ? null : _submit,
          child: const Text('Create Technician'),
        ),
      ],
    );
  }
}
