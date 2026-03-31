import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:pinball_game/models/app_config.dart';
import 'package:pinball_game/game/components/obstacle_pin.dart';
import 'package:pinball_game/game/components/bouncer.dart';
import 'package:pinball_game/game/components/spinner.dart';
import 'package:pinball_game/game/components/wall.dart';
import 'package:pinball_game/game/components/triangle_bumper.dart';
import 'package:pinball_game/game/components/circle_bumper.dart';
import 'package:pinball_game/game/components/chevron_gate.dart';


class MapBuilder {
  final Forge2DGame game;

  MapBuilder(this.game);

  Future<void> _add(BodyComponent c) async => game.world.add(c);

  /// 직선 벽 세그먼트들로 트랙 벽면 생성
  Future<void> _trackWalls(List<Vector2> left, List<Vector2> right) async {
    for (int i = 0; i < left.length - 1; i++) {
      await _add(Wall(start: left[i], end: left[i + 1]));
    }
    for (int i = 0; i < right.length - 1; i++) {
      await _add(Wall(start: right[i], end: right[i + 1]));
    }
  }

  /// 트랙 안에 엇갈림 핀 그리드 배치 (벽에서 최소 5유닛 떨어진)
  Future<void> _pinGrid(double startY, double leftX, double rightX, int rows,
      double spacingY,
      {Color color = Colors.pinkAccent, double spacingX = 8.0}) async {
    for (int r = 0; r < rows; r++) {
      final y = startY + r * spacingY;
      final offset = (r % 2 == 0) ? 0.0 : spacingX / 2;
      double x = leftX + 5 + offset;
      while (x < rightX - 4) {
        await _add(
            ObstaclePin(initialPosition: Vector2(x, y), color: color));
        x += spacingX;
      }
    }
  }

  Future<void> buildMap(
      MapTheme theme, double worldWidth, double worldHeight) async {
    switch (theme) {
      case MapTheme.pegboard:
        await _buildPegboardDeluxe(worldWidth, worldHeight);
        break;
      case MapTheme.zigzag:
        await _buildZigzagCanyon(worldWidth, worldHeight);
        break;
      case MapTheme.spinner:
        await _buildSpinnerArena(worldWidth, worldHeight);
        break;
      case MapTheme.bouncer:
        await _buildBounceFactory(worldWidth, worldHeight);
        break;
    }
  }

  // ================================================================
  //  맵 1: 페그보드 디럭스
  //  컨셉: 클래식 핀볼 — 넓고 곧은 트랙에 촘촘한 핀 + 삼각형 분기점
  //  트랙 폭: 80 유닛 전체 직선
  // ================================================================
  Future<void> _buildPegboardDeluxe(double ww, double wh) async {
    const lx = -40.0; // 좌측 벽 X
    const rx = 40.0;  // 우측 벽 X

    // ── 트랙 벽면 ──
    await _trackWalls([
      Vector2(lx, 0),
      Vector2(lx, wh - 200),
      Vector2(-60, wh - 100), // 하단 확장 (깔때기 연결)
    ], [
      Vector2(rx, 0),
      Vector2(rx, wh - 200),
      Vector2(60, wh - 100),
    ]);

    // ── 구간 1: 넓은 핀 그리드 (y 40~240) ──
    await _pinGrid(40, lx, rx, 24, 8.5, color: Colors.pinkAccent);

    // ── 구간 2: 삼각형 분기점 (공을 3갈래로 분리) ──
    await _add(TriangleBumper(
        initialPosition: Vector2(0, 260), sideLength: 14, color: Colors.cyanAccent));
    await _add(TriangleBumper(
        initialPosition: Vector2(-22, 260), sideLength: 8));
    await _add(TriangleBumper(
        initialPosition: Vector2(22, 260), sideLength: 8));

    // ── 구간 3: 핀 그리드 계속 (y 290~460) ──
    await _pinGrid(290, lx, rx, 20, 8.5, color: Colors.pinkAccent);

    // ── 구간 4: 중간 삼각 + 대형 범퍼 ──
    await _add(TriangleBumper(
        initialPosition: Vector2(-18, 480), sideLength: 10));
    await _add(TriangleBumper(
        initialPosition: Vector2(18, 480), sideLength: 10));
    // 범퍼 3개 (삼각 아래에서 공을 흩뜨림)
    await _add(CircleBumper(
        initialPosition: Vector2(-25, 510), radius: 3.0, color: Colors.amberAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(0, 510), radius: 3.0, color: Colors.amberAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(25, 510), radius: 3.0, color: Colors.amberAccent));

    // ── 구간 5: 촘촘한 핀 그리드 (y 540~720) ──
    await _pinGrid(540, lx, rx, 22, 8.0, color: Colors.tealAccent);

    // ── 구간 6: 거대 중앙 삼각 ──
    await _add(TriangleBumper(
        initialPosition: Vector2(0, 740), sideLength: 16, color: Colors.cyanAccent));

    // ── 구간 7: 최종 핀 밀집 (y 770~960) ──
    await _pinGrid(770, lx, rx, 24, 8.0, color: Colors.pinkAccent);
  }

