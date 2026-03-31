import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

class ObstaclePin extends BodyComponent {
  final Vector2 initialPosition;
  final double radius;
  final Color color;

  ObstaclePin({
    required this.initialPosition,
    this.radius = 0.5,
    this.color = Colors.pinkAccent,
  });

  @override
  Body createBody() {
    final shape = CircleShape()..radius = radius;
    
    final fixtureDef = FixtureDef(
      shape, 
      friction: 0.2, 
      restitution: 0.4, // 적당한 튕김력
    );
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
    );
    
    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }
  
  @override
  void render(Canvas canvas) {
     final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
      
     canvas.drawCircle(Offset.zero, radius, paint);
  }
}
