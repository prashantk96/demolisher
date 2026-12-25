import 'dart:math' as math;
import 'dart:ui';
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../models/machine_model.dart';
import '../../models/material_type.dart';
import '../destruction/debris_pool.dart';
import '../particles/particle_system.dart';
import '../physics/physics_filter.dart';
import 'heavy_machine_base.dart';
import 'machine_controls.dart';

/// Playable Wrecking Ball Crane with rotating boom, adjustable cable, and heavy
/// momentum-based Forge2D swinging iron ball.
class WreckingCraneMachine extends HeavyMachineBase {
  WreckingCraneMachine({
    required this.world,
    required this.spawnPos,
    required this.particles,
    super.powerMultiplier,
    super.speedMultiplier,
    super.fuelEfficiencyMultiplier,
    super.durabilityMultiplier,
    super.headlightsEnabled,
  }) : super(
         machineType: MachineType.wreckingCrane,
         spec: MachineCatalog.byType(MachineType.wreckingCrane),
         priority: 6,
       ) {
    maxFuel = spec.fuelCapacity;
    fuel = maxFuel;
    maxHealth = spec.baseDurability * durabilityMultiplier;
    health = maxHealth;
  }

  final Forge2DWorld world;
  final Vector2 spawnPos;
  final DemolitionParticleSystem particles;

  late Body _base;
  late Body _boomTip;
  late Body _ball;
  late DistanceJoint _cable;
  double _boomAngle = -0.95;
  double _cableLen = 5.6;

  @override
  Vector2 get focusPoint => _base.position + Vector2(2.8, -3.5);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _base = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: spawnPos.clone(),
        fixedRotation: true,
        linearDamping: 6.0,
        userData: this,
      ),
    );
    _base.createShape(
      Polygon.box(1.9, 0.8),
      ShapeDef(
        density: 6.0,
        material: SurfaceMaterial(friction: 0.95),
        filter: PhysicsFilters.machine(group: -12),
      ),
    );

    _boomTip = world.createBody(
      BodyDef(type: BodyType.kinematic, position: _computeBoomTip()),
    );

    _ball = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: _computeBoomTip() + Vector2(0, _cableLen),
        linearDamping: 0.08,
        isBullet: true,
        userData: this,
      ),
    );
    _ball.createShape(
      Circle(radius: 0.72),
      ShapeDef(
        density: 12.0 * powerMultiplier,
        material: SurfaceMaterial(friction: 0.4, restitution: 0.25),
        filter: PhysicsFilters.attachment(group: -12),
        enableHitEvents: true,
        userData: this,
      ),
    );
    _cable = world.physicsWorld.createDistanceJoint(
      DistanceJointDef(
        bodyA: _boomTip,
        bodyB: _ball,
        length: _cableLen,
        maxLength: _cableLen,
        minLength: 1.5,
        enableLimit: true,
      ),
    );
  }

  Vector2 _computeBoomTip() =>
      _base.position + Vector2(0.8 + math.cos(_boomAngle) * 10.5, -1.1 + math.sin(_boomAngle) * 10.5);

  @override
  void resetToSpawn(Vector2 newPos) {
    _base.setTransform(newPos, const Rot.identity());
    _base.linearVelocity = Vector2.zero();
    _boomAngle = -0.95;
    _cableLen = 5.6;
    final tip = _computeBoomTip();
    _boomTip.setTransform(tip, const Rot.identity());
    _ball.setTransform(tip + Vector2(0, _cableLen), const Rot.identity());
    _ball.linearVelocity = Vector2.zero();
  }

  @override
  void applyInput(MachineControlInput input, double dt) {
    final s = input.sensitivity * speedMultiplier;
    if (fuel > 0) {
      if (input.driveAxis.abs() > 0.01) {
        _base.linearVelocity = Vector2(input.driveAxis * 3.2 * s, _base.linearVelocity.y);
        consumeFuel(spec.fuelBurnRate * 0.4 * dt);
      }
      if (input.boomAxis.abs() > 0.01) {
        _boomAngle = (_boomAngle - input.boomAxis * 0.65 * s * dt).clamp(-1.42, -0.35);
      }
      if (input.stickAxis.abs() > 0.01) {
        _cableLen = (_cableLen + input.stickAxis * 3.2 * s * dt).clamp(2.5, 9.5);
        _cable.length = _cableLen;
      }
      if (input.activate) {
        // Swing ball powerfully forward!
        _ball.applyLinearImpulse(Vector2(28.0 * powerMultiplier * dt * 10, 0));
        particles.emitExhaust(_base.position + Vector2(-1.4, -1.5));
        consumeFuel(spec.fuelBurnRate * 0.35 * dt);
      }
    }
    _boomTip.setTransform(_computeBoomTip(), const Rot.identity());
  }

  @override
  void render(Canvas canvas) {
    final pos = _base.position;
    final pivot = pos + Vector2(0.8, -1.1);
    final tip = _computeBoomTip();

    // Tracks & cab
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(pos.x, pos.y + 0.42), width: 3.8, height: 0.72), const Radius.circular(0.32)),
      Paint()..color = const Color(0xFF1A1D22),
    );
    canvas.drawRect(Rect.fromCenter(center: Offset(pos.x - 0.1, pos.y - 0.65), width: 2.9, height: 1.35), Paint()..color = const Color(0xFFD98A12));
    canvas.drawRect(Rect.fromLTWH(pos.x - 1.6, pos.y - 1.0, 0.7, 0.8), Paint()..color = const Color(0xFF282D35));

    // Lattice steel boom
    canvas.drawLine(
      Offset(pivot.x, pivot.y),
      Offset(tip.x, tip.y),
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 0.44
        ..strokeCap = StrokeCap.round,
    );
    // Steel cable
    final bp = _ball.position;
    canvas.drawLine(
      Offset(tip.x, tip.y),
      Offset(bp.x, bp.y),
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..strokeWidth = 0.08,
    );
    // Heavy cast-iron wrecking ball
    canvas.drawCircle(Offset(bp.x, bp.y), 0.72, Paint()..color = const Color(0xFF1E242C));
    canvas.drawCircle(Offset(bp.x - 0.2, bp.y - 0.22), 0.2, Paint()..color = const Color(0xFF64748B));
  }

  @override
  void onRemove() {
    if (_cable.isValid) _cable.destroy();
    if (_ball.isValid) world.destroyBody(_ball);
    if (_boomTip.isValid) world.destroyBody(_boomTip);
    if (_base.isValid) world.destroyBody(_base);
    super.onRemove();
  }
}

