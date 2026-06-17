import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../technicians/models/technician_models.dart';
import '../data/appointments_repository.dart';
import '../models/appointment_models.dart';

class TechnicianAssignmentResult {
  const TechnicianAssignmentResult({required this.technicianId});

  final String technicianId;
}

Future<TechnicianAssignmentResult?> showTechnicianAssignmentDialog({
  required BuildContext context,
  required AppointmentsRepository repository,
  required AppointmentListItem appointment,
  String? currentTechnicianId,
  required String title,
  required String confirmLabel,
  required IconData headerIcon,
  bool requireSelection = true,
}) {
  return showDialog<TechnicianAssignmentResult>(
    context: context,
    builder: (context) => _TechnicianAssignmentDialog(
      repository: repository,
      appointment: appointment,
      currentTechnicianId: currentTechnicianId,
      title: title,
      confirmLabel: confirmLabel,
      headerIcon: headerIcon,
      requireSelection: requireSelection,
    ),
  );
}

class _TechnicianAssignmentDialog extends StatefulWidget {
  const _TechnicianAssignmentDialog({
    required this.repository,
    required this.appointment,
    required this.currentTechnicianId,
    required this.title,
    required this.confirmLabel,
    required this.headerIcon,
    required this.requireSelection,
  });

  final AppointmentsRepository repository;
  final AppointmentListItem appointment;
  final String? currentTechnicianId;
  final String title;
  final String confirmLabel;
  final IconData headerIcon;
  final bool requireSelection;

  @override
  State<_TechnicianAssignmentDialog> createState() =>
      _TechnicianAssignmentDialogState();
}

class _TechnicianAssignmentDialogState extends State<_TechnicianAssignmentDialog> {
  List<TechnicianListItem> _allTechnicians = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _selectedTechnicianId;
  String? _validationMessage;

  @override
  void initState() {
    super.initState();
    _selectedTechnicianId = widget.currentTechnicianId;
    _loadTechnicians();
  }

  Future<void> _loadTechnicians() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final technicians = await widget.repository.getActiveTechnicians();
      if (!mounted) {
        return;
      }

      setState(() {
        _allTechnicians = technicians;
        _isLoading = false;
      });

