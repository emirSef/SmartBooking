import 'package:intl/intl.dart';

class ProfileFormatters {
  ProfileFormatters._();

  static final DateFormat _shortDate = DateFormat('d MMM yyyy');

  static String formatBookingDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final bookingDay = DateTime(local.year, local.month, local.day);

    final time = DateFormat('HH:mm').format(local);
    if (bookingDay == today) {
      return 'Today $time';
    }

    return '${_shortDate.format(local)} $time';
  }
}
