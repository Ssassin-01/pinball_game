import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

/// 삼각형 디바이더: 공을 좌/우로 갈라보내는 정삼각형 장애물
class TriangleBumper extends BodyComponent {
  final Vector2 initialPosition;
  final double sideLength;
  final double restitution;
  final Color color;

  TriangleBumper({
    required this.initialPosition,
    this.sideLength = 6.0,
    this.restitution = 0.7,
    this.color = Colors.cyanAccent,
  });

  @override
  Body createBody() {
    final half = sideLength / 2;
    final h = sideLength * 0.866; // sqrt(3)/2

    final shape = PolygonShape()
      ..set([
        Vector2(0, -h / 2),       // 꼭대기
        Vector2(-half, h / 2),    // 왼쪽 아래
        Vector2(half, h / 2),     // 오른쪽 아래
      ]);

    final fixtureDef = FixtureDef(
      shape,
      restitution: restitution,
      friction: 0.3,
    );
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
    );

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void render(Canvas canvas) {
    final half = sideLength / 2;
    final h = sideLength * 0.866;

    final path = Path()
      ..moveTo(0, -h / 2)
      ..lineTo(-half, h / 2)
      ..lineTo(half, h / 2)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);

    canvas.drawPath(path, paint);

    // 외곽 글로우
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.3
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 4);
    canvas.drawPath(path, glowPaint);
  }
}
