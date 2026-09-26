import 'package:flutter/material.dart';

import 'core/theme/app_input_theme.dart';
import 'login_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(inputDecorationTheme: AppInputTheme.decorationTheme),
      home: const LoginPage(),
    );
  }
}
