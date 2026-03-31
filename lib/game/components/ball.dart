import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

class PinballBall extends BodyComponent {
  final String name;
  final Vector2 initialPosition;
  final double radius;

  late TextComponent _textComponent;

  PinballBall({
    required this.name,
    required this.initialPosition,
    required this.radius,
  });

  @override
  Body createBody() {
    final shape = CircleShape()..radius = radius;
    
    final fixtureDef = FixtureDef(
      shape,
      restitution: 0.5, // 자연스러운 바운스
      density: 1.5,     // 무게감 있는 밀도
      friction: 0.3,    // 자연스럽게 굴러감
    );
    
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.dynamic, // 중력의 영향을 받음
      userData: this, // 충돌 처리를 위해 자기 자신을 데이터로 저장
    );
    
    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }
  
  @override
  void render(Canvas canvas) {
    // 1. 공 외곽선 및 발광 효과
    final paint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 1);
      
    final bgPaint = Paint()..color = Colors.black;
    
    canvas.drawCircle(Offset.zero, radius, bgPaint);
    canvas.drawCircle(Offset.zero, radius, paint);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // 이름 텍스트 추가 (크기에 맞춰 조절)
    _textComponent = TextComponent(
      text: name,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 1.0, // Forge2D 월드 단위 스케일
          fontWeight: FontWeight.bold,
        ),
      ),
      anchor: Anchor.center,
    );
    // 공 컴포넌트 내부 중앙에 배치
    add(_textComponent);
  }
}