  // ================================================================
  //  맵 2: 지그재그 협곡
  //  컨셉: S자 레이싱 서킷 — 트랙이 좌우로 크게 요동치며,
  //         코너에만 범퍼가 있고, 직선구간에 쉐브론/핀이 있음
  //  트랙 폭: 60 유닛, 센터가 좌우로 이동
  // ================================================================
  Future<void> _buildZigzagCanyon(double ww, double wh) async {
    const hw = 30.0; // half-width of track

    // 트랙 중심의 Y별 X 좌표
    // (centerX, y) 순서
    // 직선 → 오른쪽으로 이동 → 직선 → 왼쪽으로 이동 → 반복
    final leftWall = <Vector2>[
      Vector2(0 - hw, 0),       // (1) 중앙 출발
      Vector2(0 - hw, 180),     // (2) 직선 끝
      Vector2(25 - hw, 330),    // (3) 오른쪽 전환
      Vector2(25 - hw, 480),    // (4) 오른쪽 직선 끝
      Vector2(-25 - hw, 630),   // (5) 왼쪽 전환
      Vector2(-25 - hw, 780),   // (6) 왼쪽 직선 끝
      Vector2(0 - hw, 930),     // (7) 중앙 복귀
      Vector2(0 - hw, 1050),    // (8) 하단
    ];
    final rightWall = <Vector2>[
      Vector2(0 + hw, 0),
      Vector2(0 + hw, 180),
      Vector2(25 + hw, 330),
      Vector2(25 + hw, 480),
      Vector2(-25 + hw, 630),
      Vector2(-25 + hw, 780),
      Vector2(0 + hw, 930),
      Vector2(0 + hw, 1050),
    ];
    await _trackWalls(leftWall, rightWall);

    // ── 직선 1 (y 40~170, center=0): 핀 ──
    await _pinGrid(40, -25, 25, 10, 14, color: Colors.cyanAccent);

    // ── 코너 1 (y 180~330, 오른쪽으로): 외곽 범퍼 ──
    await _add(CircleBumper(
        initialPosition: Vector2(-10, 230), radius: 3.5, color: Colors.orangeAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(5, 280), radius: 3.0, color: Colors.orangeAccent));

    // ── 직선 2 (y 340~470, center=25): 쉐브론 ──
    await _add(ChevronGate(initialPosition: Vector2(10, 370)));
    await _add(ChevronGate(initialPosition: Vector2(35, 400)));
    await _add(ChevronGate(initialPosition: Vector2(10, 430)));
    await _add(ChevronGate(initialPosition: Vector2(35, 460)));

    // ── 코너 2 (y 480~630, 왼쪽으로): 외곽 범퍼 ──
    await _add(CircleBumper(
        initialPosition: Vector2(35, 530), radius: 3.5, color: Colors.orangeAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(15, 580), radius: 3.0, color: Colors.orangeAccent));

    // ── 직선 3 (y 640~770, center=-25): 핀 + 쉐브론 ──
    await _pinGrid(640, -50, 0, 5, 14, color: Colors.cyanAccent);
    await _add(ChevronGate(initialPosition: Vector2(-40, 720)));
    await _add(ChevronGate(initialPosition: Vector2(-15, 750)));

    // ── 코너 3 (y 780~930, 중앙으로): 범퍼 ──
    await _add(CircleBumper(
        initialPosition: Vector2(-40, 830), radius: 3.5, color: Colors.orangeAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(-15, 880), radius: 3.0, color: Colors.orangeAccent));

    // ── 직선 4 (y 940~1040, center=0): 마지막 핀 ──
    await _pinGrid(940, -25, 25, 8, 12, color: Colors.cyanAccent);
  }

