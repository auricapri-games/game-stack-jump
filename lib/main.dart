import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import 'ds/app_colors.dart';
import 'ds/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ConsentService.load();
  runApp(const GameStackJumpApp());
}

class GameStackJumpApp extends StatelessWidget {
  const GameStackJumpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stack Jump',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      color: AppColors.background,
      home: const SplashScreen(),
    );
  }
}
