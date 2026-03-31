import 'package:flutter/material.dart';
import 'package:pinball_game/models/app_config.dart';

class GameState extends ChangeNotifier {
  List<String> names = [];
  int ballCount = 5;
  GameMode selectedMode = GameMode.winning;
  MapTheme selectedTheme = MapTheme.pegboard;
  
  // Custom texts
  String customWinText = '';
  String customPenaltyText = '';
  String customShootText = '';
  List<String> customOrderTexts = [];

  // Game tracking
  List<String> finishedBalls = [];
  bool isGameRunning = false;
  double gameSpeed = 1.0;

  void parseNames(String input) {
    names.clear();
    final parts = input.split(',');
    for (var part in parts) {
      if (part.contains('*')) {
        final tuple = part.split('*');
        if (tuple.length == 2) {
          final name = tuple[0].trim();
          final count = int.tryParse(tuple[1].trim()) ?? 1;
          for (var i = 0; i < count; i++) {
            names.add(name);
          }
        }
      } else {
        names.add(part.trim());
      }
    }
    
    names.removeWhere((e) => e.isEmpty);
    
    if (names.length > AppConfig.maxBalls) {
      names = names.sublist(0, AppConfig.maxBalls);
    }
    
    ballCount = names.length;
    notifyListeners();
  }

  void startGame() {
    finishedBalls.clear();
    isGameRunning = true;
    notifyListeners();
  }

  void stopGame() {
    isGameRunning = false;
    notifyListeners();
  }

  void addFinishedBall(String name) {
    if (!finishedBalls.contains(name + "\${finishedBalls.length}")) {
       // We make it unique in case of multiple same names
       finishedBalls.add(name);
       notifyListeners();
    }
  }

  void setSpeed(double speed) {
    gameSpeed = speed;
    notifyListeners();
  }
}
