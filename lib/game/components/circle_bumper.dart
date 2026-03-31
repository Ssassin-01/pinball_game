import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

/// 대형 원형 범퍼: 핀보다 3~5배 큰 원형 장애물, 높은 반동
class CircleBumper extends BodyComponent {
  final Vector2 initialPosition;
  final double radius;
  final double restitution;
  final Color color;

  CircleBumper({
    required this.initialPosition,
    this.radius = 3.0,
    this.restitution = 1.0,
    this.color = Colors.amberAccent,
  });

  @override
  Body createBody() {
    final shape = CircleShape()..radius = radius;

    final fixtureDef = FixtureDef(
      shape,
      restitution: restitution,
      friction: 0.1,
    );
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
    );

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void render(Canvas canvas) {
    // 외곽 링 (네온 글로우)
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);

    // 안쪽 빈 공간 (반투명)
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, radius, fillPaint);
    canvas.drawCircle(Offset.zero, radius, ringPaint);

    // 중심점
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, 0.5, dotPaint);
  }
}
