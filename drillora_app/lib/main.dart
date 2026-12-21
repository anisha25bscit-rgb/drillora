import 'package:material_ui/material_ui.dart';

import 'data/sample_topics.dart';
import 'models/drill_topic.dart';
import 'screens/checklist_screen.dart';
import 'screens/topic_detail_screen.dart';
import 'screens/topic_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'utils/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final StorageService storage = await StorageService.create();
  final AppState state = await storage.loadAndBind();
  runApp(DrilloraApp(state: state));
}

class DrilloraApp extends StatelessWidget {
  DrilloraApp({super.key, required this.state});

  final AppState state;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Drillora',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: WelcomeScreen(onExplore: _openTopicList),
    );
  }

  void _openTopicList() {
    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => TopicListScreen(
          state: state,
          onTopicTap: _openTopicDetail,
        ),
      ),
    );
  }

  void _openTopicDetail(DrillTopic topic) {
    final int topicId = sampleTopics.indexWhere(
      (DrillTopic item) => item.id == topic.id,
    );
    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => TopicDetailScreen(
          topic: topic,
          topicId: topicId,
          state: state,
          onOpenChecklist: () => _openChecklist(topic, topicId),
        ),
      ),
    );
  }

  void _openChecklist(DrillTopic topic, int topicId) {
    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ChecklistScreen(
          topic: topic,
          topicId: topicId,
          state: state,
        ),
      ),
    );
  }
}
