import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class StripeConfig {
  StripeConfig._();

  static const publishableKey = String.fromEnvironment('STRIPE_PUBLISHABLE_KEY');

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static bool get hasPublishableKey => publishableKey.trim().isNotEmpty;

  static bool get isValidPublishableKey {
    final key = publishableKey.trim();
    return key.startsWith('pk_test_') || key.startsWith('pk_live_');
  }

  /// Key is present and uses a publishable (not secret) prefix.
  static bool get isConfigured => hasPublishableKey && isValidPublishableKey;

  static Future<bool> initialize() async {
    if (_initialized) {
      return true;
    }

    _logConfiguredStatus();

    if (!hasPublishableKey) {
      _initialized = false;
      return false;
    }

    if (!isValidPublishableKey) {
      _initialized = false;
      if (kDebugMode) {
        debugPrint(
          '[StripeConfig] Stripe initialization failed: invalid key format '
          '(expected pk_test_ or pk_live_, never sk_)',
        );
      }
      return false;
    }

    try {
      Stripe.publishableKey = publishableKey.trim();
      await Stripe.instance.applySettings();
      _initialized = true;
      if (kDebugMode) {
        debugPrint('[StripeConfig] Stripe initialized successfully');
      }
      return true;
    } catch (error, stackTrace) {
      _initialized = false;
      if (kDebugMode) {
        debugPrint(
          '[StripeConfig] Stripe initialization failed: '
          '${error.runtimeType} ${_firstLine(error)}',
        );
        debugPrint('$stackTrace');
      }
      return false;
    }
  }

  static void _logConfiguredStatus() {
    if (!kDebugMode) {
      return;
    }

    debugPrint('[StripeConfig] publishable key configured: $hasPublishableKey');
  }

  static String _firstLine(Object error) {
    final text = error.toString();
    final lineBreak = text.indexOf('\n');
    return lineBreak == -1 ? text : text.substring(0, lineBreak);
  }
}
