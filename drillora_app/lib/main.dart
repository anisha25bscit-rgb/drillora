import 'package:material_ui/material_ui.dart';

import 'data/sample_topics.dart';
import 'models/drill_topic.dart';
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
  runApp(DrilloraApp(state: state, storage: storage));
}

class DrilloraApp extends StatefulWidget {
  const DrilloraApp({super.key, required this.state, this.storage});

  final AppState state;
  final StorageService? storage;

  @override
  State<DrilloraApp> createState() => _DrilloraAppState();
}

class _DrilloraAppState extends State<DrilloraApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void dispose() {
    widget.storage?.unbind();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Drillora',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: WelcomeScreen(onExplore: _openTopicList),
    );
  }

  void _openTopicList() {
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => TopicListScreen(
          state: widget.state,
          onTopicTap: _openTopicDetail,
        ),
      ),
    );
  }

  void _openTopicDetail(DrillTopic topic) {
    final int topicId = sampleTopics.indexWhere(
      (DrillTopic item) => item.id == topic.id,
    );
    _navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => TopicDetailScreen(
          topic: topic,
          topicId: topicId,
          state: widget.state,
        ),
      ),
    );
  }
}
