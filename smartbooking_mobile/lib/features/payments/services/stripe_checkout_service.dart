import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import '../../../core/stripe/stripe_config.dart';
import '../models/payment_models.dart';

class StripeCheckoutService {
  Future<void> presentPaymentSheet({
    required String clientSecret,
    required String merchantName,
  }) async {
    if (!StripeConfig.isConfigured) {
      throw StripeCheckoutException(PaymentDemoMessages.stripeNotConfigured);
    }

    if (!StripeConfig.isInitialized) {
      final initialized = await StripeConfig.initialize();
      if (!initialized) {
        throw StripeCheckoutException(PaymentDemoMessages.stripeNotConfigured);
      }
    }

    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: merchantName,
        style: ThemeMode.system,
      ),
    );

    try {
      await Stripe.instance.presentPaymentSheet();
    } on StripeException catch (error) {
      if (error.error.code == FailureCode.Canceled) {
        throw const StripeCheckoutCancelledException();
      }

      if (kDebugMode) {
        debugPrint('[StripeCheckout] Payment failed: ${error.error.message}');
      }

      throw StripeCheckoutException(
        error.error.localizedMessage ?? 'Payment could not be completed.',
      );
    }
  }
}

class StripeCheckoutException implements Exception {
  StripeCheckoutException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StripeCheckoutCancelledException implements Exception {
  const StripeCheckoutCancelledException();
}
