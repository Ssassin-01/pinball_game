import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinball_game/models/app_config.dart';
import 'package:pinball_game/models/game_state.dart';
import 'package:pinball_game/screens/setup_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<GameState>(context, listen: false);
    
    String title = '';
    String subTitle = '';
    List<Widget> contentList = [];

    switch (state.selectedMode) {
      case GameMode.winning:
        final firstPlace = state.finishedBalls.isNotEmpty ? state.finishedBalls.first : '없음';
        final prize = state.customWinText.isNotEmpty ? state.customWinText : GameMode.winning.defaultText;
        title = '🎉 당첨 결과 🎉';
        subTitle = '$firstPlace 님 당첨을 축하합니다!';
        contentList.add(Text(prize, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.yellowAccent)));
        break;
      case GameMode.penalty:
        final lastPlace = state.finishedBalls.isNotEmpty ? state.finishedBalls.last : '없음';
        final penalty = state.customPenaltyText.isNotEmpty ? state.customPenaltyText : GameMode.penalty.defaultText;
        title = '😱 벌칙 결과 😱';
        subTitle = '$lastPlace 님 벌칙 당첨!';
         contentList.add(Text(penalty, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.redAccent)));
        break;
      case GameMode.shooting:
        final shooter = state.finishedBalls.isNotEmpty ? state.finishedBalls.first : '없음'; // 보통 1등이 쏘거나, 특정 순위를 지정할 수 있음 (기본 1등)
        final item = state.customShootText.isNotEmpty ? state.customShootText : GameMode.shooting.defaultText;
        title = '💸 쏘기 결과 💸';
        subTitle = '오늘의 결제자는 $shooter 님!';
        contentList.add(Text(item, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.blueAccent)));
        break;
      case GameMode.order:
        title = '순서 결과';
        subTitle = '1등부터 마지막까지의 전체 순서입니다.';
        contentList = List.generate(state.finishedBalls.length, (index) {
          return ListTile(
            leading: Text('\${index + 1}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
             title: Text(state.finishedBalls[index], style: const TextStyle(fontSize: 20)),
             tileColor: index == 0 ? Colors.amber.withValues(alpha: 0.3) : Colors.transparent,
          );
        });
        break;
      case GameMode.directInput:
        title = '매칭 결과';
        subTitle = '입력하신 조건과 매칭된 최종 결과입니다.';
        contentList = List.generate(state.finishedBalls.length, (index) {
          // 직접 입력 모드의 구체적인 룰을 나중에 보강할 수 있으므로, 임시로 순위를 출력합니다.
          return ListTile(
            leading: Text('\${index + 1}등', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
             title: Text(state.finishedBalls[index], style: const TextStyle(fontSize: 20)),
          );
        });
        break;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('결과 보기')),
      body: Container(
        padding: const EdgeInsets.all(24.0),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text(subTitle, style: const TextStyle(fontSize: 20, color: Colors.white70)),
            const SizedBox(height: 32),
            if (state.selectedMode == GameMode.order || state.selectedMode == GameMode.directInput)
              Expanded(
                child: ListView(
                  children: contentList,
                )
              )
            else
               ...contentList,
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                // 게임 데이터 초기화하고 셋업 뷰로
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const SetupScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              ),
              child: const Text('다시하기', style: TextStyle(fontSize: 20)),
            )
          ],
        ),
      ),
    );
  }
}
