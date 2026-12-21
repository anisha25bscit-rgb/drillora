import 'package:flutter_test/flutter_test.dart';

import 'package:drillora_app/theme/app_theme.dart';
import 'package:drillora_app/widgets/progress_badge.dart';

void main() {
  test('maps topic status to green, orange and grey', () {
    expect(ProgressBadge.colorFor('Completed'), AppTheme.safe);
    expect(ProgressBadge.colorFor('In Progress'), AppTheme.warning);
    expect(ProgressBadge.colorFor('Not Started'), AppTheme.textSecondary);
  });
}
