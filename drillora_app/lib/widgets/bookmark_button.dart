import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.state,
    required this.topicId,
    this.unbookmarkedColor = AppTheme.textSecondary,
  });

  final AppState state;
  final int topicId;
  final Color unbookmarkedColor;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, Widget? child) {
        final bool bookmarked = state.isBookmarked(topicId);
        return IconButton(
          tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark',
          onPressed: () => state.toggleBookmark(topicId),
          icon: Icon(
            bookmarked ? Icons.star : Icons.star_border,
            color: bookmarked ? AppTheme.warning : unbookmarkedColor,
          ),
        );
      },
    );
  }
}
