import 'package:flutter/material.dart';

enum GameMode {
  winning('당첨 (Winning)', '당첨'),
  penalty('벌칙 (Penalty)', '벌칙'),
  shooting('쏘기 (Shooting)', '쏘기'),
  order('순서 (Order)', ''),
  directInput('직접 입력 (Direct Input)', '');

  final String displayName;
  final String defaultText;

  const GameMode(this.displayName, this.defaultText);
}

enum MapTheme {
  pegboard('운명의 수레바퀴', '기본적이고 촘촘한 핀볼 맵입니다.'),
  zigzag('지그재그 협곡', '좌우로 크게 요동치는 맵입니다.'),
  spinner('블랙홀 스피너', '중앙에 회전축이 있는 변동성 높은 맵입니다.'),
  bouncer('점프대 팩토리', '바닥에서 높이 튀어 오르는 반전 맵입니다.');

  final String displayName;
  final String description;

  const MapTheme(this.displayName, this.description);
}

class AppConfig {
  static const int maxBalls = 50;
  
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
