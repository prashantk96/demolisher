import 'dart:math' as math;
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../core/constants.dart';
import '../../models/material_type.dart';
import '../../models/mission_model.dart';
import 'structural_component.dart';

class GeneratedBuilding {
  GeneratedBuilding({required this.components, required this.totalDemolishable});
  final List<StructuralComponent> components;
  final int totalDemolishable;
}

/// Deterministic seeded procedural building generator using real Forge2D WeldJoints.
/// Starts components asleep so structures never self-collapse before gameplay begins.
class ProceduralBuildingGenerator {
  const ProceduralBuildingGenerator();

  GeneratedBuilding generate({
    required Forge2DWorld world,
    required MissionDefinition mission,
    required void Function(StructuralComponent c) onComponentDestroyed,
    double originX = 11.5,
  }) {
    final rng = math.Random(mission.seed);
    final components = <StructuralComponent>[];
    final gy = GameConstants.groundY;

    const colW = 0.42;
    const bayW = 2.85;
    const floorH = 2.45;
    const slabH = 0.34;
    final rooms = mission.rooms.clamp(2, 4);
    final floors = mission.floors.clamp(2, 5);
    final totalW = rooms * bayW + colW;

    // 1. Concrete foundation strip
    final foundation = StructuralComponent(
      initialPos: Vector2(originX, gy - 0.22),
      halfWidth: totalW * 0.52,
      halfHeight: 0.22,
      materialType: MaterialType.concrete,
      role: StructuralRole.foundation,
      isStaticAnchor: true,
      onDestroyed: onComponentDestroyed,
    );
    components.add(foundation);

    final primary = mission.primaryMaterial;
    final secondary = primary == MaterialType.brick
        ? MaterialType.wood
        : (primary == MaterialType.steel ? MaterialType.concrete : MaterialType.brick);

    // 2. Build floors upward with columns, walls, windows, doors & floor slabs
    final startX = originX - (rooms * bayW) * 0.5;
    for (var f = 0; f < floors; f++) {
      final floorBaseY = gy - 0.44 - f * (floorH + slabH);

      // Vertical load-bearing columns
      for (var c = 0; c <= rooms; c++) {
        final cx = startX + c * bayW;
        final mat = (f == 0 && mission.difficulty >= 4) ? MaterialType.steel : MaterialType.concrete;
        components.add(
          StructuralComponent(
            initialPos: Vector2(cx, floorBaseY - floorH * 0.5),
            halfWidth: colW * 0.5,
            halfHeight: floorH * 0.5,
            materialType: mat,
            role: StructuralRole.column,
            onDestroyed: onComponentDestroyed,
          ),
        );
      }

      // Infill bay walls, doors & glass windows
      for (var r = 0; r < rooms; r++) {
        final bx = startX + (r + 0.5) * bayW;
        final isDoor = f == 0 && r == 0;
        final isWindow = !isDoor && rng.nextDouble() < 0.65;
        if (isDoor) {
          components.add(
            StructuralComponent(
              initialPos: Vector2(bx, floorBaseY - 0.95),
              halfWidth: 0.55,
              halfHeight: 0.95,
              materialType: MaterialType.wood,
              role: StructuralRole.door,
              onDestroyed: onComponentDestroyed,
            ),
          );
        } else if (isWindow) {
          // Lower parapet wall + glass window pane above
          components.add(
            StructuralComponent(
              initialPos: Vector2(bx, floorBaseY - 0.42),
              halfWidth: (bayW - colW - 0.12) * 0.5,
              halfHeight: 0.42,
              materialType: primary,
              role: StructuralRole.wall,
              onDestroyed: onComponentDestroyed,
            ),
          );
          components.add(
            StructuralComponent(
              initialPos: Vector2(bx, floorBaseY - 1.48),
              halfWidth: (bayW - colW - 0.35) * 0.5,
              halfHeight: 0.62,
              materialType: MaterialType.glass,
              role: StructuralRole.window,
              onDestroyed: onComponentDestroyed,
            ),
          );
        } else {
          components.add(
            StructuralComponent(
              initialPos: Vector2(bx, floorBaseY - floorH * 0.48),
              halfWidth: (bayW - colW - 0.12) * 0.5,
              halfHeight: floorH * 0.48,
              materialType: (r + f).isEven ? primary : secondary,
              role: StructuralRole.wall,
              onDestroyed: onComponentDestroyed,
            ),
          );
        }
      }

      // Floor / ceiling concrete slab segments spanning bays
      final slabY = floorBaseY - floorH - slabH * 0.5;
      for (var r = 0; r < rooms; r++) {
        final bx = startX + (r + 0.5) * bayW;
        components.add(
          StructuralComponent(
            initialPos: Vector2(bx, slabY),
            halfWidth: (bayW + 0.25) * 0.5,
            halfHeight: slabH * 0.5,
            materialType: f == floors - 1 && mission.primaryMaterial == MaterialType.wood
                ? MaterialType.wood
                : (f == floors - 1 ? MaterialType.steel : MaterialType.concrete),
            role: f == floors - 1 ? StructuralRole.roof : StructuralRole.slab,
            onDestroyed: onComponentDestroyed,
          ),
        );
      }
    }

    // 3. Rooftop mechanical penthouse / decorative parapet
    final roofTopY = gy - 0.44 - floors * (floorH + slabH);
    components.add(
      StructuralComponent(
        initialPos: Vector2(originX - 0.8, roofTopY - 0.55),
        halfWidth: 0.65,
        halfHeight: 0.55,
        materialType: MaterialType.steel,
        role: StructuralRole.decorative,
        onDestroyed: onComponentDestroyed,
      ),
    );
    components.add(
      StructuralComponent(
        initialPos: Vector2(originX + 1.0, roofTopY - 0.4),
        halfWidth: 0.55,
        halfHeight: 0.4,
        materialType: MaterialType.brick,
        role: StructuralRole.decorative,
        onDestroyed: onComponentDestroyed,
      ),
    );

    // 4. Optional protected neighbouring building for Precision/Protect missions
    if (mission.hasProtectedStructure) {
      final nx = originX + totalW * 0.5 + 3.4;
      components.add(
        StructuralComponent(
          initialPos: Vector2(nx, gy - 2.1),
          halfWidth: 1.4,
          halfHeight: 2.1,
          materialType: MaterialType.concrete,
          role: StructuralRole.protectedNeighbor,
          onDestroyed: onComponentDestroyed,
        ),
      );
    }

    final demolishable = components
        .where((c) => c.role != StructuralRole.foundation && c.role != StructuralRole.protectedNeighbor)
        .length;

    return GeneratedBuilding(components: components, totalDemolishable: demolishable);
  }

