import 'package:flutter/material.dart';
import 'core/agent/jinawi_agent.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JinawiApp());
}

class JinawiApp extends StatefulWidget {
  const JinawiApp({super.key});

  @override
  State<JinawiApp> createState() => _JinawiAppState();
}

class _JinawiAppState extends State<JinawiApp> {
  final JinawiAgentController _controller = JinawiAgentController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return JinawiScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Jinawi • Amerta Pasok',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _controller.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
