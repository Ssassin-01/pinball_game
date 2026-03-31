import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:pinball_game/models/app_config.dart';
import 'package:pinball_game/game/components/obstacle_pin.dart';
import 'package:pinball_game/game/components/bouncer.dart';
import 'package:pinball_game/game/components/spinner.dart';
import 'package:pinball_game/game/components/wall.dart';

class MapBuilder {
  final Forge2DGame game;

  MapBuilder(this.game);

  Future<void> buildMap(MapTheme theme, double worldWidth, double worldHeight) async {
    switch (theme) {
      case MapTheme.pegboard:
        await _buildPegboardExtreme(worldWidth, worldHeight);
        break;
      case MapTheme.zigzag:
        await _buildZigzagCanyon(worldWidth, worldHeight);
        break;
      case MapTheme.spinner:
        await _buildBlackholeComplex(worldWidth, worldHeight);
        break;
      case MapTheme.bouncer:
        await _buildBounceFactory(worldWidth, worldHeight);
        break;
    }
  }

  // 1. 운명의 수레바퀴 엑스트림 (상단은 빽빽, 하단으로 갈수록 무자비한 난이도)
  Future<void> _buildPegboardExtreme(double worldWidth, double worldHeight) async {
    double currentY = 50.0;
    while(currentY < worldHeight - 200) {
      // 기존보다 1.5배 밀도를 높인 벌집 핀 구조
      int cols = 10;
      double offsetX = -worldWidth / 2 + 5;
      for (int col = 0; col < cols; col++) {
        if (currentY % 60 == 0 && col % 3 == 0) continue; 
        final pin = ObstaclePin(initialPosition: Vector2(offsetX + (col * 8.5), currentY), color: Colors.pinkAccent);
        await game.world.add(pin);
      }
      currentY += 15.0; // Y간격도 더 촘촘하게
      
      cols = 9;
      offsetX = -worldWidth / 2 + 10;
      for (int col = 0; col < cols; col++) {
        final pin = ObstaclePin(initialPosition: Vector2(offsetX + (col * 8.5), currentY), color: Colors.pinkAccent);
        await game.world.add(pin);
      }
      currentY += 15.0;
      
      // 중간중간 거대한 다이아몬드 스플리터와 미친 회전 풍차 섞기
      if (currentY % 180 < 30) {
         await game.world.add(BouncerObj(initialPosition: Vector2(-30, currentY), width: 14, height: 14, initialAngle: 0.785, restitution: 1.2));
         await game.world.add(BouncerObj(initialPosition: Vector2(30, currentY), width: 14, height: 14, initialAngle: 0.785, restitution: 1.2));
         await game.world.add(SpinnerObj(initialPosition: Vector2(0, currentY), length: 25, speed: 10.0));
         currentY += 40;
      }
    }
  }

  // 2. 지그재그 협곡 (거대한 V/W자 형태의 좁은 미로 터널)
  Future<void> _buildZigzagCanyon(double worldWidth, double worldHeight) async {
    double currentY = 50.0;
    bool side = true;
    while(currentY < worldHeight - 200) {
      if (side) {
        final platform = Wall(start: Vector2(-worldWidth/2, currentY), end: Vector2(worldWidth/2 - 20, currentY + 35));
        await game.world.add(platform);
        // 바운서 추가 배치
        await game.world.add(BouncerObj(initialPosition: Vector2(0, currentY + 15), width: 20, height: 3, initialAngle: 0.4, restitution: 1.5));
        currentY += 60;
      } else {
        final platform = Wall(start: Vector2(worldWidth/2, currentY), end: Vector2(-worldWidth/2 + 20, currentY + 35));
        await game.world.add(platform);
        await game.world.add(BouncerObj(initialPosition: Vector2(0, currentY + 15), width: 20, height: 3, initialAngle: -0.4, restitution: 1.5));
        currentY += 60;
      }
      side = !side;
      
      // 코너를 도는 순간 미친듯이 돌아가는 무자비한 풍차
      if (currentY % 180 < 50) {
        await game.world.add(SpinnerObj(initialPosition: Vector2(side ? worldWidth/2 - 15 : -worldWidth/2 + 15, currentY), length: 25, speed: side ? -15.0 : 15.0));
        // 반대편에는 다이아몬드 지뢰
        await game.world.add(BouncerObj(initialPosition: Vector2(side ? -worldWidth/2 + 20 : worldWidth/2 - 20, currentY + 20), width: 10, height: 10, initialAngle: 0.785, restitution: 1.5));
      }
    }
  }

  // 3. 블랙홀 스피너 콤플렉스
  Future<void> _buildBlackholeComplex(double worldWidth, double worldHeight) async {
    double currentY = 60.0;
    while(currentY < worldHeight - 150) {
       // 중앙 초대형 및 중형 스피너 연속 배치
       await game.world.add(SpinnerObj(initialPosition: Vector2(-20, currentY), length: 25, speed: -12.0));
       await game.world.add(SpinnerObj(initialPosition: Vector2(20, currentY), length: 25, speed: 12.0));
       
       // 가로막는 무의미한 핀들
       await game.world.add(ObstaclePin(initialPosition: Vector2(-10, currentY + 30), color: Colors.cyanAccent));
       await game.world.add(ObstaclePin(initialPosition: Vector2(10, currentY + 30), color: Colors.cyanAccent));
       
       // 사이드 벽쪽 바운서
       await game.world.add(BouncerObj(initialPosition: Vector2(-worldWidth/2 + 10, currentY + 40), width: 20, height: 3, initialAngle: 1.0, restitution: 1.8));
       await game.world.add(BouncerObj(initialPosition: Vector2(worldWidth/2 - 10, currentY + 40), width: 20, height: 3, initialAngle: -1.0, restitution: 1.8));

       currentY += 90;
    }
  }

  // 4. 점프대 팩토리 (초고탄성 지옥)
  Future<void> _buildBounceFactory(double worldWidth, double worldHeight) async {
    double currentY = 50.0;
    while(currentY < worldHeight - 100) {
      // 가운데 V자 형태의 무자비한 고탄성 바운서
      await game.world.add(BouncerObj(initialPosition: Vector2(-25, currentY), width: 35, height: 6, initialAngle: 0.4, restitution: 2.5));
      await game.world.add(BouncerObj(initialPosition: Vector2(25, currentY), width: 35, height: 6, initialAngle: -0.4, restitution: 2.5));
      currentY += 60;
      
      // 그 아래를 받치는 ^ 형태 통로 (역방향 튕김 유발)
      await game.world.add(BouncerObj(initialPosition: Vector2(-20, currentY), width: 25, height: 6, initialAngle: -0.6, restitution: 2.5));
      await game.world.add(BouncerObj(initialPosition: Vector2(20, currentY), width: 25, height: 6, initialAngle: 0.6, restitution: 2.5));
      
      // 정중앙 다이아몬드 거대 장애물
      await game.world.add(BouncerObj(initialPosition: Vector2(0, currentY + 35), width: 20, height: 20, initialAngle: 0.785, restitution: 2.5));

      // 맵 끝자락에 통곡의 핀 도배
      await game.world.add(ObstaclePin(initialPosition: Vector2(-40, currentY + 50), color: Colors.amberAccent));
      await game.world.add(ObstaclePin(initialPosition: Vector2(40, currentY + 50), color: Colors.amberAccent));

      currentY += 100;
    }
  }
}
