import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinball_game/models/app_config.dart';
import 'package:pinball_game/models/game_state.dart';
import 'package:pinball_game/screens/main_mode_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => GameState())],
      child: const PinballApp(),
    ),
  );
}

class PinballApp extends StatelessWidget {
  const PinballApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neon Drop',
      theme: AppConfig.darkTheme,
      home: const MainModeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
