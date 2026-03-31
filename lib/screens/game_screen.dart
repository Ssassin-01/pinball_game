import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinball_game/models/game_state.dart';
import 'package:pinball_game/game/pinball_game.dart';
import 'package:pinball_game/screens/result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late PinballLotteryGame _game;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = Provider.of<GameState>(context, listen: false);
      _game = PinballLotteryGame(state: state, onGameFinished: () {
        if (mounted) {
           Navigator.pushReplacement(
             context,
             MaterialPageRoute(builder: (context) => const ResultScreen()),
           );
        }
      });
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GameState>(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 탑 스코어 보드 및 배속 UI 컨트롤
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              color: Colors.black,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        tooltip: '뒤로가기',
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.selectedMode.displayName,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _speedButton(state, 1.0, 'x1'),
                      const SizedBox(width: 8),
                      _speedButton(state, 1.5, 'x1.5'),
                      const SizedBox(width: 8),
                      _speedButton(state, 2.0, 'x2'),
                      const SizedBox(width: 8),
                      _speedButton(state, 3.0, 'x3'),
                    ],
                  ),
                ],
              ),
            ),
            // 중앙 핀볼 게임 및 오버레이 스택
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: GameWidget(game: _game),
                  ),
                  // 통과한 순위 리스트 (결과가 있을 때만 바닥에 오버레이)
                  if (state.finishedBalls.isNotEmpty)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 90,
                        color: Colors.black.withValues(alpha: 0.8), // 투명도를 주어 뒤쪽 핀볼이 살짝 보이게
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: state.finishedBalls.length,
                          itemBuilder: (context, index) {
                            return Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withValues(alpha: 0.2),
                                border: Border.all(color: Colors.greenAccent),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}등: ${state.finishedBalls[index]}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _speedButton(GameState state, double speed, String label) {
    final isSelected = state.gameSpeed == speed;
    return GestureDetector(
      onTap: () {
        state.setSpeed(speed);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blueAccent : Colors.grey[800],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
             color: isSelected ? Colors.white : Colors.grey,
             fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
