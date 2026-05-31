import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../bookings/data/bookings_repository.dart';
import '../../bookings/models/booking_models.dart';
import '../../bookings/providers/bookings_provider.dart';
import '../../payments/data/payments_repository.dart';
import '../../payments/models/payment_models.dart';
import '../../payments/providers/payments_provider.dart';
import '../data/profile_preferences.dart';
import '../models/profile_models.dart';

final profilePreferencesProvider = Provider<ProfilePreferences>((ref) {
  return ProfilePreferences(ref.watch(sharedPreferencesProvider));
});

class ProfileState {
  const ProfileState({
    this.isLoading = false,
    this.stats = const ProfileStats(),
    this.recentBookings = const [],
    this.lastPayment = const LastPaymentSummary(label: 'No payments yet'),
    this.appointmentReminders = true,
    this.paymentNotifications = true,
    this.aiRecommendations = false,
    this.preferredContact = PreferredContactMethod.email,
  });

  final bool isLoading;
  final ProfileStats stats;
  final List<BookingAppointment> recentBookings;
  final LastPaymentSummary lastPayment;
  final bool appointmentReminders;
  final bool paymentNotifications;
  final bool aiRecommendations;
  final PreferredContactMethod preferredContact;

  ProfileState copyWith({
    bool? isLoading,
    ProfileStats? stats,
    List<BookingAppointment>? recentBookings,
    LastPaymentSummary? lastPayment,
    bool? appointmentReminders,
    bool? paymentNotifications,
    bool? aiRecommendations,
    PreferredContactMethod? preferredContact,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      stats: stats ?? this.stats,
      recentBookings: recentBookings ?? this.recentBookings,
      lastPayment: lastPayment ?? this.lastPayment,
      appointmentReminders: appointmentReminders ?? this.appointmentReminders,
      paymentNotifications: paymentNotifications ?? this.paymentNotifications,
      aiRecommendations: aiRecommendations ?? this.aiRecommendations,
      preferredContact: preferredContact ?? this.preferredContact,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(
    this._bookingsRepository,
    this._paymentsRepository,
    this._preferences,
  ) : super(const ProfileState()) {
    _loadNotificationPrefs();
  }

  final BookingsRepository _bookingsRepository;
  final PaymentsRepository _paymentsRepository;
  final ProfilePreferences _preferences;

  void _loadNotificationPrefs() {
    state = state.copyWith(
      appointmentReminders: _preferences.appointmentReminders,
      paymentNotifications: _preferences.paymentNotifications,
      aiRecommendations: _preferences.aiRecommendations,
      preferredContact: _preferences.preferredContact,
    );
  }

  Future<void> loadProfileData() async {
    state = state.copyWith(isLoading: true);

    List<BookingAppointment> bookings = const [];
    List<PaymentItem> payments = const [];

    try {
      bookings = await _bookingsRepository.getMyAppointments();
    } catch (_) {
      bookings = const [];
    }

    try {
      payments = await _paymentsRepository.getPayments();
    } catch (_) {
      payments = const [];
    }

    final sorted = [...bookings]..sort((a, b) => b.startAt.compareTo(a.startAt));

    state = state.copyWith(
      isLoading: false,
      stats: ProfileStats.fromData(bookings: bookings, payments: payments),
      recentBookings: sorted.take(3).toList(),
      lastPayment: LastPaymentSummary.fromPayments(payments),
    );
  }

  Future<void> setAppointmentReminders(bool value) async {
    await _preferences.setAppointmentReminders(value);
    state = state.copyWith(appointmentReminders: value);
  }

  Future<void> setPaymentNotifications(bool value) async {
    await _preferences.setPaymentNotifications(value);
    state = state.copyWith(paymentNotifications: value);
  }

  Future<void> setAiRecommendations(bool value) async {
    await _preferences.setAiRecommendations(value);
    state = state.copyWith(aiRecommendations: value);
  }

  Future<void> setPreferredContact(PreferredContactMethod method) async {
    await _preferences.setPreferredContact(method);
    state = state.copyWith(preferredContact: method);
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(
    ref.watch(bookingsRepositoryProvider),
    ref.watch(paymentsRepositoryProvider),
    ref.watch(profilePreferencesProvider),
  );
});
