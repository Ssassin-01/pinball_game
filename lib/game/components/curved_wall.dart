import 'dart:math';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

/// S자 커브 벽: 여러 개의 짧은 EdgeShape 세그먼트를 연결한 곡선 벽
class CurvedWall extends BodyComponent {
  final Vector2 startPoint;
  final Vector2 endPoint;
  final double curvature; // 양수 = 오른쪽으로 볼록, 음수 = 왼쪽으로 볼록
  final int segments;
  final Color color;

  late List<Vector2> _points;

  CurvedWall({
    required this.startPoint,
    required this.endPoint,
    this.curvature = 20.0,
    this.segments = 8,
    this.color = Colors.blueGrey,
  });

  List<Vector2> _generateCurvePoints() {
    final points = <Vector2>[];
    final dx = endPoint.x - startPoint.x;
    final dy = endPoint.y - startPoint.y;
    final midX = (startPoint.x + endPoint.x) / 2;
    final midY = (startPoint.y + endPoint.y) / 2;

    // 법선 벡터 계산 (곡선 방향)
    final len = sqrt(dx * dx + dy * dy);
    final nx = -dy / len;
    final ny = dx / len;

    // 제어점 (베지에 곡선의 중간 제어점)
    final cpX = midX + nx * curvature;
    final cpY = midY + ny * curvature;

    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      // 2차 베지에 곡선
      final x = (1 - t) * (1 - t) * startPoint.x +
          2 * (1 - t) * t * cpX +
          t * t * endPoint.x;
      final y = (1 - t) * (1 - t) * startPoint.y +
          2 * (1 - t) * t * cpY +
          t * t * endPoint.y;
      points.add(Vector2(x, y));
    }
    return points;
  }

  @override
  Body createBody() {
    _points = _generateCurvePoints();

    final bodyDef = BodyDef(
      position: Vector2.zero(),
      type: BodyType.static,
    );

    final body = world.createBody(bodyDef);

    // 각 세그먼트를 EdgeShape로 추가
    for (int i = 0; i < _points.length - 1; i++) {
      final edge = EdgeShape()..set(_points[i], _points[i + 1]);
      body.createFixture(FixtureDef(edge, friction: 0.3, restitution: 0.4));
    }

    return body;
  }

  @override
  void render(Canvas canvas) {
    if (_points.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 1);

    final path = Path();
    path.moveTo(_points[0].x, _points[0].y);
    for (int i = 1; i < _points.length; i++) {
      path.lineTo(_points[i].x, _points[i].y);
    }
    canvas.drawPath(path, paint);
  }
}
