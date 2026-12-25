import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.appState,
    required this.topicKey,
    this.iconSize = 26,
    this.minSize = 44,
  });

  final AppState appState;
  final int topicKey;
  final double iconSize;
  final double minSize;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final bookmarked = appState.isBookmarked(topicKey);
        return SizedBox(
          width: minSize,
          height: minSize,
          child: IconButton(
            onPressed: () => appState.toggleBookmark(topicKey),
            icon: Icon(
              bookmarked ? Icons.star_rounded : Icons.star_border_rounded,
              size: iconSize,
            ),
            color: bookmarked ? AppColors.warning : AppColors.textSecondary,
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark topic',
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(
              width: minSize,
              height: minSize,
            ),
          ),
        );
      },
    );
  }
}
