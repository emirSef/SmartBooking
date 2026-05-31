import '../../bookings/models/booking_models.dart';
import '../../payments/models/payment_models.dart';

class ProfileStats {
  const ProfileStats({
    this.totalBookings = 0,
    this.completed = 0,
    this.pending = 0,
    this.paid = 0,
  });

  final int totalBookings;
  final int completed;
  final int pending;
  final int paid;

  factory ProfileStats.fromData({
    required List<BookingAppointment> bookings,
    required List<PaymentItem> payments,
  }) {
    return ProfileStats(
      totalBookings: bookings.length,
      completed: bookings.where((b) => b.isCompleted).length,
      pending: bookings.where((b) => b.statusId == AppointmentStatuses.pending).length,
      paid: payments.where((p) => p.statusId == PaymentStatuses.paid).length,
    );
  }
}

class ProfileUserView {
  const ProfileUserView({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.initial,
  });

  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String initial;
}

class LastPaymentSummary {
  const LastPaymentSummary({
    required this.label,
    this.payment,
  });

  final String label;
  final PaymentItem? payment;

  factory LastPaymentSummary.fromPayments(List<PaymentItem> payments) {
    final paid = payments.where((p) => p.statusId == PaymentStatuses.paid).toList()
      ..sort((a, b) {
        final aDate = a.paidAt ?? a.createdAt;
        final bDate = b.paidAt ?? b.createdAt;
        return bDate.compareTo(aDate);
      });

    if (paid.isEmpty) {
      return const LastPaymentSummary(label: 'No payments yet');
    }

    final latest = paid.first;
    return LastPaymentSummary(
      label: 'Last payment: ${latest.formattedAmount} • ${latest.statusName}',
      payment: latest,
    );
  }
}
