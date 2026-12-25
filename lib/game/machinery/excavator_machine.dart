import 'dart:math' as math;
import 'dart:ui';
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../models/machine_model.dart';
import '../../models/material_type.dart';
import '../buildings/structural_component.dart';
import '../destruction/debris_pool.dart';
import '../particles/particle_system.dart';
import '../physics/physics_filter.dart';
import 'heavy_machine_base.dart';
import 'machine_controls.dart';

/// Realistic 2.5D articulated hydraulic excavator with moving tracks, hydraulic
/// cylinders, exhaust smoke, headlights, and 4 functional attachments.
class ExcavatorMachine extends HeavyMachineBase {
  ExcavatorMachine({
    required this.world,
    required this.spawnPos,
    required this.particles,
    required this.debris,
    required this.onImpactFeedback,
    required this.onMaterialCollected,
    this.attachment = ExcavatorAttachment.breaker,
    super.powerMultiplier,
    super.speedMultiplier,
    super.fuelEfficiencyMultiplier,
    super.durabilityMultiplier,
    super.headlightsEnabled,
  }) : super(
         machineType: MachineType.excavator,
         spec: MachineCatalog.byType(MachineType.excavator),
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
  final DebrisManager debris;
  final void Function(MaterialType mat, double intensity, Vector2 point) onImpactFeedback;
  final void Function(MaterialType mat) onMaterialCollected;

  ExcavatorAttachment attachment;

  late Body _chassis;
  late Body _toolHead;

  // Articulated arm angles (radians)
  double _boomAngle = -0.62;
  double _stickAngle = 1.15;
  double _attachAngle = 0.35;
  double _trackPhase = 0;
  double _exhaustTimer = 0;
  double _breakerTimer = 0;
  double _hammerVib = 0;
  final double _facing = 1.0;

  static const double _boomLen = 3.55;
  static const double _stickLen = 2.75;

  List<StructuralComponent> Function() structuralTargets = () => const [];

  @override
  Vector2 get focusPoint => _chassis.position + Vector2(1.2 * _facing, -1.6);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildBodies(spawnPos);
  }

