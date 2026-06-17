import 'package:flutter/foundation.dart';

class PaymentStatuses {
  PaymentStatuses._();

  static const int unpaid = 1;
  static const int paid = 2;
  static const int failed = 3;
  static const int refunded = 4;
}

class PaymentMethodIds {
  PaymentMethodIds._();

  static const int stripe = 4;
}

class PaymentDemoMessages {
  PaymentDemoMessages._();

  static const stripeNotConfigured =
      'Stripe sandbox is not configured yet. Please check environment variables.';

  static bool isStripeNotConfiguredError(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('stripe sandbox is not configured')
        || normalized.contains('stripe secretkey is not configured');
  }
}

enum PaymentsFilter {
  all,
  unpaid,
  paid,
  failed,
  refunded,
}

extension PaymentsFilterLabel on PaymentsFilter {
  String get label {
    switch (this) {
      case PaymentsFilter.all:
        return 'All';
      case PaymentsFilter.unpaid:
        return 'Unpaid';
      case PaymentsFilter.paid:
        return 'Paid';
      case PaymentsFilter.failed:
        return 'Failed';
      case PaymentsFilter.refunded:
        return 'Refunded';
    }
  }

  int? get statusId {
    switch (this) {
      case PaymentsFilter.all:
        return null;
      case PaymentsFilter.unpaid:
        return PaymentStatuses.unpaid;
      case PaymentsFilter.paid:
        return PaymentStatuses.paid;
      case PaymentsFilter.failed:
        return PaymentStatuses.failed;
      case PaymentsFilter.refunded:
        return PaymentStatuses.refunded;
    }
  }
}

class PaymentItem {
  const PaymentItem({
    required this.id,
    required this.appointmentId,
    required this.serviceName,
    required this.amount,
    required this.currency,
    this.chargedAmount,
    this.chargedCurrency,
    this.exchangeRate,
    required this.statusId,
    required this.statusName,
    required this.methodName,
    this.transactionReference,
    required this.createdAt,
    this.paidAt,
    this.appointmentStartAt,
    this.appointmentEndAt,
    this.failureReason,
    this.refundReason,
  });

  factory PaymentItem.fromJson(Map<String, dynamic> json) {
    final appointment = json['appointment'] ?? json['Appointment'];
    final appointmentMap = appointment is Map ? Map<String, dynamic>.from(appointment) : null;

    return PaymentItem(
      id: _readString(json, const ['id', 'Id']),
      appointmentId: _readString(json, const ['appointmentId', 'AppointmentId']),
      serviceName: _readString(json, const ['serviceName', 'ServiceName'], fallback: 'Appointment'),
      amount: _toDouble(json['amount'] ?? json['Amount']),
      currency: _readString(json, const ['currency', 'Currency'], fallback: 'KM'),
      chargedAmount: _toNullableDouble(json['chargedAmount'] ?? json['ChargedAmount']),
      chargedCurrency: _readNullableString(json, const ['chargedCurrency', 'ChargedCurrency']),
      exchangeRate: _toNullableDouble(json['exchangeRate'] ?? json['ExchangeRate']),
      statusId: _toInt(json['paymentStatusId'] ?? json['PaymentStatusId']),
      statusName: _readString(
        json,
        const ['paymentStatusName', 'PaymentStatusName', 'statusName', 'StatusName'],
        fallback: 'Unknown',
      ),
      methodName: _readString(
        json,
        const ['paymentMethodName', 'PaymentMethodName', 'methodName', 'MethodName'],
        fallback: 'Unknown',
      ),
      transactionReference: _readNullableString(
        json,
        const ['transactionReference', 'TransactionReference'],
      ),
      createdAt: _parseDateTime(json['createdAt'] ?? json['CreatedAt']) ?? DateTime.now(),
      paidAt: _parseDateTime(json['paidAt'] ?? json['PaidAt']),
      appointmentStartAt: _parseDateTime(
        json['appointmentStartAt'] ??
            json['AppointmentStartAt'] ??
            appointmentMap?['startAt'] ??
            appointmentMap?['StartAt'],
      ),
      appointmentEndAt: _parseDateTime(
        json['appointmentEndAt'] ??
            json['AppointmentEndAt'] ??
            appointmentMap?['endAt'] ??
            appointmentMap?['EndAt'],
      ),
      failureReason: _readNullableString(json, const ['failureReason', 'FailureReason']),
      refundReason: _readNullableString(json, const ['refundReason', 'RefundReason']),
    );
  }

  final String id;
  final String appointmentId;
  final String serviceName;
  final double amount;
  final String currency;
  final double? chargedAmount;
  final String? chargedCurrency;
  final double? exchangeRate;
  final int statusId;
  final String statusName;
  final String methodName;
  final String? transactionReference;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? appointmentStartAt;
  final DateTime? appointmentEndAt;
  final String? failureReason;
  final String? refundReason;

  bool get isUnpaid => statusId == PaymentStatuses.unpaid;

  bool get isFailed => statusId == PaymentStatuses.failed;

  bool get isRefunded => statusId == PaymentStatuses.refunded;

  bool get isPaid => statusId == PaymentStatuses.paid;

