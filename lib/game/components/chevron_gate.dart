import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

/// 쉐브론/화살 게이트: >>>> 모양의 사선 장애물
/// 하나의 ">" 형태 쐐기를 구현
class ChevronGate extends BodyComponent {
  final Vector2 initialPosition;
  final double armLength;
  final double initialAngle; // 전체 회전각
  final double restitution;
  final Color color;

  ChevronGate({
    required this.initialPosition,
    this.armLength = 5.0,
    this.initialAngle = 0.0,
    this.restitution = 0.6,
    this.color = Colors.cyanAccent,
  });

  @override
  Body createBody() {
    // 꺽쇠 ">" 모양: 위쪽 팔 + 아래쪽 팔
    final halfArm = armLength / 2;
    final tipX = halfArm * 0.7; // 뾰족한 끝

    final topArm = EdgeShape()..set(
      Vector2(-tipX, -halfArm),
      Vector2(tipX, 0),
    );
    final bottomArm = EdgeShape()..set(
      Vector2(tipX, 0),
      Vector2(-tipX, halfArm),
    );

    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
      angle: initialAngle,
    );

    final body = world.createBody(bodyDef);
    body.createFixture(FixtureDef(topArm, restitution: restitution, friction: 0.2));
    body.createFixture(FixtureDef(bottomArm, restitution: restitution, friction: 0.2));

    return body;
  }

  @override
  void render(Canvas canvas) {
    final halfArm = armLength / 2;
    final tipX = halfArm * 0.7;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);

    // 위쪽 팔
    canvas.drawLine(Offset(-tipX, -halfArm), Offset(tipX, 0), paint);
    // 아래쪽 팔
    canvas.drawLine(Offset(tipX, 0), Offset(-tipX, halfArm), paint);
  }
}
