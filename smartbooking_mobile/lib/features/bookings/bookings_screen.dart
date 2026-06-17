import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/app_ui.dart';
import 'models/booking_models.dart';
import 'providers/bookings_provider.dart';
import 'widgets/booking_appointment_card.dart';
import 'widgets/booking_dialogs.dart';
import 'widgets/bookings_filter_chips.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(bookingsProvider.notifier).loadBookings());
  }

  Future<void> _refresh() {
    return ref.read(bookingsProvider.notifier).loadBookings();
  }

  Future<void> _handleCancel(BookingAppointment appointment) async {
    final confirmed = await showCancelBookingDialog(context);
    if (confirmed != true || !mounted) {
      return;
    }

    await ref.read(bookingsProvider.notifier).cancelAppointment(appointment.id);
  }

  Future<void> _handleViewDetails(BookingAppointment appointment) async {
    try {
      final details = await ref.read(bookingsRepositoryProvider).getById(appointment.id);
      if (!mounted) {
        return;
      }
      await showBookingDetailsDialog(
        context,
        details,
        onPay: details.canPay ? () => _openCheckout(details) : null,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleReview(BookingAppointment appointment) async {
    final submission = await showReviewDialog(context, appointment);
    if (submission == null || !mounted) {
      return;
    }

    try {
      await ref.read(bookingsRepositoryProvider).submitReview(
            appointment.id,
            rating: submission.rating,
            comment: submission.comment,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you! Your review has been submitted.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openCheckout(BookingAppointment appointment) {
    context.push('/payment/${appointment.id}').then((_) {
      if (mounted) {
        ref.read(bookingsProvider.notifier).loadBookings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<BookingsState>(bookingsProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(bookingsProvider.notifier).clearMessages();
      }

      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage &&
          !next.isLoading &&
          next.appointments.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(bookingsProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(bookingsProvider);
    final filtered = state.filteredAppointments;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Bookings',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            BookingsFilterChips(
              selected: state.filter,
              onSelected: ref.read(bookingsProvider.notifier).setFilter,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _BookingsBody(
                state: state,
                filtered: filtered,
                onRefresh: _refresh,
                onRetry: _refresh,
                onViewDetails: _handleViewDetails,
                onCancel: _handleCancel,
                onReview: _handleReview,
                onPay: _openCheckout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingsBody extends StatelessWidget {
  const _BookingsBody({
    required this.state,
    required this.filtered,
    required this.onRefresh,
    required this.onRetry,
    required this.onViewDetails,
    required this.onCancel,
    required this.onReview,
    required this.onPay,
  });

  final BookingsState state;
  final List<BookingAppointment> filtered;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRetry;
  final Future<void> Function(BookingAppointment) onViewDetails;
  final Future<void> Function(BookingAppointment) onCancel;
  final Future<void> Function(BookingAppointment) onReview;
  final void Function(BookingAppointment) onPay;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.appointments.isEmpty) {
      return const AppLoadingState();
    }

    if (state.errorMessage != null && state.appointments.isEmpty) {
      return AppErrorState(message: state.errorMessage!, onRetry: onRetry);
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            AppEmptyState(
              message: "You don't have any bookings yet.",
              icon: Icons.event_busy_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final appointment = filtered[index];
          return BookingAppointmentCard(
            appointment: appointment,
            isBusy: state.isActionInProgress,
            onViewDetails: () => onViewDetails(appointment),
            onCancel: () => onCancel(appointment),
            onReview: () => onReview(appointment),
            onPay: () => onPay(appointment),
          );
        },
      ),
    );
  }
}
