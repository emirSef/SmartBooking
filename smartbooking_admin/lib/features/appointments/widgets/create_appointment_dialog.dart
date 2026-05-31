import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../data/appointments_repository.dart';
import '../models/appointment_models.dart';

Future<CreateAppointmentFormData?> showCreateAppointmentDialog({
  required BuildContext context,
  required AppointmentsRepository repository,
}) {
  return showDialog<CreateAppointmentFormData>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _CreateAppointmentDialog(repository: repository),
  );
}

class _CreateAppointmentDialog extends StatefulWidget {
  const _CreateAppointmentDialog({required this.repository});

  final AppointmentsRepository repository;

  @override
  State<_CreateAppointmentDialog> createState() => _CreateAppointmentDialogState();
}

class _CreateAppointmentDialogState extends State<_CreateAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _customerSearchController = TextEditingController();
  final _notesController = TextEditingController();

  List<AppointmentLookupOption> _customers = [];
  List<AppointmentLookupOption> _services = [];
  List<AppointmentLookupOption> _technicians = [];

  String? _selectedCustomerId;
  String? _selectedServiceId;
  String? _selectedTechnicianId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool _isLoadingOptions = true;
  String? _loadError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _customerSearchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _isLoadingOptions = true;
      _loadError = null;
    });

    try {
      final results = await Future.wait([
        widget.repository.getCustomerOptions(),
        widget.repository.getServiceOptions(),
        widget.repository.getTechnicianOptions(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _customers = results[0];
        _services = results[1];
        _technicians = results[2];
        _isLoadingOptions = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingOptions = false;
        _loadError = error.toString();
      });
    }
  }

  List<AppointmentLookupOption> get _filteredCustomers {
    final query = _customerSearchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _customers;
    }

    return _customers.where((customer) {
      return customer.name.toLowerCase().contains(query) ||
          (customer.email?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  DateTime? _buildStartAt() {
    if (_selectedDate == null || _selectedTime == null) {
      return null;
    }

    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  String? _validateStartAt(DateTime? startAt) {
    if (startAt == null) {
      return 'Date and time are required.';
    }

    if (!startAt.isAfter(DateTime.now())) {
      return 'Start time must be in the future.';
    }

    return null;
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final startAt = _buildStartAt();
    final startAtError = _validateStartAt(startAt);
    if (startAtError != null) {
      setState(() => _submitError = startAtError);
      return;
    }

    final data = CreateAppointmentFormData(
      customerId: _selectedCustomerId!,
      serviceId: _selectedServiceId!,
      startAt: startAt!,
      technicianId: _selectedTechnicianId,
      notes: _notesController.text,
    );

    Navigator.of(context).pop(data);
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _selectedDate == null
        ? 'Select date'
        : DateFormat.yMMMd().format(_selectedDate!);
    final timeLabel = _selectedTime == null
        ? 'Select time'
        : _selectedTime!.format(context);

    return Dialog(
      backgroundColor: AppTheme.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Create Appointment',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Schedule a new service appointment for a customer.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                    ),
              ),
              const SizedBox(height: 20),
              if (_isLoadingOptions)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_loadError != null)
                _ErrorBanner(
                  message: _loadError!,
                  action: TextButton(
                    onPressed: _loadOptions,
                    child: const Text('Retry'),
                  ),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _customerSearchController,
                            decoration: const InputDecoration(
                              labelText: 'Search customer',
                              hintText: 'Name or email',
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCustomerId,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Customer *'),
                            hint: Text(
                              _filteredCustomers.isEmpty
                                  ? 'No customers match your search'
                                  : 'Select customer',
                            ),
                            items: _filteredCustomers
                                .map(
                                  (customer) => DropdownMenuItem<String>(
                                    value: customer.id,
                                    child: Text(
                                      customer.displayLabel,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: _filteredCustomers.isEmpty
                                ? null
                                : (value) => setState(() => _selectedCustomerId = value),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Customer is required.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedServiceId,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Service *'),
                            hint: const Text('Select service'),
                            items: _services
                                .map(
                                  (service) => DropdownMenuItem<String>(
                                    value: service.id,
                                    child: Text(
                                      service.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() => _selectedServiceId = value),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Service is required.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String?>(
                            initialValue: _selectedTechnicianId,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Technician (optional)'),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('No technician assigned'),
                              ),
                              ..._technicians.map(
                                (technician) => DropdownMenuItem<String?>(
                                  value: technician.id,
                                  child: Text(
                                    technician.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) => setState(() => _selectedTechnicianId = value),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickDate,
                                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                                  label: Text(dateLabel),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickTime,
                                  icon: const Icon(Icons.schedule_outlined, size: 18),
                                  label: Text(timeLabel),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedDate == null || _selectedTime == null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Date and time are required.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.danger,
                                    ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            maxLength: 1000,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                              alignLabelWithHint: true,
                            ),
                          ),
                          if (_submitError != null) ...[
                            const SizedBox(height: 12),
                            _ErrorBanner(message: _submitError!),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _isLoadingOptions || _loadError != null ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                    ),
                    child: const Text('Create Appointment'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    this.action,
  });

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.dangerBg,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: AppTheme.danger.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppTheme.danger, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.danger,
                  ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
