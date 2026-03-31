import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:pinball_game/models/game_state.dart';
import 'package:pinball_game/game/components/ball.dart';
import 'package:pinball_game/game/components/wall.dart';
import 'package:pinball_game/game/components/finish_line.dart';
import 'package:pinball_game/game/maps/map_builder.dart';

class PinballLotteryGame extends Forge2DGame with PanDetector {
  final GameState state;
  final VoidCallback onGameFinished;

  // ---- 카메라 모드 상태 ----
  // _userPanning: 사용자가 실제로 손가락을 움직여 드래그 중인 경우에만 true
  //   (onPanDown만으로는 true가 되지 않음 — 반드시 onPanUpdate가 와야 활성화)
  bool _userPanning = false;
  bool _isDraggingMinimap = false;
  double _manualCameraY = 50.0;   // 수동 드래그 시 사용할 카메라 Y 좌표
  double _returnTimer = 0.0;      // 드래그 끝난 뒤 자동 복귀까지 카운트다운
  static const double _returnDelay = 2.0; // 손을 뗀 후 2초 뒤 자동 추적 복귀
  bool _waitingToReturn = false;   // 손을 뗐지만 아직 복귀 전인 상태

  // 맵 세로 길이
  final double worldHeight = 1200.0;

  PinballLotteryGame({required this.state, required this.onGameFinished})
      : super(gravity: Vector2(0, 20.0), zoom: 10.0);

  @override
  Color backgroundColor() => const Color(0xFF0F172A);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera.viewfinder.position = Vector2(0, 50);
    camera.viewfinder.zoom = 5.0;

    final screenSize = size;
    final worldWidth = screenSize.x / camera.viewfinder.zoom;

    // 좌우 벽
    await world.add(Wall(start: Vector2(-worldWidth / 2, -100), end: Vector2(-worldWidth / 2, worldHeight - 60)));
    await world.add(Wall(start: Vector2(worldWidth / 2, -100), end: Vector2(worldWidth / 2, worldHeight - 60)));

    // 깔때기
    await world.add(Wall(start: Vector2(-worldWidth / 2, worldHeight - 60), end: Vector2(-15, worldHeight)));
    await world.add(Wall(start: Vector2(worldWidth / 2, worldHeight - 60), end: Vector2(15, worldHeight)));

    // 골라인
    await world.add(FinishLine(
      initialPosition: Vector2(0, worldHeight),
      width: 28,
      onBallCrossed: (ballName) {
        state.addFinishedBall(ballName);
        if (state.finishedBalls.length >= state.ballCount) {
          onGameFinished();
        }
      },
    ));

    // 맵 장애물
    final mapBuilder = MapBuilder(this);
    await mapBuilder.buildMap(state.selectedTheme, worldWidth, worldHeight);

    // 공 스폰
    _spawnBalls(worldWidth);

    // 미니맵
    camera.viewport.add(MinimapComponent(this));

