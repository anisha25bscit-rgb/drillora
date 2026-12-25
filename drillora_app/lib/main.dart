import 'package:material_ui/material_ui.dart';

import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'utils/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = await AppStorage.loadAppState();
  runApp(DrilloraApp(appState: appState));
}

class DrilloraApp extends StatelessWidget {
  const DrilloraApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drillora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: WelcomeScreen(appState: appState),
    );
  }
}
