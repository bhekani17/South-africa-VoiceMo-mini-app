import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/momo_theme.dart';
import 'state/app_state.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/shell/main_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MoCreditApp());
}

class MoCreditApp extends StatefulWidget {
  const MoCreditApp({super.key});

  @override
  State<MoCreditApp> createState() => _MoCreditAppState();
}

class _MoCreditAppState extends State<MoCreditApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'MOCREDIT',
        debugShowCheckedModeBanner: false,
        theme: MoMoTheme.darkTheme,
        builder: (context, child) {
          // Strict mobile container constraints
          return Container(
            color: Colors.black,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: child!,
                ),
              ),
            ),
          );
        },
        home: ListenableBuilder(
          listenable: _appState,
          builder: (context, _) {
            if (_appState.isAuthenticated) {
              return const MainNavigationShell();
            } else {
              return const WelcomeScreen();
            }
          },
        ),
      ),
    );
  }
}
