import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/backend_config.dart';
import 'state/app_state.dart';
import 'theme/design_system_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.initSupabaseIfConfigured();
  final appState = KumendakiState();
  await appState.init();
  runApp(KumendakiApp(state: appState));
}

class KumendakiApp extends StatelessWidget {
  final KumendakiState state;

  const KumendakiApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KUMENDAKI',
      debugShowCheckedModeBanner: false,
      theme: DesignTheme.darkTheme,
      home: state.onboardingCompleted
          ? HomeScreen(state: state)
          : OnboardingScreen(state: state),
    );
  }
}