    state.startGame();
  }

  void _spawnBalls(double worldWidth) async {
    final double spawnY = 5.0;
    for (int i = 0; i < state.names.length; i++) {
      final xShift = (i % 7) * 4.0 - 12.0;
      await world.add(PinballBall(
        name: state.names[i],
        initialPosition: Vector2(xShift, spawnY - (i * 4.0)),
        radius: 1.5,
      ));
    }
  }

  // ============================================================
  //  선두 공의 Y 좌표 가져오기
  // ============================================================
  double _getLeadingBallY() {
    final balls = world.children.whereType<PinballBall>();
    if (balls.isEmpty) return 50.0;
    return balls.map((b) => b.body.position.y).reduce((a, b) => a > b ? a : b);
  }

  // ============================================================
  //  update — 가장 중요한 카메라 갱신 로직
  // ============================================================
  @override
  void update(double dt) {
    super.update(dt * state.gameSpeed);

    // 손을 뗀 후 _returnDelay 초가 지나면 자동 추적으로 복귀
    if (_waitingToReturn) {
      _returnTimer += dt;
      if (_returnTimer >= _returnDelay) {
        _waitingToReturn = false;
        _returnTimer = 0.0;
      }
    }

    // ---- 어떤 모드인지 결정 ----
    // 1) 사용자가 지금 드래그 중이면 → 수동 카메라
    // 2) 손을 뗐지만 아직 복귀 대기 중이면 → 수동 카메라 유지 (마지막 위치)
    // 3) 그 외 → 자동으로 선두 공 추적
    if (_userPanning) {
      // 수동 드래그 중: 카메라를 사용자가 원하는 곳으로 즉시 이동
      camera.viewfinder.position = Vector2(0, _manualCameraY);
    } else if (_waitingToReturn) {
      // 손을 뗐지만 아직 복귀 전: 마지막 위치 고정
      camera.viewfinder.position = Vector2(0, _manualCameraY);
    } else {
      // ★ 자동 추적 모드: 선두 공을 따라감 ★
      final targetY = _getLeadingBallY().clamp(50.0, worldHeight - 50.0);
      final currentY = camera.viewfinder.position.y;
      // Lerp = 0.15 → 약 6~7프레임이면 목표에 거의 도달 (체감상 빠르고 부드러움)
      final newY = currentY + (targetY - currentY) * 0.15;
      camera.viewfinder.position = Vector2(0, newY);
    }
  }

  // ============================================================
  //  PanDetector 콜백들
  // ============================================================
  @override
  void onPanDown(DragDownInfo info) {
    // onPanDown = 손가락을 화면에 대는 순간.
    // 여기서 절대 _userPanning = true 로 만들지 않는다!
    // (단순 탭에도 호출되므로 카메라가 멈추는 원인이었음)
    //
    // 미니맵 영역인지만 사전 판별한다.
    final pos = info.eventPosition.widget;
    if (pos.x > size.x - 60 && pos.y < 280) {
      _isDraggingMinimap = true;
      // 미니맵은 즉시 반응해야 하므로 바로 활성화
      _userPanning = true;
      _waitingToReturn = false;
      _handleMinimapInput(pos.y - 10);
    } else {
      _isDraggingMinimap = false;
      // 아직 _userPanning은 false — onPanUpdate에서 활성화
    }
  }

  @override
  void onPanStart(DragStartInfo info) {
    // 드래그 시작 시점 — 하지만 아직 실제 움직임은 아님
    // 미니맵이 아닌 경우 여기서도 아직 활성화하지 않음
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    // ★ 손가락이 실제로 움직인 경우에만 드래그 모드 진입 ★
    if (_isDraggingMinimap) {
      _userPanning = true;
      _waitingToReturn = false;
      final pos = info.eventPosition.widget;
      _handleMinimapInput(pos.y - 10);
    } else {
      // 첫 진입 시 현재 카메라 위치를 기준으로 시작
      if (!_userPanning) {
        _manualCameraY = camera.viewfinder.position.y;
      }
      _userPanning = true;
      _waitingToReturn = false;

      // 드래그 이동량 → 카메라 이동 (반대 방향)
      final dy = info.delta.global.y / camera.viewfinder.zoom;
      _manualCameraY -= dy * 2.5; // 감도 2.5배
      _manualCameraY = _manualCameraY.clamp(50.0, worldHeight - 50.0);
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    _userPanning = false;
    _isDraggingMinimap = false;
    _waitingToReturn = true;
    _returnTimer = 0.0;
  }

  @override
  void onPanCancel() {
    _userPanning = false;
    _isDraggingMinimap = false;
    // 취소 시에는 즉시 자동 추적 복귀
    _waitingToReturn = false;
  }

  void _handleMinimapInput(double localY) {
    final mapHeight = 250.0;
    final clampedLocalY = localY.clamp(0.0, mapHeight);
    final scaleY = worldHeight / mapHeight;
    _manualCameraY = (clampedLocalY * scaleY).clamp(50.0, worldHeight - 50.0);
  }
}

class MinimapComponent extends PositionComponent {
  final PinballLotteryGame gameRef;
  final double mapWidth = 20.0;
  final double mapHeight = 250.0;

  MinimapComponent(this.gameRef);

  @override
  void onGameResize(Vector2 gameSize) {
    super.onGameResize(gameSize);
    size = Vector2(mapWidth, mapHeight);
    position = Vector2(gameSize.x - mapWidth - 10, 10);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // PositionComponent 특성상 canvas(0,0)는 현재 position에 위치합니다.
    
    // 미니맵 배경 영역
    final rect = Rect.fromLTWH(0, 0, mapWidth, mapHeight);
    final bgPaint = Paint()..color = Colors.black.withValues(alpha: 0.6);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(5)), bgPaint);
    
    // 실제 월드의 분모 비율
    final double scaleY = mapHeight / gameRef.worldHeight;
    final screenSize = gameRef.camera.viewport.size;
    
    // 현재 보고 있는 카메라 시야각 사각형 칠하기
    final cameraWorldHeight = screenSize.y / gameRef.camera.viewfinder.zoom;
    final cameraY = gameRef.camera.viewfinder.position.y; 
    final cameraTopY = cameraY - (cameraWorldHeight / 2);
    
    final viewRect = Rect.fromLTWH(
       0,
       (cameraTopY * scaleY).clamp(0.0, mapHeight),
       mapWidth,
       (cameraWorldHeight * scaleY).clamp(0.0, mapHeight)
    );
    final viewPaint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(RRect.fromRectAndRadius(viewRect, const Radius.circular(3)), viewPaint);
    
    // 시뮬레이션 중인 모든 공 위치 점으로 맵핑
    final balls = gameRef.world.children.whereType<PinballBall>();
    final ballPaint = Paint()..color = Colors.pinkAccent;
    for (final ball in balls) {
      final ballY = ball.body.position.y;
      final mapBallY = (ballY * scaleY).clamp(0.0, mapHeight - 3.0);
      canvas.drawCircle(Offset(mapWidth / 2, mapBallY), 2.0, ballPaint);
    }
  }
}
