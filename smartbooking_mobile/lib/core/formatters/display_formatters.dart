import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static const String currencyCode = 'KM';
  static final NumberFormat _wholeFormat = NumberFormat('#,##0');
  static final NumberFormat _decimalFormat = NumberFormat('#,##0.00');

  static String format(num amount) {
    final value = amount.toDouble();
    if (value == value.roundToDouble()) {
      return '${_wholeFormat.format(value)} $currencyCode';
    }
    return '${_decimalFormat.format(value)} $currencyCode';
  }

  static String formatFixed(num amount) {
    return '${_decimalFormat.format(amount)} $currencyCode';
  }
}

class DurationFormatter {
  DurationFormatter._();

  static String formatMinutes(int? minutes) {
    if (minutes == null || minutes <= 0) {
      return '';
    }

    if (minutes < 60) {
      return '$minutes min';
    }

    final hours = minutes / 60;
    if (hours == hours.roundToDouble()) {
      final wholeHours = hours.toInt();
      return wholeHours == 1 ? '1 hr' : '$wholeHours hrs';
    }

    return '${hours.toStringAsFixed(1)} hrs';
  }
}

class RatingFormatter {
  RatingFormatter._();

  static String? format(double? rating, {int? reviewCount}) {
    if (rating == null) {
      return null;
    }

    final ratingText = rating.toStringAsFixed(1);
    if (reviewCount != null && reviewCount > 0) {
      final countLabel = reviewCount >= 100 ? '$reviewCount+' : '$reviewCount';
      return '$ratingText ($countLabel)';
    }

    return ratingText;
  }
}

class DateTimeFormatter {
  DateTimeFormatter._();

  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String formatDate(DateTime date) {
    return _dateFormat.format(date.toLocal());
  }

  static String formatTime(DateTime date) {
    return _timeFormat.format(date.toLocal());
  }

  static String formatTimeRange(DateTime start, DateTime end) {
    return '${formatTime(start)} - ${formatTime(end)}';
  }

  static String formatDateTimeRange(DateTime start, DateTime end) {
    return '${formatDate(start)} · ${formatTimeRange(start, end)}';
  }
}