/// Playable Bulldozer with movable blade for pushing rubble & ramming lower walls.
class BulldozerMachine extends HeavyMachineBase {
  BulldozerMachine({
    required this.world,
    required this.spawnPos,
    required this.particles,
    required this.debris,
    super.powerMultiplier,
    super.speedMultiplier,
    super.fuelEfficiencyMultiplier,
    super.durabilityMultiplier,
    super.headlightsEnabled,
  }) : super(
         machineType: MachineType.bulldozer,
         spec: MachineCatalog.byType(MachineType.bulldozer),
         priority: 6,
       ) {
    maxFuel = spec.fuelCapacity;
    fuel = maxFuel;
  }

  final Forge2DWorld world;
  final Vector2 spawnPos;
  final DemolitionParticleSystem particles;
  final DebrisManager debris;

  late Body _body;
  double _bladeLift = 0;

  @override
  Vector2 get focusPoint => _body.position + Vector2(1.0, -0.8);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _body = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: spawnPos.clone(),
        fixedRotation: true,
        linearDamping: 4.0,
        userData: this,
      ),
    );
    _body.createShape(
      Polygon.box(1.75, 0.72),
      ShapeDef(
        density: 6.2 * powerMultiplier,
        material: SurfaceMaterial(friction: 0.95),
        filter: PhysicsFilters.machine(group: -13),
        enableHitEvents: true,
        userData: this,
      ),
    );
  }

  @override
  void resetToSpawn(Vector2 newPos) {
    _body.setTransform(newPos, const Rot.identity());
    _body.linearVelocity = Vector2.zero();
  }

  @override
  void applyInput(MachineControlInput input, double dt) {
    final s = input.sensitivity * speedMultiplier;
    if (fuel > 0) {
      if (input.driveAxis.abs() > 0.01) {
        _body.linearVelocity = Vector2(input.driveAxis * 6.4 * s, _body.linearVelocity.y);
        consumeFuel(spec.fuelBurnRate * 0.55 * dt);
        particles.emitDust(_body.position + Vector2(-input.driveAxis * 1.4, 0.6), count: 1, scale: 0.5);
      }
      if (input.boomAxis.abs() > 0.01) {
        _bladeLift = (_bladeLift + input.boomAxis * 1.6 * dt).clamp(0.0, 0.8);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final p = _body.position;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(p.x, p.y + 0.36), width: 3.1, height: 0.66), const Radius.circular(0.28)),
      Paint()..color = const Color(0xFF1A1D22),
    );
    canvas.drawRect(Rect.fromCenter(center: Offset(p.x - 0.1, p.y - 0.38), width: 2.6, height: 0.95), Paint()..color = const Color(0xFFEAB308));
    canvas.drawRect(Rect.fromLTWH(p.x - 0.8, p.y - 1.5, 1.3, 0.72), Paint()..color = const Color(0xFF1E293B));
    // Heavy steel front blade
    canvas.drawRect(
      Rect.fromLTWH(p.x + 1.55, p.y - 0.65 - _bladeLift, 0.42, 1.25),
      Paint()..color = const Color(0xFFF59E0B),
    );
  }

  @override
  void onRemove() {
    if (_body.isValid) world.destroyBody(_body);
    super.onRemove();
  }
}