  bool get canPayNow => isUnpaid || isFailed;

  bool get canPayAgain => isRefunded;

  bool get canAttemptPayment => canPayNow || canPayAgain;

  String get formattedAmount => '${amount.toStringAsFixed(2)} $currency';

  bool get hasForeignCharge =>
      chargedAmount != null &&
      chargedCurrency != null &&
      chargedCurrency!.trim().isNotEmpty &&
      chargedCurrency!.toUpperCase() != currency.toUpperCase();

  String? get formattedChargedAmount {
    if (!hasForeignCharge) {
      return null;
    }
    return '${chargedAmount!.toStringAsFixed(2)} ${chargedCurrency!.toUpperCase()}';
  }

  PaymentItem copyWithAppointment({
    DateTime? appointmentStartAt,
    DateTime? appointmentEndAt,
  }) {
    return PaymentItem(
      id: id,
      appointmentId: appointmentId,
      serviceName: serviceName,
      amount: amount,
      currency: currency,
      chargedAmount: chargedAmount,
      chargedCurrency: chargedCurrency,
      exchangeRate: exchangeRate,
      statusId: statusId,
      statusName: statusName,
      methodName: methodName,
      transactionReference: transactionReference,
      createdAt: createdAt,
      paidAt: paidAt,
      appointmentStartAt: appointmentStartAt ?? this.appointmentStartAt,
      appointmentEndAt: appointmentEndAt ?? this.appointmentEndAt,
      failureReason: failureReason,
      refundReason: refundReason,
    );
  }

  bool matchesFilter(PaymentsFilter filter) {
    if (filter == PaymentsFilter.all) {
      return true;
    }
    return statusId == filter.statusId;
  }
}

class StripePaymentIntentResult {
  const StripePaymentIntentResult({
    required this.paymentId,
    required this.clientSecret,
    this.paymentIntentId,
    required this.amount,
    required this.currency,
    required this.chargedAmount,
    required this.stripeCurrency,
    required this.exchangeRate,
    required this.status,
  });

  factory StripePaymentIntentResult.fromJson(Map<String, dynamic> json) {
    return StripePaymentIntentResult(
      paymentId: _readString(json, const ['paymentId', 'PaymentId']),
      clientSecret: _readString(json, const ['clientSecret', 'ClientSecret']),
      paymentIntentId: _readNullableString(
        json,
        const ['paymentIntentId', 'PaymentIntentId'],
      ),
      amount: _toDouble(json['amount'] ?? json['Amount']),
      currency: _readString(json, const ['currency', 'Currency'], fallback: 'KM'),
      chargedAmount: _toDouble(json['chargedAmount'] ?? json['ChargedAmount']),
      stripeCurrency: _readString(
        json,
        const ['stripeCurrency', 'StripeCurrency'],
        fallback: 'eur',
      ),
      exchangeRate: _toDouble(json['exchangeRate'] ?? json['ExchangeRate'], fallback: 1),
      status: _readString(json, const ['status', 'Status']),
    );
  }

  final String paymentId;
  final String clientSecret;
  final String? paymentIntentId;
  final double amount;
  final String currency;
  final double chargedAmount;
  final String stripeCurrency;
  final double exchangeRate;
  final String status;
}

List<Map<String, dynamic>> extractPaymentJsonMaps(Object? data) {
  if (data == null) {
    return const [];
  }

  if (data is List) {
    return data.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  if (data is Map) {
    final map = Map<String, dynamic>.from(data);

    for (final key in const ['items', 'Items', 'data', 'Data']) {
      final value = map[key];
      if (value is List) {
        return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
      }
    }

    final result = map['result'] ?? map['Result'];
    if (result != null) {
      return extractPaymentJsonMaps(result);
    }
  }

  return const [];
}

List<PaymentItem> parsePaymentItems(Object? data) {
  final maps = extractPaymentJsonMaps(data);
  final payments = <PaymentItem>[];

  for (final json in maps) {
    try {
      final payment = PaymentItem.fromJson(json);
      if (payment.id.isNotEmpty) {
        payments.add(payment);
      }
    } catch (error, stackTrace) {
      debugPrint('[PaymentsAPI] Skipped invalid payment: $error');
      debugPrint('[PaymentsAPI] $stackTrace');
    }
  }

  return payments;
}

String describePaymentsResponseShape(Object? data) {
  if (data == null) {
    return 'null';
  }
  if (data is List) {
    return 'List(length=${data.length})';
  }
  if (data is Map) {
    final keys = Map<String, dynamic>.from(data).keys.take(8).join(', ');
    return 'Map(keys=[$keys])';
  }
  return data.runtimeType.toString();
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value != null) {
      final text = value.toString().trim();
      if (text.isNotEmpty) {
        return text;
      }
    }
  }
  return fallback;
}

String? _readNullableString(Map<String, dynamic> json, List<String> keys) {
  final value = _readString(json, keys);
  return value.isEmpty ? null : value;
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _toDouble(Object? value, {double fallback = 0}) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

double? _toNullableDouble(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value.toString());
}

DateTime? _parseDateTime(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.tryParse(value.toString());
}
