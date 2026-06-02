import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import '../auth/providers/auth_provider.dart';
import 'data/profile_preferences.dart';
import 'providers/avatar_provider.dart';
import 'providers/profile_provider.dart';
import '../../shared/widgets/user_avatar.dart';
import 'widgets/account_details_card.dart';
import 'widgets/notification_settings_card.dart';
import 'widgets/payment_history_card.dart';
import 'widgets/profile_header_bar.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_stats_grid.dart';
import 'widgets/recent_booking_tile.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileProvider.notifier).loadProfileData();
    });
  }

  String _resolveInitial(String? fullName) {
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '?';
    }
    return trimmed[0].toUpperCase();
  }

  String _resolvePhone(ProfilePreferences prefs) {
    final phone = prefs.phone?.trim();
    if (phone == null || phone.isEmpty) {
      return 'Not provided';
    }
    return phone;
  }

  String _resolveCity(ProfilePreferences prefs) {
    final city = prefs.cityName?.trim();
    if (city == null || city.isEmpty) {
      return 'Not provided';
    }
    return city;
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
            ),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) {
      return;
    }

    await ref.read(avatarPathProvider.notifier).remove();
    await ref.read(profilePreferencesProvider).clear();
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final profileState = ref.watch(profileProvider);
    final prefs = ref.watch(profilePreferencesProvider);

    final fullName = session?.fullName.trim().isNotEmpty == true
        ? session!.fullName
        : 'Customer';
    final email = session?.email.trim().isNotEmpty == true
        ? session!.email
        : 'Not provided';
    final initial = _resolveInitial(session?.fullName);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: ProfileHeaderBar(initial: initial),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(profileProvider.notifier).loadProfileData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.section,
                  AppSpacing.page,
                  96,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileHeaderCard(
                      fullName: fullName,
                      email: email,
                      phone: _resolvePhone(prefs),
                      initial: initial,
                      onChangeAvatar: () => showAvatarPickerSheet(context, ref),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    ProfileStatsGrid(
                      stats: profileState.stats,
                      isLoading: profileState.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.section),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recent Bookings',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/bookings'),
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (profileState.recentBookings.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Text(
                          profileState.isLoading
                              ? 'Loading recent bookings...'
                              : 'No recent bookings yet.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textMuted,
                              ),
                        ),
                      )
                    else
                      ...profileState.recentBookings.map(
                        (booking) => RecentBookingTile(booking: booking),
                      ),
                    const SizedBox(height: AppSpacing.section),
                    PaymentHistoryCard(
                      subtitle: profileState.lastPayment.label,
                      onTap: () => context.go('/payments'),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    AccountDetailsCard(
                      fullName: fullName,
                      email: email,
                      phone: _resolvePhone(prefs),
                      city: _resolveCity(prefs),
                      preferredContact: profileState.preferredContact,
                      onPreferredContactChanged: (method) {
                        ref.read(profileProvider.notifier).setPreferredContact(method);
                      },
                    ),
                    const SizedBox(height: AppSpacing.section),
                    NotificationSettingsCard(
                      appointmentReminders: profileState.appointmentReminders,
                      paymentNotifications: profileState.paymentNotifications,
                      aiRecommendations: profileState.aiRecommendations,
                      onAppointmentRemindersChanged: (value) {
                        ref.read(profileProvider.notifier).setAppointmentReminders(value);
                      },
                      onPaymentNotificationsChanged: (value) {
                        ref.read(profileProvider.notifier).setPaymentNotifications(value);
                      },
                      onAiRecommendationsChanged: (value) {
                        ref.read(profileProvider.notifier).setAiRecommendations(value);
                      },
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/profile/change-password'),
                      icon: const Icon(Icons.lock_reset_rounded),
                      label: const Text('Change Password'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentPurple,
                        side: const BorderSide(color: AppTheme.accentPurple),
                        minimumSize: const Size.fromHeight(AppTheme.buttonHeight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _confirmLogout,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Logout'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.dangerBg,
                        foregroundColor: AppTheme.danger,
                        minimumSize: const Size.fromHeight(AppTheme.buttonHeight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
