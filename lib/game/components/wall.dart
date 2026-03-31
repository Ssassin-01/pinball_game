import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

class Wall extends BodyComponent {
  final Vector2 start;
  final Vector2 end;

  Wall({required this.start, required this.end});

  @override
  Body createBody() {
    final shape = EdgeShape()..set(start, end);
    
    final fixtureDef = FixtureDef(shape, friction: 0.3, restitution: 0.5);
    final bodyDef = BodyDef(
      position: Vector2.zero(),
      type: BodyType.static, // 벽은 고정되어 움직이지 않음
    );
    
    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }
  
  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.blueGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
      
    // Forge2D에서는 render가 바디의 원점을 기준으로 그려짐 (position이 (0,0) 이므로 start -> end)
    canvas.drawLine(Offset(start.x, start.y), Offset(end.x, end.y), paint);
  }
}
