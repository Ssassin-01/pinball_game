import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinball_game/models/app_config.dart';
import 'package:pinball_game/models/game_state.dart';
import 'package:pinball_game/screens/game_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final TextEditingController _namesController = TextEditingController();
  final TextEditingController _customModeController = TextEditingController();

  @override
  void dispose() {
    _namesController.dispose();
    _customModeController.dispose();
    super.dispose();
  }

  void _startGame(GameState state) {
    state.parseNames(_namesController.text);
    
    if (state.names.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('참가자 이름을 올바르게 입력해주세요. 예: 수박*2, 당근*1')),
      );
      return;
    }

    if (state.selectedMode == GameMode.winning) {
      state.customWinText = _customModeController.text;
    } else if (state.selectedMode == GameMode.penalty) {
      state.customPenaltyText = _customModeController.text;
    } else if (state.selectedMode == GameMode.shooting) {
      state.customShootText = _customModeController.text;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GameState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('상세 설정')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 선택된 모드 상단 표시
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blueAccent),
              ),
              child: Text(
                '[${state.selectedMode.displayName}] 모드 진행',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            const Text('참가자 입력 (예: 홍길동*2, 김철수*1)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _namesController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '이름을 입력하세요',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            if (state.selectedMode == GameMode.winning || state.selectedMode == GameMode.penalty || state.selectedMode == GameMode.shooting) ...[
              Text(
                '${state.selectedMode.displayName} 내용 입력 (선택)', 
                style: const TextStyle(fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _customModeController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '예: 커피 쏘기, 설거지 당번 등',
                ),
              ),
              const SizedBox(height: 20),
            ],

            const Text('맵 테마 선택', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: MapTheme.values.map((theme) {
                return ChoiceChip(
                  label: Text(theme.displayName),
                  selected: state.selectedTheme == theme,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                         state.selectedTheme = theme;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => _startGame(state),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('게임 시작', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}
