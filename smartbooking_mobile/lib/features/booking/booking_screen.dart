import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import '../services/providers/services_provider.dart';
import 'models/booking_models.dart';
import '../bookings/providers/bookings_provider.dart';
import 'providers/booking_provider.dart';
import 'widgets/booking_widgets.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({
    super.key,
    required this.serviceId,
  });

  final String serviceId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  late DateTime _selectedDate;
  String? _selectedTimeSlot;
  final _notesController = TextEditingController();
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _selectedTimeSlot = bookingTimeSlots.first;

    Future.microtask(() {
      ref.read(serviceDetailsProvider(widget.serviceId).notifier).loadService();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today.add(const Duration(days: 1)) : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Select appointment date',
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _validationError = null;
      });
    }
  }

  String? _validateBooking() {
    final service = ref.read(serviceDetailsProvider(widget.serviceId)).service;
    if (service == null) {
      return 'Service details are still loading.';
    }

    if (_selectedTimeSlot == null || _selectedTimeSlot!.isEmpty) {
      return 'Please select a time slot.';
    }

    final startAt = combineDateAndTimeSlot(_selectedDate, _selectedTimeSlot!);
    if (!startAt.isAfter(DateTime.now())) {
      return 'Appointment time must be in the future.';
    }

    return null;
  }

  Future<void> _confirmBooking() async {
    final validationError = _validateBooking();
    if (validationError != null) {
      setState(() => _validationError = validationError);
      return;
    }

    setState(() => _validationError = null);
    ref.read(bookingSubmitProvider.notifier).clearError();

    final request = CreateAppointmentRequest(
      serviceId: widget.serviceId,
      startAt: combineDateAndTimeSlot(_selectedDate, _selectedTimeSlot!),
      notes: _notesController.text,
    );

    final created = await ref.read(bookingSubmitProvider.notifier).submit(request);
    if (!mounted || created == null) {
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        icon: Icon(Icons.check_circle_outline, color: AppTheme.success, size: 48),
        title: const Text('Booking confirmed'),
        content: Text(
          'Your appointment request was sent successfully. You can track it in My Bookings.',
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.45,
              ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          AppPrimaryButton(
            label: 'View Bookings',
            expanded: false,
            backgroundColor: AppTheme.accentPurple,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref.read(bookingsProvider.notifier).loadBookings();
              context.go('/bookings');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceState = ref.watch(serviceDetailsProvider(widget.serviceId));
    final submitState = ref.watch(bookingSubmitProvider);
    final service = serviceState.service;
    final errorMessage = _validationError ?? submitState.errorMessage;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: submitState.isSubmitting ? null : () => context.pop(),
        ),
        title: const Text(
          'Book Appointment',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(serviceState, errorMessage),
      bottomNavigationBar: service == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 16),
                child: AppPrimaryButton(
                  label: 'Confirm Booking',
                  onPressed: submitState.isSubmitting ? null : _confirmBooking,
                  isLoading: submitState.isSubmitting,
                  backgroundColor: AppTheme.accentPurple,
                ),
              ),
            ),
    );
  }

  Widget _buildBody(ServiceDetailsState serviceState, String? errorMessage) {
    if (serviceState.isLoading && serviceState.service == null) {
      return const AppLoadingState();
    }

    if (serviceState.errorMessage != null && serviceState.service == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: AppMessageCard(
            icon: Icons.error_outline,
            message: serviceState.errorMessage!,
            actionLabel: 'Retry',
            onAction: () =>
                ref.read(serviceDetailsProvider(widget.serviceId).notifier).loadService(),
          ),
        ),
      );
    }

    final service = serviceState.service;
    if (service == null) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (errorMessage != null) ...[
            BookingErrorBanner(message: errorMessage),
            const SizedBox(height: AppSpacing.section),
          ],
          BookingServiceCard(service: service),
          const SizedBox(height: AppSpacing.section + 4),
          const AppSectionTitle(title: 'Select Date'),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: ref.watch(bookingSubmitProvider).isSubmitting ? null : _pickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Align(
              alignment: Alignment.centerLeft,
              child: Text(formatBookingDate(_selectedDate)),
            ),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.section + 4),
          const AppSectionTitle(title: 'Select Time'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: bookingTimeSlots.map((slot) {
              return BookingTimeSlotChip(
                label: slot,
                isSelected: _selectedTimeSlot == slot,
                onTap: ref.watch(bookingSubmitProvider).isSubmitting
                    ? () {}
                    : () => setState(() {
                          _selectedTimeSlot = slot;
                          _validationError = null;
                        }),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.section + 4),
          const AppSectionTitle(title: 'Notes (optional)'),
          const SizedBox(height: 10),
          TextField(
            controller: _notesController,
            maxLines: 3,
            maxLength: 1000,
            enabled: !ref.watch(bookingSubmitProvider).isSubmitting,
            decoration: InputDecoration(
              hintText: 'Add any details for the technician...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.borderLight),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
