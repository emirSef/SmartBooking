import 'package:flutter_test/flutter_test.dart';
import 'package:smartbooking_admin/core/api/api_config.dart';

void main() {
  test('ApiConfig requires dart-define API_BASE_URL', () {
    expect(
      () => ApiConfig.ensureConfigured(),
      throwsStateError,
    );
  });
}