  // ================================================================
  //  맵 3: 블랙홀 스피너 아레나
  //  컨셉: 좁은 복도 → 넓은 방(스피너) → 좁은 복도 반복
  //  좁은 통로 폭 40, 넓은 방 폭 100
  // ================================================================
  Future<void> _buildSpinnerArena(double ww, double wh) async {
    // 벽면: 좁음 → 넓음 → 좁음 → 넓음 → 좁음 → 넓음 → 끝
    final leftWall = <Vector2>[
      // 복도 1
      Vector2(-20, 0),
      Vector2(-20, 130),
      // 방 1 (확장)
      Vector2(-50, 170),
      Vector2(-50, 370),
      // 복도 2
      Vector2(-20, 410),
      Vector2(-20, 510),
      // 방 2 (확장)
      Vector2(-50, 550),
      Vector2(-50, 750),
      // 복도 3
      Vector2(-20, 790),
      Vector2(-20, 870),
      // 방 3 (확장)
      Vector2(-50, 910),
      Vector2(-50, 1050),
    ];
    final rightWall = <Vector2>[
      Vector2(20, 0),
      Vector2(20, 130),
      Vector2(50, 170),
      Vector2(50, 370),
      Vector2(20, 410),
      Vector2(20, 510),
      Vector2(50, 550),
      Vector2(50, 750),
      Vector2(20, 790),
      Vector2(20, 870),
      Vector2(50, 910),
      Vector2(50, 1050),
    ];
    await _trackWalls(leftWall, rightWall);

    // ── 복도 1 (y 10~120): 작은 핀 ──
    await _pinGrid(15, -15, 15, 8, 14, color: Colors.cyanAccent);

    // ── 방 1 (y 180~360): 대형 스피너 ──
    await _add(SpinnerObj(
        initialPosition: Vector2(0, 260), length: 55, speed: 5.0));
    // 방의 좌/우에 작은 범퍼
    await _add(CircleBumper(
        initialPosition: Vector2(-35, 220), radius: 3.0, color: Colors.redAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(35, 220), radius: 3.0, color: Colors.redAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(-35, 320), radius: 3.0, color: Colors.redAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(35, 320), radius: 3.0, color: Colors.redAccent));

    // ── 복도 2 (y 420~500): 핀 ──
    await _pinGrid(420, -15, 15, 6, 14, color: Colors.purpleAccent);

    // ── 방 2 (y 560~740): 쌍 스피너 (반대 방향) ──
    await _add(SpinnerObj(
        initialPosition: Vector2(-20, 640), length: 35, speed: -8.0));
    await _add(SpinnerObj(
        initialPosition: Vector2(20, 640), length: 35, speed: 8.0));
    await _add(CircleBumper(
        initialPosition: Vector2(0, 580), radius: 4.0, color: Colors.amberAccent));
    await _add(CircleBumper(
        initialPosition: Vector2(0, 720), radius: 4.0, color: Colors.amberAccent));

    // ── 복도 3 (y 800~860): 핀 ──
    await _pinGrid(800, -15, 15, 4, 14, color: Colors.cyanAccent);

    // ── 방 3 (y 920~1040): 거대 스피너 + 삼각 ──
    await _add(SpinnerObj(
        initialPosition: Vector2(0, 970), length: 60, speed: -4.0));
    await _add(TriangleBumper(
        initialPosition: Vector2(-30, 940), sideLength: 8, color: Colors.greenAccent));
    await _add(TriangleBumper(
        initialPosition: Vector2(30, 940), sideLength: 8, color: Colors.greenAccent));
    await _add(TriangleBumper(
        initialPosition: Vector2(0, 1020), sideLength: 10, color: Colors.greenAccent));
  }

