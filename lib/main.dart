import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'screens/home_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState = AppState();
  await appState.initialize();

  runApp(BurgerHouseApp(appState: appState));
}

class BurgerHouseApp extends StatelessWidget {
  const BurgerHouseApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Burger House',
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
