import 'package:flutter/material.dart';

enum CheckoutPaymentMethod {
  stripeSandbox,
  paypal,
}

extension CheckoutPaymentMethodLabel on CheckoutPaymentMethod {
  String get label {
    switch (this) {
      case CheckoutPaymentMethod.stripeSandbox:
        return 'Stripe Sandbox';
      case CheckoutPaymentMethod.paypal:
        return 'PayPal (Coming Soon)';
    }
  }

  IconData get icon {
    switch (this) {
      case CheckoutPaymentMethod.stripeSandbox:
        return Icons.credit_card_rounded;
      case CheckoutPaymentMethod.paypal:
        return Icons.account_balance_wallet_outlined;
    }
  }

  bool get isEnabled {
    switch (this) {
      case CheckoutPaymentMethod.stripeSandbox:
        return true;
      case CheckoutPaymentMethod.paypal:
        return false;
    }
  }
}

enum CheckoutSubmitResult {
  stripePaymentSubmitted,
  stripeDemoNotice,
  stripeCancelled,
  paypalUnavailable,
}
