import 'package:flutter/material.dart';

import 'constants/app_theme.dart';
import 'screens/splash_screen.dart';

class EvArkApp extends StatelessWidget {
  const EvArkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EvArk',
      theme: AppTheme.light(),
      home: const SplashScreen(),
    );
  }
}
