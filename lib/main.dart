import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'api_client.dart';
import 'app_state.dart';
import 'theme.dart';
import 'widgets/app_shell.dart';
import 'screens/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN');
  final api = await ApiClient.create();
  final prefs = await SharedPreferences.getInstance();
  final state = AppState(api, prefs);
  await state.loadSession();
  runApp(ChangeNotifierProvider.value(value: state, child: const FinanceApp()));
}

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return MaterialApp(
      title: 'Finance',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: app.themeMode,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.sessionLoading) {
      return const Scaffold(body: Center(child: Text('Loading…')));
    }
    return app.isAuthenticated ? const AppShell() : const LoginScreen();
  }
}
