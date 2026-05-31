class StripeConfig {
  StripeConfig._();

  static const publishableKey = String.fromEnvironment('STRIPE_PUBLISHABLE_KEY');

  static bool get isConfigured => publishableKey.trim().isNotEmpty;

  static void ensureConfigured() {
    if (!isConfigured) {
      throw StateError(
        'STRIPE_PUBLISHABLE_KEY is not set. '
        'Run with --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key_here',
      );
    }
  }
}
