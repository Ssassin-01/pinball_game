import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinball_game/models/app_config.dart';
import 'package:pinball_game/models/game_state.dart';
import 'package:pinball_game/screens/setup_screen.dart';

class MainModeScreen extends StatelessWidget {
  const MainModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GameState>(context, listen: false);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              // 앱 로고 / 타이틀 영역
              const Center(
                child: Text(
                  'NEON\nDROP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 4.0,
                    height: 1.1,
                    shadows: [
                      Shadow(color: Colors.cyanAccent, blurRadius: 15, offset: Offset(0, 0)),
                      Shadow(color: Colors.blueAccent, blurRadius: 30, offset: Offset(0, 0)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  '핀볼 다이내믹 추첨 시스템',
                  style: TextStyle(color: Colors.grey, fontSize: 16, letterSpacing: 2.0),
                ),
              ),
              const SizedBox(height: 60),

              // 모드 선택 버튼 리스트
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  itemCount: GameMode.values.length,
                  itemBuilder: (context, index) {
                    final mode = GameMode.values[index];
                    return _buildModeCard(context, state, mode);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard(BuildContext context, GameState state, GameMode mode) {
    IconData icon;
    Color glowColor;
    String description;

    switch (mode) {
      case GameMode.winning:
        icon = Icons.emoji_events;
        glowColor = Colors.amberAccent;
        description = '최후의 1인을 선발하는 영광의 무대';
        break;
      case GameMode.penalty:
        icon = Icons.warning_rounded;
        glowColor = Colors.redAccent;
        description = '꼴찌 1명을 골라내는 아찔한 서바이벌';
        break;
      case GameMode.shooting:
        icon = Icons.local_cafe;
        glowColor = Colors.greenAccent;
        description = '누가 커피를 쏠 것인가? 한 명의 희생자 찾기';
        break;
      case GameMode.order:
        icon = Icons.format_list_numbered;
        glowColor = Colors.cyanAccent;
        description = '모두의 순위를 공정하게 정렬';
        break;
      case GameMode.directInput:
        icon = Icons.edit_note;
        glowColor = Colors.purpleAccent;
        description = '순위별로 내가 직접 커스텀하는 당첨 방식';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: InkWell(
        onTap: () {
          state.selectedMode = mode;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SetupScreen()),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: glowColor.withValues(alpha: 0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: glowColor.withValues(alpha: 0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: glowColor.withValues(alpha: 0.1),
                ),
                child: Icon(icon, color: glowColor, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.displayName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white54, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