  // ================================================================
  //  맵 4: 점프대 팩토리
  //  컨셉: V자 바운서로 공을 튕겨 올림 — 극적 역전의 장
  //  벽에서 선반이 튀어나오는 들쭉날쭉 트랙
  // ================================================================
  Future<void> _buildBounceFactory(double ww, double wh) async {
    // 들쭉날쭉 벽면: 좌우 벽이 번갈아 안쪽으로 돌출
    final leftWall = <Vector2>[
      Vector2(-35, 0),
      Vector2(-35, 100),
      Vector2(-15, 150),   // 좌 벽 돌출
      Vector2(-15, 280),
      Vector2(-35, 330),   // 복귀
      Vector2(-35, 430),
      Vector2(-15, 480),   // 좌 벽 돌출
      Vector2(-15, 610),
      Vector2(-35, 660),   // 복귀
      Vector2(-35, 760),
      Vector2(-15, 810),   // 좌 벽 돌출
      Vector2(-15, 920),
      Vector2(-35, 960),   // 복귀
      Vector2(-50, 1050),
    ];
    final rightWall = <Vector2>[
      Vector2(35, 0),
      Vector2(35, 150),
      Vector2(35, 220),   // 우 벽은 여기서 정상
      Vector2(15, 270),    // 우 벽 돌출
      Vector2(15, 380),
      Vector2(35, 430),    // 복귀
      Vector2(35, 530),
      Vector2(15, 580),    // 우 벽 돌출
      Vector2(15, 710),
      Vector2(35, 760),    // 복귀
      Vector2(35, 860),
      Vector2(15, 910),    // 우 벽 돌출
      Vector2(15, 1000),
      Vector2(50, 1050),
    ];
    await _trackWalls(leftWall, rightWall);

    // ── V자 바운서 구간 1 (y 60~100) ──
    await _add(BouncerObj(
        initialPosition: Vector2(-20, 60), width: 25, height: 4,
        initialAngle: 0.4, restitution: 1.5));
    await _add(BouncerObj(
        initialPosition: Vector2(20, 60), width: 25, height: 4,
        initialAngle: -0.4, restitution: 1.5));

    // 좌벽 돌출 구간 (y 150~280): 좁은 곳에 핀
    await _pinGrid(160, -10, 30, 6, 14, color: Colors.amberAccent);

    // ── V자 바운서 구간 2 (y 310) ──
    await _add(BouncerObj(
        initialPosition: Vector2(-20, 310), width: 25, height: 4,
        initialAngle: 0.4, restitution: 1.5));
    await _add(BouncerObj(
        initialPosition: Vector2(20, 310), width: 25, height: 4,
        initialAngle: -0.4, restitution: 1.5));

    // 다이아몬드 장애물
    await _add(BouncerObj(
        initialPosition: Vector2(0, 370), width: 12, height: 12,
        initialAngle: 0.785, restitution: 1.0));

    // ── V자 바운서 구간 3 (y 450) ──
    await _add(BouncerObj(
        initialPosition: Vector2(-20, 450), width: 25, height: 4,
        initialAngle: 0.4, restitution: 1.5));
    await _add(BouncerObj(
        initialPosition: Vector2(20, 450), width: 25, height: 4,
        initialAngle: -0.4, restitution: 1.5));

    // 좁은 구간에 핀
    await _pinGrid(500, -10, 30, 4, 14, color: Colors.amberAccent);

    // ── V자 바운서 구간 4 (역방향 ^) ──
    await _add(BouncerObj(
        initialPosition: Vector2(-18, 620), width: 22, height: 4,
        initialAngle: -0.5, restitution: 1.5));
    await _add(BouncerObj(
        initialPosition: Vector2(18, 620), width: 22, height: 4,
        initialAngle: 0.5, restitution: 1.5));

    // 다이아몬드
    await _add(BouncerObj(
        initialPosition: Vector2(0, 690), width: 12, height: 12,
        initialAngle: 0.785, restitution: 1.0));

    // ── V자 바운서 구간 5 (y 770) ──
    await _add(BouncerObj(
        initialPosition: Vector2(-20, 770), width: 25, height: 4,
        initialAngle: 0.4, restitution: 1.5));
    await _add(BouncerObj(
        initialPosition: Vector2(20, 770), width: 25, height: 4,
        initialAngle: -0.4, restitution: 1.5));

    // 최하단 핀 + 삼각
    await _add(TriangleBumper(
        initialPosition: Vector2(0, 850), sideLength: 10));
    await _pinGrid(870, -30, 30, 8, 12, color: Colors.purpleAccent);
  }
}
