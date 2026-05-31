import 'package:flutter_test/flutter_test.dart';

import 'package:smartbooking_mobile/core/theme/app_theme.dart';

void main() {
  test('AppTheme light theme is configured', () {
    final theme = AppTheme.light();
    expect(theme.scaffoldBackgroundColor, AppTheme.surface);
  });
}