  /// Connects adjacent mounted structural components using Forge2D WeldJoints.
  void connectJoints(Forge2DWorld world, List<StructuralComponent> components) {
    final pWorld = world.physicsWorld;
    for (var i = 0; i < components.length; i++) {
      final a = components[i];
      if (!a.isMounted || a.role == StructuralRole.protectedNeighbor) continue;
      for (var j = i + 1; j < components.length; j++) {
        final b = components[j];
        if (!b.isMounted || b.role == StructuralRole.protectedNeighbor) continue;
        if (a.isStaticAnchor && b.isStaticAnchor) continue;

        final dx = (a.body.position.x - b.body.position.x).abs();
        final dy = (a.body.position.y - b.body.position.y).abs();
        final touchX = a.halfWidth + b.halfWidth;
        final touchY = a.halfHeight + b.halfHeight;

        if (dx <= touchX + 0.16 && dy <= touchY + 0.16) {
          final overlapX = touchX - dx;
          final overlapY = touchY - dy;
          if (overlapX > -0.14 && overlapY > -0.14 && (overlapX > 0.12 || overlapY > 0.12)) {
            final mid = (a.body.position + b.body.position) * 0.5;
            final localA = a.body.localPoint(mid);
            final localB = b.body.localPoint(mid);
            final joint = pWorld.createWeldJoint(
              WeldJointDef(
                bodyA: a.body,
                bodyB: b.body,
                localAnchorA: localA,
                localAnchorB: localB,
                linearHertz: 14,
                angularHertz: 10,
                linearDampingRatio: 0.7,
                angularDampingRatio: 0.7,
              ),
            );
            a.attachedJoints.add(joint);
            b.attachedJoints.add(joint);
          }
        }
      }
    }
  }
}