  void _buildBodies(Vector2 pos) {
    _chassis = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: pos.clone(),
        fixedRotation: true,
        linearDamping: 4.5,
        userData: this,
      ),
    );
    _chassis.createShape(
      Polygon.box(1.55, 0.72),
      ShapeDef(
        density: 4.6,
        material: SurfaceMaterial(friction: 0.95, restitution: 0.02),
        filter: PhysicsFilters.machine(group: -11),
        userData: this,
      ),
    );

    // Kinematic tool-head collider follows articulated hydraulic arm tip accurately
    _toolHead = world.createBody(
      BodyDef(
        type: BodyType.kinematic,
        position: _computeTipWorld(),
        userData: this,
      ),
    );
    _toolHead.createShape(
      Circle(radius: 0.48),
      ShapeDef(
        density: 5.5,
        material: SurfaceMaterial(friction: 0.65, restitution: 0.12),
        filter: PhysicsFilters.attachment(group: -11),
        enableHitEvents: true,
        userData: this,
      ),
    );
  }

  Vector2 get _boomPivot => _chassis.position + Vector2(0.55 * _facing, -0.78);

  Vector2 get _elbowWorld =>
      _boomPivot + Vector2(math.cos(_boomAngle) * _boomLen * _facing, math.sin(_boomAngle) * _boomLen);

  Vector2 _computeTipWorld() {
    final elbow = _elbowWorld;
    final a2 = _boomAngle + _stickAngle;
    return elbow + Vector2(math.cos(a2) * _stickLen * _facing, math.sin(a2) * _stickLen);
  }

  @override
  void resetToSpawn(Vector2 newPos) {
    _chassis.setTransform(newPos, const Rot.identity());
    _chassis.linearVelocity = Vector2.zero();
    _boomAngle = -0.62;
    _stickAngle = 1.15;
    _attachAngle = 0.35;
    fuel = maxFuel;
    _toolHead.setTransform(_computeTipWorld(), Rot.fromAngle(_attachAngle));
  }

  @override
  void applyInput(MachineControlInput input, double dt) {
    final hasFuel = fuel > 0.0;
    final s = input.sensitivity * speedMultiplier;

    // Caterpillar drive
    final drive = hasFuel ? input.driveAxis : 0.0;
    if (drive.abs() > 0.01) {
      final vx = drive * 5.2 * s;
      _chassis.linearVelocity = Vector2(vx, _chassis.linearVelocity.y);
      _trackPhase += vx * dt * 2.2;
      consumeFuel(spec.fuelBurnRate * 0.55 * dt);
      if (math.sin(_trackPhase * 2.5) > 0.85) {
        particles.emitDust(_chassis.position + Vector2(-drive * 1.4, 0.68), count: 1, scale: 0.45);
      }
    }

    // Hydraulic boom, stick & attachment articulation
    if (hasFuel) {
      final b = input.boomAxis;
      final st = input.stickAxis;
      final at = input.attachAxis;
      if (b.abs() > 0.01) {
        _boomAngle = (_boomAngle - b * 1.15 * s * dt).clamp(-1.38, 0.10);
        consumeFuel(spec.fuelBurnRate * 0.25 * dt);
      }
      if (st.abs() > 0.01) {
        _stickAngle = (_stickAngle + st * 1.35 * s * dt).clamp(0.25, 2.35);
        consumeFuel(spec.fuelBurnRate * 0.22 * dt);
      }
      if (at.abs() > 0.01) {
        _attachAngle = (_attachAngle + at * 1.8 * s * dt).clamp(-1.2, 1.8);
      }
    }

    // Move dynamic kinematic tip collider smoothly
    final prevTip = _toolHead.position.clone();
    final tip = _computeTipWorld();
    final tipVel = (tip - prevTip) / math.max(dt, 0.008);
    _toolHead.setTransform(tip, Rot.fromAngle(_boomAngle + _stickAngle + _attachAngle));
    _toolHead.linearVelocity = tipVel;

    // Attachment activation (breaker hammer, crusher bite, grapple scoop, bucket smash)
    _breakerTimer -= dt;
    _hammerVib *= 0.82;
    if (hasFuel && input.activate) {
      consumeFuel(spec.fuelBurnRate * 0.45 * dt);
      _applyAttachmentAction(tip, tipVel, dt);
    } else if (tipVel.length > 2.2) {
      // Passive kinetic smash when swinging the arm fast into a wall!
      _strikeNearby(tip, tipVel, tipVel.length * 10.5 * powerMultiplier * dt);
    }

    // Diesel exhaust puffs
    _exhaustTimer -= dt;
    if (_exhaustTimer <= 0) {
      _exhaustTimer = drive.abs() > 0.1 || input.activate ? 0.14 : 0.45;
      particles.emitExhaust(_chassis.position + Vector2(-1.18 * _facing, -1.68));
    }
  }

  void _applyAttachmentAction(Vector2 tip, Vector2 tipVel, double dt) {
    switch (attachment) {
      case ExcavatorAttachment.breaker:
        _hammerVib = 0.09;
        if (_breakerTimer <= 0) {
          _breakerTimer = 0.11;
          final dmg = 58.0 * powerMultiplier;
          final hit = _strikeNearby(tip, Vector2(4.2 * _facing, 0.8), dmg, radius: 1.05);
          if (hit) {
            particles.emitSparks(tip, count: 6);
            particles.emitDust(tip, count: 3, scale: 0.7);
          }
        }
      case ExcavatorAttachment.crusher:
        if (_breakerTimer <= 0) {
          _breakerTimer = 0.24;
          final hit = _strikeNearby(tip, Vector2(2.6 * _facing, 0.4), 92.0 * powerMultiplier, radius: 1.25);
          if (hit) particles.emitDust(tip, count: 5, scale: 0.9);
        }
      case ExcavatorAttachment.grapple:
        final scooped = debris.collectNear(tip, 1.85);
        for (final m in scooped) {
          onMaterialCollected(m);
        }
        _strikeNearby(tip, Vector2(5.5 * _facing, -2.5), 24.0 * powerMultiplier, radius: 1.15);
      case ExcavatorAttachment.bucket:
        final scooped = debris.collectNear(tip, 1.65);
        for (final m in scooped) {
          onMaterialCollected(m);
        }
        _strikeNearby(tip, tipVel + Vector2(3.5 * _facing, -1.2), 40.0 * powerMultiplier * dt * 8, radius: 1.1);
    }
  }

  bool _strikeNearby(Vector2 tip, Vector2 impulseDir, double damage, {double radius = 0.95}) {
    var hitAny = false;
    for (final c in structuralTargets()) {
      if (c.destroyed || !c.isMounted || c.role == StructuralRole.foundation) continue;
      final dx = (c.body.position.x - tip.x).abs();
      final dy = (c.body.position.y - tip.y).abs();
      if (dx <= c.halfWidth + radius && dy <= c.halfHeight + radius) {
        hitAny = true;
        final bonus = (attachment == ExcavatorAttachment.crusher && c.materialType == MaterialType.concrete)
            ? 1.45
            : 1.0;
        c.body.isAwake = true;
        c.body.applyLinearImpulse(impulseDir * 1.4);
        c.applyDamage(damage * bonus);
        onImpactFeedback(c.materialType, (damage / 80.0).clamp(0.25, 1.0), tip);
        particles.emitMaterialChips(tip, c.materialType, count: 3);
      }
    }
    return hitAny;
  }

  @override
  void render(Canvas canvas) {
    final pos = _chassis.position;
    final vibX = _hammerVib > 0.01 ? (math.sin(_breakerTimer * 95) * _hammerVib) : 0.0;
    final vibY = _hammerVib > 0.01 ? (math.cos(_breakerTimer * 120) * _hammerVib) : 0.0;

    // Ground contact shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(pos.x, pos.y + 0.72), width: 3.7, height: 0.34),
      Paint()..color = const Color(0x55000000),
    );

    // 1. Undercarriage & Caterpillar Tracks
    final trackRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(pos.x, pos.y + 0.38), width: 3.25, height: 0.68),
      const Radius.circular(0.32),
    );
    canvas.drawRRect(trackRect, Paint()..color = const Color(0xFF1A1D22));
    canvas.drawRRect(
      trackRect,
      Paint()
        ..color = const Color(0xFF3E444D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.07,
    );
    // Moving track treads
    final treadPaint = Paint()..color = const Color(0xFF525A65);
    for (var i = 0; i < 8; i++) {
      final frac = ((i / 8) + (_trackPhase * 0.14)) % 1.0;
      final tx = pos.x - 1.32 + frac * 2.64;
      canvas.drawRect(Rect.fromCenter(center: Offset(tx, pos.y + 0.07), width: 0.16, height: 0.06), treadPaint);
      canvas.drawRect(Rect.fromCenter(center: Offset(tx, pos.y + 0.69), width: 0.16, height: 0.06), treadPaint);
    }
    // Track rollers & drive sprockets
    for (final ox in [-1.22, -0.58, 0.0, 0.58, 1.22]) {
      final r = ox.abs() > 1.0 ? 0.24 : 0.15;
      canvas.drawCircle(Offset(pos.x + ox, pos.y + 0.38), r, Paint()..color = const Color(0xFF47505A));
      canvas.drawCircle(Offset(pos.x + ox, pos.y + 0.38), r * 0.45, Paint()..color = const Color(0xFF1E2228));
    }

    // 2. Rotating Upper House / Engine Bay & Operator Cab
    final bodyPaint = Paint()..color = const Color(0xFFE09114);
    final bodyDark = Paint()..color = const Color(0xFF282D35);
    final houseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(pos.x - 0.18 * _facing, pos.y - 0.52), width: 2.75, height: 1.08),
      const Radius.circular(0.14),
    );
    canvas.drawRRect(houseRect, bodyPaint);
    // Heavy steel counterweight stripe
    canvas.drawRect(
      Rect.fromLTWH(pos.x - 1.56 * _facing, pos.y - 0.85, 0.58, 0.72),
      bodyDark,
    );
    // Exhaust pipe
    canvas.drawRect(
      Rect.fromLTWH(pos.x - 1.24 * _facing, pos.y - 1.72, 0.14, 0.74),
      Paint()..color = const Color(0xFF333942),
    );
    // Tinted Operator Cab
    final cabRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pos.x - 0.25 * _facing, pos.y - 1.66, 1.08, 0.78),
      const Radius.circular(0.08),
    );
    canvas.drawRRect(cabRect, Paint()..color = const Color(0xFF1E242D));
    canvas.drawRect(
      Rect.fromLTWH(pos.x - 0.12 * _facing, pos.y - 1.54, 0.82, 0.52),
      Paint()..color = const Color(0xAA6AA8CC),
    );
    // Warning beacon on cab roof
    canvas.drawCircle(
      Offset(pos.x + 0.18 * _facing, pos.y - 1.74),
      0.08,
      Paint()..color = const Color(0xFFF59E0B),
    );

    // Night headlight beam
    if (headlightsEnabled) {
      final beam = Path()
        ..moveTo(pos.x + 1.05 * _facing, pos.y - 0.78)
        ..lineTo(pos.x + 8.5 * _facing, pos.y - 2.2)
        ..lineTo(pos.x + 8.5 * _facing, pos.y + 1.2)
        ..close();
      canvas.drawPath(
        beam,
        Paint()..color = const Color(0x28FEF08A),
      );
    }

    // 3. Articulated Hydraulic Boom, Stick & Chrome Pistons
    final p0 = _boomPivot;
    final p1 = _elbowWorld;
    final p2 = _computeTipWorld() + Vector2(vibX, vibY);

    // Main boom hydraulic cylinder
    _drawHydraulicPiston(
      canvas,
      p0 + Vector2(0.45 * _facing, 0.35),
      Offset(p0.x + (p1.x - p0.x) * 0.45, p0.y + (p1.y - p0.y) * 0.45),
    );
    // Boom beam
    _drawBeam(canvas, p0, p1, 0.42, const Color(0xFFD98A12), const Color(0xFF282D35));
    // Stick hydraulic cylinder
    _drawHydraulicPiston(
      canvas,
      Vector2(p0.x + (p1.x - p0.x) * 0.52, p0.y + (p1.y - p0.y) * 0.52 - 0.25),
      Offset(p1.x + (p2.x - p1.x) * 0.28, p1.y + (p2.y - p1.y) * 0.28 - 0.16),
    );
    // Stick beam
    _drawBeam(canvas, p1, p2, 0.30, const Color(0xFFE59A1C), const Color(0xFF282D35));

    // Pivot pins
    for (final pin in [p0, p1, p2]) {
      canvas.drawCircle(Offset(pin.x, pin.y), 0.16, Paint()..color = const Color(0xFF333942));
      canvas.drawCircle(Offset(pin.x, pin.y), 0.08, Paint()..color = const Color(0xFF94A3B8));
    }

    // 4. Attachment Renderer
    canvas.save();
    canvas.translate(p2.x, p2.y);
    canvas.rotate(_boomAngle + _stickAngle + _attachAngle);
    switch (attachment) {
      case ExcavatorAttachment.breaker:
        canvas.drawRect(const Rect.fromLTWH(-0.22, -0.22, 0.92, 0.44), Paint()..color = const Color(0xFF374151));
        canvas.drawRect(const Rect.fromLTWH(0.70, -0.07, 0.55, 0.14), Paint()..color = const Color(0xFFCBD5E1));
      case ExcavatorAttachment.crusher:
        final jawPaint = Paint()..color = const Color(0xFF475569);
        canvas.drawRect(const Rect.fromLTWH(-0.2, -0.32, 0.95, 0.22), jawPaint);
        canvas.drawRect(const Rect.fromLTWH(-0.2, 0.10, 0.95, 0.22), jawPaint);
        canvas.drawRect(const Rect.fromLTWH(0.65, -0.32, 0.16, 0.64), Paint()..color = const Color(0xFFF59E0B));
      case ExcavatorAttachment.grapple:
        final claw = Paint()
          ..color = const Color(0xFF64748B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.12;
        canvas.drawArc(const Rect.fromLTWH(0, -0.45, 0.95, 0.90), -1.1, 2.2, false, claw);
      case ExcavatorAttachment.bucket:
        final bp = Path()
          ..moveTo(0, -0.28)
          ..lineTo(0.85, -0.18)
          ..lineTo(0.72, 0.46)
          ..lineTo(-0.08, 0.32)
          ..close();
        canvas.drawPath(bp, Paint()..color = const Color(0xFF3B434E));
        canvas.drawPath(bp, Paint()..color = const Color(0xFF1A1E24)..style = PaintingStyle.stroke..strokeWidth = 0.05);
    }
    canvas.restore();
  }

  void _drawBeam(Canvas canvas, Vector2 a, Vector2 b, double thickness, Color fill, Color stroke) {
    final angle = math.atan2(b.y - a.y, b.x - a.x);
    final len = a.distanceTo(b);
    canvas.save();
    canvas.translate(a.x, a.y);
    canvas.rotate(angle);
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, -thickness * 0.5, len, thickness),
      Radius.circular(thickness * 0.28),
    );
    canvas.drawRRect(r, Paint()..color = fill);
    canvas.drawRRect(
      r,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05,
    );
    canvas.restore();
  }

  void _drawHydraulicPiston(Canvas canvas, Vector2 a, Offset b) {
    final target = Vector2(b.dx, b.dy);
    final mid = a + (target - a) * 0.52;
    canvas.drawLine(
      Offset(a.x, a.y),
      Offset(mid.x, mid.y),
      Paint()
        ..color = const Color(0xFF1F242C)
        ..strokeWidth = 0.14
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(mid.x, mid.y),
      b,
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 0.075
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  void onRemove() {
    if (_toolHead.isValid) world.destroyBody(_toolHead);
    if (_chassis.isValid) world.destroyBody(_chassis);
    super.onRemove();
  }
}
