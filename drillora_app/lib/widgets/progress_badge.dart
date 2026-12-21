import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ProgressBadge extends StatelessWidget {
  const ProgressBadge({super.key, required this.status});

  final String status;

  static Color colorFor(String status) {
    switch (status) {
      case 'Completed':
        return AppTheme.safe;
      case 'In Progress':
        return AppTheme.warning;
      case 'Not Started':
        return AppTheme.textSecondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color color = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
