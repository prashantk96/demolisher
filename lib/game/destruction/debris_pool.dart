import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../models/material_type.dart';
import '../physics/physics_filter.dart';

/// Pooled simplified Forge2D rubble piece spawned when structural blocks break.
class DebrisPiece extends BodyComponent {
  DebrisPiece({
    required this.spawnPos,
    required this.initialVelocity,
    required this.halfSize,
    required this.materialType,
    required this.onRecycled,
    this.lifeSeconds = 11.0,
  }) : spec = MaterialCatalog.of(materialType),
       super(renderBody: false, priority: 1);

  final Vector2 spawnPos;
  final Vector2 initialVelocity;
  final Vector2 halfSize;
  final MaterialType materialType;
  final MaterialSpec spec;
  final void Function(DebrisPiece piece) onRecycled;
  double lifeSeconds;
  bool collected = false;
  double _age = 0;

  @override
  Body createBody() {
    final rng = math.Random();
    final body = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: spawnPos.clone(),
        rotation: Rot.fromAngle(rng.nextDouble() * math.pi),
        linearVelocity: initialVelocity.clone(),
        angularVelocity: (rng.nextDouble() - 0.5) * 9.0,
        linearDamping: 0.25,
        angularDamping: 0.3,
        userData: this,
      ),
    );
    body.createShape(
      Polygon.box(halfSize.x, halfSize.y),
      ShapeDef(
        density: spec.density * 0.75,
        material: SurfaceMaterial(
          friction: spec.friction + 0.1,
          restitution: spec.restitution,
        ),
        filter: PhysicsFilters.debris(),
        userData: this,
      ),
    );
    return body;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (collected || _age >= lifeSeconds) {
      collected = true;
      onRecycled(this);
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final fade = ((lifeSeconds - _age) / 1.5).clamp(0.0, 1.0);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: halfSize.x * 2,
      height: halfSize.y * 2,
    );
    canvas.drawRect(
      rect,
      Paint()..color = spec.baseColor.withValues(alpha: fade * spec.baseColor.a),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = spec.strokeColor.withValues(alpha: fade * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.03,
    );
  }
}

/// Manages active debris count limits per graphics preset to prevent physics lag.
class DebrisManager {
  DebrisManager({required this.maxActive});

  int maxActive;
  final List<DebrisPiece> _active = [];

  int get activeCount => _active.length;

  void spawnBurst({
    required Component parent,
    required Vector2 origin,
    required MaterialType materialType,
    required int count,
    Vector2? baseVelocity,
  }) {
    final rng = math.Random();
    for (var i = 0; i < count; i++) {
      if (_active.length >= maxActive) {
        final oldest = _active.removeAt(0);
        oldest.collected = true;
        oldest.removeFromParent();
      }
      final s = materialType == MaterialType.glass
          ? 0.12 + rng.nextDouble() * 0.10
          : 0.16 + rng.nextDouble() * 0.16;
      final vel = (baseVelocity ?? Vector2.zero()).clone()
        ..add(Vector2((rng.nextDouble() - 0.5) * 7.0, -1.5 - rng.nextDouble() * 4.5));
      late final DebrisPiece piece;
      piece = DebrisPiece(
        spawnPos: origin + Vector2((rng.nextDouble() - 0.5) * 0.7, (rng.nextDouble() - 0.5) * 0.5),
        initialVelocity: vel,
        halfSize: Vector2(s, s * (0.55 + rng.nextDouble() * 0.45)),
        materialType: materialType,
        onRecycled: (p) => _active.remove(p),
      );
      _active.add(piece);
      parent.add(piece);
    }
  }

  /// Collects settled rubble pieces near the recycling zone or bucket.
  List<MaterialType> collectNear(Vector2 center, double radius) {
    final collected = <MaterialType>[];
    final r2 = radius * radius;
    _active.removeWhere((p) {
      if (p.collected || !p.isMounted) return true;
      if (p.body.position.distanceToSquared(center) <= r2) {
        p.collected = true;
        collected.add(p.materialType);
        p.removeFromParent();
        return true;
      }
      return false;
    });
    return collected;
  }

  void clear() {
    for (final p in _active) {
      p.collected = true;
      p.removeFromParent();
    }
    _active.clear();
  }
}
