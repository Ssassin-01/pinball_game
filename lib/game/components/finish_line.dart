import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:pinball_game/game/components/ball.dart';
import 'package:flutter/material.dart';

class FinishLine extends BodyComponent with ContactCallbacks {
  final Vector2 initialPosition;
  final double width;
  final Function(String) onBallCrossed;
  
  // 이미 통과 처리된 공 방지
  final Set<String> _finishedBalls = {};

  FinishLine({
    required this.initialPosition,
    required this.width,
    required this.onBallCrossed,
  });

  @override
  Body createBody() {
    final shape = EdgeShape()..set(Vector2(-width/2, 0), Vector2(width/2, 0));
    
    final fixtureDef = FixtureDef(shape, isSensor: true); // 센서: 부딪히지 않고 통과하지만 이벤트를 발생시킴
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
      userData: this,
    );
    
    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }
  
  @override
  void render(Canvas canvas) {
     final paint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
      
    // 점선 효과 같은걸 주고 싶지만 기본적으로 실선
    canvas.drawLine(Offset(-width/2, 0), Offset(width/2, 0), paint);
  }

  // 충돌 감지 로직
  @override
  void beginContact(Object other, Contact contact) {
    if (other is PinballBall) {
      // 해당 공이 처음 도달한 것이라면
      if (!_finishedBalls.contains(other.name + other.hashCode.toString())) {
         _finishedBalls.add(other.name + other.hashCode.toString());
         
         // 공을 중지하거나 치우고 싶다면 여기서 제거 예약
         // (Forge2D Contact 콜백 내에서 바로 제거하면 크래시 위험이 있으므로 나중에 제거)
         Future.microtask(() => other.removeFromParent());
         
         // 순번 기록 요청 (이름 추출)
         onBallCrossed(other.name);
      }
    }
  }
}