      if (kDebugMode) {
        final eligible = _eligibleTechnicians;
        debugPrint(
          '[TechnicianPicker] eligible technicians for serviceId='
          '${widget.appointment.serviceId}: ${eligible.length}',
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      if (kDebugMode) {
        debugPrint('[TechnicianPicker] error loading technicians: $error');
      }

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  List<TechnicianListItem> get _eligibleTechnicians {
    final serviceId = widget.appointment.serviceId;
    final serviceName = widget.appointment.serviceName;

    final active = _allTechnicians.where((t) => t.isActive).toList();

    if (serviceId.isEmpty && serviceName.isEmpty) {
      return active;
    }

    // Only filter by service when at least one technician exposes its services.
    // This prevents hiding everyone if the API doesn't return service data.
    final hasServiceData = active.any(
      (t) => t.serviceIds.isNotEmpty || t.serviceNames.isNotEmpty,
    );
    if (!hasServiceData) {
      return active;
    }

    return active.where((technician) {
      final matchesId =
          serviceId.isNotEmpty && technician.serviceIds.contains(serviceId);
      final matchesName =
          serviceName.isNotEmpty && technician.serviceNames.contains(serviceName);
      final hasNoServiceData =
          technician.serviceIds.isEmpty && technician.serviceNames.isEmpty;
      return matchesId || matchesName || hasNoServiceData;
    }).toList();
  }

  String _formatSlot() {
    final start = widget.appointment.startAt.toLocal();
    final end = widget.appointment.endAt.toLocal();
    final date = DateFormat('MMM d, yyyy').format(start);
    final time =
        '${DateFormat('HH:mm').format(start)} - ${DateFormat('HH:mm').format(end)}';
    return '$date • $time';
  }

  void _submit() {
    if (_selectedTechnicianId == null || _selectedTechnicianId!.isEmpty) {
      setState(() {
        _validationMessage = 'Please select a technician to continue.';
      });
      return;
    }

    if (kDebugMode) {
      debugPrint('[TechnicianPicker] selected technicianId=$_selectedTechnicianId');
    }

    Navigator.of(context).pop(
      TechnicianAssignmentResult(technicianId: _selectedTechnicianId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eligible = _eligibleTechnicians;
    final hasSelection =
        _selectedTechnicianId != null && _selectedTechnicianId!.isNotEmpty;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSummaryCard(context),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Select Technician',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(width: 8),
                        if (!_isLoading && _errorMessage == null && eligible.isNotEmpty)
                          Text(
                            '${eligible.length} available',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildSelector(eligible),
                    if (_validationMessage != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: AppTheme.danger),
                          const SizedBox(width: 6),
                          Text(
                            _validationMessage!,
                            style: const TextStyle(
                              color: AppTheme.danger,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _buildFooter(context, eligible, hasSelection),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 16, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryBlue.withValues(alpha: 0.10),
            AppTheme.accentPurple.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: const Border(
          bottom: BorderSide(color: AppTheme.borderLight),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppTheme.brandGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(widget.headerIcon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              widget.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _summaryRow(
            Icons.person_outline,
            'Customer',
            widget.appointment.customerName,
          ),
          const SizedBox(height: 10),
          _summaryRow(
            Icons.handyman_outlined,
            'Service',
            widget.appointment.serviceName,
          ),
          const SizedBox(height: 10),
          _summaryRow(
            Icons.event_outlined,
            'Date & Time',
            _formatSlot(),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryBlue),
        const SizedBox(width: 10),
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelector(List<TechnicianListItem> eligible) {
    if (_isLoading) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              SizedBox(height: 14),
              Text(
                'Loading available technicians...',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.dangerBg.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          border: Border.all(color: AppTheme.danger.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.danger, size: 30),
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.danger),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _loadTechnicians,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.danger,
                side: const BorderSide(color: AppTheme.danger),
              ),
            ),
          ],
        ),
      );
    }

    if (eligible.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.engineering_outlined,
                size: 28,
                color: AppTheme.primaryBlue.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No eligible technicians found',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'No active technician supports this service.\n'
              'Add or update technicians in Users → Technicians.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final technician in eligible) ...[
          _TechnicianCard(
            technician: technician,
            selected: technician.id == _selectedTechnicianId,
            isCurrent: technician.id == widget.currentTechnicianId,
            onTap: () {
              setState(() {
                _selectedTechnicianId = technician.id;
                _validationMessage = null;
              });
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    List<TechnicianListItem> eligible,
    bool hasSelection,
  ) {
    final canSubmit = !_isLoading &&
        _errorMessage == null &&
        eligible.isNotEmpty &&
        hasSelection;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
      decoration: const BoxDecoration(
        color: AppTheme.cardBackground,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 10),
          FilledButton.icon(
            onPressed: canSubmit ? _submit : null,
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}

class _TechnicianCard extends StatelessWidget {
  const _TechnicianCard({
    required this.technician,
    required this.selected,
    required this.isCurrent,
    required this.onTap,
  });

  final TechnicianListItem technician;
  final bool selected;
  final bool isCurrent;
  final VoidCallback onTap;

  static const _maxChips = 3;

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final services = technician.serviceNames;
    final visibleChips = services.take(_maxChips).toList();
    final extra = services.length - visibleChips.length;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primaryBlue.withValues(alpha: 0.06)
                : AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
            border: Border.all(
              color: selected ? AppTheme.primaryBlue : AppTheme.borderLight,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _initials(technician.fullName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            technician.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.infoBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Currently assigned',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      technician.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    if (visibleChips.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final service in visibleChips)
                            _ServiceChip(label: service),
                          if (extra > 0) _ServiceChip(label: '+$extra more', muted: true),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _StatusBadge(isActive: technician.isActive),
                  const SizedBox(height: 12),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    color: selected ? AppTheme.primaryBlue : AppTheme.borderMedium,
                    size: 22,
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

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.label, this.muted = false});

  final String label;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: muted ? AppTheme.surface : AppTheme.infoBg.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: muted
              ? AppTheme.borderLight
              : AppTheme.primaryBlue.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: muted ? AppTheme.textMuted : AppTheme.primaryBlue,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.successBg : AppTheme.dangerBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? AppTheme.success : AppTheme.danger,
        ),
      ),
    );
  }
}

Future<TechnicianAssignmentResult?> showConfirmAppointmentDialog({
  required BuildContext context,
  required AppointmentsRepository repository,
  required AppointmentListItem appointment,
}) {
  return showTechnicianAssignmentDialog(
    context: context,
    repository: repository,
    appointment: appointment,
    currentTechnicianId: appointment.technicianId,
    title: 'Confirm Appointment',
    confirmLabel: 'Confirm Appointment',
    headerIcon: Icons.check_circle_outline,
    requireSelection: true,
  );
}

Future<TechnicianAssignmentResult?> showAssignTechnicianDialog({
  required BuildContext context,
  required AppointmentsRepository repository,
  required AppointmentDetails appointment,
  required bool isChange,
}) {
  return showTechnicianAssignmentDialog(
    context: context,
    repository: repository,
    appointment: appointment,
    currentTechnicianId: appointment.technicianId,
    title: isChange ? 'Change Technician' : 'Assign Technician',
    confirmLabel: isChange ? 'Save Technician' : 'Assign Technician',
    headerIcon: isChange ? Icons.swap_horiz_rounded : Icons.person_add_alt_1_outlined,
    requireSelection: true,
  );
}