/// Wheel Loader & Dump Truck helper machine for debris collection & hauling.
class HaulerMachine extends HeavyMachineBase {
  HaulerMachine({
    required this.world,
    required this.spawnPos,
    required this.debris,
    required this.onMaterialCollected,
    required super.machineType,
    super.powerMultiplier,
    super.speedMultiplier,
    super.fuelEfficiencyMultiplier,
    super.durabilityMultiplier,
    super.headlightsEnabled,
  }) : super(
         spec: MachineCatalog.byType(machineType),
         priority: 6,
       ) {
    maxFuel = spec.fuelCapacity;
    fuel = maxFuel;
  }

  final Forge2DWorld world;
  final Vector2 spawnPos;
  final DebrisManager debris;
  final void Function(MaterialType mat) onMaterialCollected;

  late Body _body;
  double _bedLift = 0;

  @override
  Vector2 get focusPoint => _body.position + Vector2(0.8, -0.8);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _body = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: spawnPos.clone(),
        fixedRotation: true,
        linearDamping: 3.8,
        userData: this,
      ),
    );
    _body.createShape(
      Polygon.box(1.9, 0.72),
      ShapeDef(
        density: 4.0,
        material: SurfaceMaterial(friction: 0.9),
        filter: PhysicsFilters.machine(group: -14),
      ),
    );
  }

  @override
  void resetToSpawn(Vector2 newPos) {
    _body.setTransform(newPos, const Rot.identity());
    _body.linearVelocity = Vector2.zero();
  }

  @override
  void applyInput(MachineControlInput input, double dt) {
    if (fuel > 0 && input.driveAxis.abs() > 0.01) {
      _body.linearVelocity = Vector2(input.driveAxis * 7.4 * input.sensitivity * speedMultiplier, _body.linearVelocity.y);
      consumeFuel(spec.fuelBurnRate * 0.4 * dt);
    }
    if (input.boomAxis.abs() > 0.01) {
      _bedLift = (_bedLift + input.boomAxis * 1.4 * dt).clamp(0.0, 0.65);
    }
    // Automatically collect nearby rubble when driving or activating scoop
    if (input.activate || input.driveAxis.abs() > 0.1) {
      final items = debris.collectNear(_body.position + Vector2(1.4, 0.2), 2.1);
      for (final m in items) {
        cargoLoaded++;
        onMaterialCollected(m);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final p = _body.position;
    final isTruck = machineType == MachineType.dumpTruck;
    // Heavy rubber wheels
    for (final wx in [-1.2, 1.2]) {
      canvas.drawCircle(Offset(p.x + wx, p.y + 0.42), 0.42, Paint()..color = const Color(0xFF15181D));
      canvas.drawCircle(Offset(p.x + wx, p.y + 0.42), 0.18, Paint()..color = const Color(0xFF94A3B8));
    }
    // Chassis & body
    canvas.save();
    canvas.translate(p.x, p.y);
    if (isTruck) {
      canvas.save();
      canvas.translate(-1.3, -0.35);
      canvas.rotate(-_bedLift);
      canvas.drawRect(const Rect.fromLTWH(-0.3, -0.85, 2.5, 0.9), Paint()..color = const Color(0xFFF59E0B));
      canvas.restore();
      canvas.drawRect(const Rect.fromLTWH(0.85, -0.95, 1.0, 1.0), Paint()..color = const Color(0xFF334155));
    } else {
      canvas.drawRect(const Rect.fromLTWH(-1.4, -0.8, 2.6, 0.95), Paint()..color = const Color(0xFFF59E0B));
      canvas.drawRect(Rect.fromLTWH(1.3, -0.5 - _bedLift, 0.9, 0.72), Paint()..color = const Color(0xFF475569));
    }
    canvas.restore();
  }

  @override
  void onRemove() {
    if (_body.isValid) world.destroyBody(_body);
    super.onRemove();
  }
}
