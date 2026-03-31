import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

class SpinnerObj extends BodyComponent {
  final Vector2 initialPosition;
  final double length;
  final double speed;

  late Body _staticCenter;

  SpinnerObj({
    required this.initialPosition,
    this.length = 15,
    this.speed = 5.0, // rad/s
  });

  @override
  Body createBody() {
    // 1. 회전 중심인 보이지 않는 정적 바디
    final centerDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
    );
    _staticCenter = world.createBody(centerDef);

    // 2. 빙빙 도는 막대기 바디
    final shape = PolygonShape()..setAsBoxXY(length / 2, 1.0);
    final fixtureDef = FixtureDef(shape, density: 2.0, restitution: 0.5);
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.dynamic,
    );
    final dynamicBar = world.createBody(bodyDef)..createFixture(fixtureDef);

    // 3. 중심과 막대기를 연결하는 모터 조인트
    final jointDef = RevoluteJointDef()
      ..initialize(_staticCenter, dynamicBar, initialPosition)
      ..enableMotor = true
      ..motorSpeed = speed
      ..maxMotorTorque = 1000.0;
      
    world.createJoint(RevoluteJoint(jointDef));

    return dynamicBar;
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.purpleAccent
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);

    final rect = Rect.fromCenter(
        center: Offset.zero, width: length, height: 2.0);
    canvas.drawRect(rect, paint);
  }
}
