import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

class BouncerObj extends BodyComponent {
  final Vector2 initialPosition;
  final double width;
  final double height;
  final double restitution;
  final double initialAngle;

  BouncerObj({
    required this.initialPosition,
    this.width = 10,
    this.height = 2,
    this.restitution = 2.0, // High bounciness
    this.initialAngle = 0.0,
  });

  @override
  Body createBody() {
    final shape = PolygonShape()
      ..setAsBoxXY(width / 2, height / 2);
    
    final fixtureDef = FixtureDef(shape, restitution: restitution, friction: 0.2);
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
      angle: initialAngle,
    );
    
    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }
  
  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.orangeAccent
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);

    final rect = Rect.fromCenter(
        center: Offset.zero, width: width, height: height);
    canvas.drawRect(rect, paint);
  }
}
