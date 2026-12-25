import 'dart:math' as math;
import 'dart:ui';
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../models/material_type.dart';
import '../physics/physics_filter.dart';

enum StructuralRole {
  foundation,
  column,
  wall,
  slab,
  beam,
  window,
  door,
  roof,
  decorative,
  protectedNeighbor,
}

/// Independent rigid-body structural component forming a destructible building.
class StructuralComponent extends BodyComponent {
  StructuralComponent({
    required this.initialPos,
    required this.halfWidth,
    required this.halfHeight,
    required this.materialType,
    required this.role,
    required this.onDestroyed,
    this.isStaticAnchor = false,
    this.startAsleep = true,
  }) : spec = MaterialCatalog.of(materialType),
       super(renderBody: false, priority: 2) {
    final area = (halfWidth * 2) * (halfHeight * 2);
    maxHp = (spec.durabilityPerArea * math.max(0.65, area)) *
        (role == StructuralRole.foundation ? 2.4 : 1.0) *
        (role == StructuralRole.protectedNeighbor ? 2.0 : 1.0);
    hp = maxHp;

    // Deterministic procedural crack lines radiating from center
    final rng = math.Random(initialPos.x.hashCode ^ initialPos.y.hashCode ^ role.index);
    _cracks = List.generate(7, (i) {
      final base = (i / 7) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.45;
      return _CrackLine(
        angle: base,
        mid: 0.22 + rng.nextDouble() * 0.25,
        bend: (rng.nextDouble() - 0.5) * 0.55,
        length: 0.55 + rng.nextDouble() * 0.35,
      );
    });
  }

  final Vector2 initialPos;
  final double halfWidth;
  final double halfHeight;
  final MaterialType materialType;
  final MaterialSpec spec;
  final StructuralRole role;
  final bool isStaticAnchor;
  final bool startAsleep;
  final void Function(StructuralComponent component) onDestroyed;

  late final double maxHp;
  late double hp;
  double hitFlash = 0;
  bool destroyed = false;
  bool debugShowJoints = false;
  final List<WeldJoint> attachedJoints = [];
  late final List<_CrackLine> _cracks;

  double get damageRatio => (1.0 - (hp / maxHp)).clamp(0.0, 1.0);

  /// 0 = intact, 1 = hairline cracks, 2 = deep fractures, 3 = critical/rebar exposed
  int get damageStage {
    final d = damageRatio;
    if (d < 0.20) return 0;
    if (d < 0.50) return 1;
    if (d < 0.78) return 2;
    return 3;
  }

  @override
  Body createBody() {
    final body = world.createBody(
      BodyDef(
        type: isStaticAnchor ? BodyType.static : BodyType.dynamic,
        position: initialPos.clone(),
        enableSleep: true,
        isAwake: !startAsleep,
        linearDamping: 0.08,
        angularDamping: 0.14,
        userData: this,
      ),
    );
    body.createShape(
      Polygon.box(halfWidth, halfHeight),
      ShapeDef(
        density: spec.density,
        material: SurfaceMaterial(
          friction: spec.friction,
          restitution: spec.restitution,
        ),
        filter: PhysicsFilters.building(),
        enableHitEvents: true,
        userData: this,
      ),
    );
    return body;
  }

  void applyDamage(double amount, {bool wakeNeighbors = true}) {
    if (destroyed || amount <= 0) return;
    hp -= amount;
    hitFlash = 1.0;

    if (wakeNeighbors) {
      body.isAwake = true;
      for (final j in attachedJoints) {
        if (j.isValid) j.wakeBodies();
      }
    }

    // Weaken and break connections progressively once heavily fractured
    if (damageStage >= 2 && attachedJoints.isNotEmpty) {
      final weakenCount = damageStage == 3 ? attachedJoints.length : 1;
      var removed = 0;
      attachedJoints.removeWhere((j) {
        if (removed >= weakenCount) return false;
        if (!j.isValid) return true;
        j.wakeBodies();
        j.destroy();
        removed++;
        return true;
      });
    }

    if (hp <= 0) {
      destroy();
    }
  }

  void destroy() {
    if (destroyed) return;
    destroyed = true;
    for (final j in attachedJoints) {
      if (j.isValid) {
        j.wakeBodies();
        j.destroy();
      }
    }
    attachedJoints.clear();
    onDestroyed(this);
    removeFromParent();
  }

  void checkJointStress() {
    if (destroyed || attachedJoints.isEmpty) return;
    final limit = spec.connectionStrength * (1.0 - damageRatio * 0.55);
    attachedJoints.removeWhere((j) {
      if (!j.isValid) return true;
      final force = j.constraintForce.length;
      if (force > limit) {
        j.wakeBodies();
        j.destroy();
        return true;
      }
      return false;
    });
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (hitFlash > 0) {
      hitFlash = (hitFlash - dt * 5.5).clamp(0.0, 1.0);
    }
    if (!destroyed && !isStaticAnchor && attachedJoints.isNotEmpty) {
      checkJointStress();
    }
  }

  @override
  void render(Canvas canvas) {
    if (destroyed) return;
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: halfWidth * 2,
      height: halfHeight * 2,
    );

    // Subtle soft ambient contact shadow behind component
    canvas.drawRect(
      rect.shift(const Offset(0.06, 0.08)),
      Paint()..color = const Color(0x36000000),
    );

    // Base textured surface per material type
    _renderMaterialSurface(canvas, rect);

    // Subtle bevel lighting (top highlight + bottom AO)
    if (materialType != MaterialType.glass) {
      canvas.drawRect(
        Rect.fromLTRB(rect.left, rect.top, rect.right, rect.top + 0.08),
        Paint()..color = const Color(0x28FFFFFF),
      );
      canvas.drawRect(
        Rect.fromLTRB(rect.left, rect.bottom - 0.09, rect.right, rect.bottom),
        Paint()..color = const Color(0x33000000),
      );
    }

    // Impact highlight flash
    if (hitFlash > 0.05) {
      canvas.drawRect(
        rect,
        Paint()..color = Color.fromRGBO(255, 240, 210, hitFlash * 0.35),
      );
    }

    // Progressive crack stages & exposed rebar
    if (damageStage >= 1) {
      _renderDamageOverlay(canvas, rect);
    }

    // Crisp dark edge contour
    final borderColor = role == StructuralRole.protectedNeighbor
        ? const Color(0xFF22C55E)
        : spec.strokeColor;
    canvas.drawRect(
      rect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = role == StructuralRole.protectedNeighbor ? 0.08 : 0.045,
    );
  }

  void _renderMaterialSurface(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = spec.baseColor);

    switch (materialType) {
      case MaterialType.brick:
        final mortar = Paint()
          ..color = const Color(0x55D6CEC2)
          ..strokeWidth = 0.032;
        final shade = Paint()..color = const Color(0x30581D14);
        var row = 0;
        for (double y = rect.top + 0.24; y < rect.bottom; y += 0.24) {
          canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), mortar);
          final off = row.isEven ? 0.0 : 0.26;
          for (double x = rect.left + off + 0.28; x < rect.right; x += 0.52) {
            canvas.drawLine(Offset(x, y - 0.24), Offset(x, y), mortar);
            if ((x * 3 + row).round().isOdd) {
              canvas.drawRect(Rect.fromLTWH(x - 0.24, y - 0.21, 0.22, 0.18), shade);
            }
          }
          row++;
        }
      case MaterialType.concrete:
        // Formwork tie-rod holes & subtle aggregate speckles
        final hole = Paint()..color = const Color(0x552E353D);
        final seam = Paint()
          ..color = const Color(0x2A323A43)
          ..strokeWidth = 0.035;
        if (halfWidth > halfHeight) {
          canvas.drawLine(
            Offset(rect.left, 0),
            Offset(rect.right, 0),
            seam,
          );
        } else {
          canvas.drawLine(
            Offset(0, rect.top),
            Offset(0, rect.bottom),
            seam,
          );
        }
        canvas.drawCircle(Offset(rect.left + 0.14, rect.top + 0.14), 0.04, hole);
        canvas.drawCircle(Offset(rect.right - 0.14, rect.top + 0.14), 0.04, hole);
        canvas.drawCircle(Offset(rect.left + 0.14, rect.bottom - 0.14), 0.04, hole);
        canvas.drawCircle(Offset(rect.right - 0.14, rect.bottom - 0.14), 0.04, hole);
      case MaterialType.steel:
        // I-beam recessed web + rust patches + rivets
        final web = rect.deflate(0.10);
        canvas.drawRect(web, Paint()..color = const Color(0xFF394450));
        final rust = Paint()..color = const Color(0x558B4D2E);
        canvas.drawRect(
          Rect.fromLTWH(rect.left + 0.06, rect.top + 0.06, rect.width * 0.28, rect.height * 0.22),
          rust,
        );
        final rivet = Paint()..color = const Color(0xFFCBD5E1);
        for (final p in [
          Offset(rect.left + 0.08, rect.top + 0.08),
          Offset(rect.right - 0.08, rect.top + 0.08),
          Offset(rect.left + 0.08, rect.bottom - 0.08),
          Offset(rect.right - 0.08, rect.bottom - 0.08),
        ]) {
          canvas.drawCircle(p, 0.032, rivet);
        }
      case MaterialType.wood:
        final grain = Paint()
          ..color = const Color(0x3E3B2310)
          ..strokeWidth = 0.025;
        for (double y = rect.top + 0.14; y < rect.bottom; y += 0.16) {
          canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grain);
        }
      case MaterialType.glass:
        // Specular diagonal reflection streak + aluminum mullion
        final glint = Path()
          ..moveTo(rect.left + 0.08, rect.top + 0.04)
          ..lineTo(rect.left + rect.width * 0.42, rect.top + 0.04)
          ..lineTo(rect.left + 0.08, rect.bottom - 0.06)
          ..close();
        canvas.drawPath(glint, Paint()..color = const Color(0x66FFFFFF));
        canvas.drawLine(
          Offset(0, rect.top),
          Offset(0, rect.bottom),
          Paint()
            ..color = const Color(0xFF334155)
            ..strokeWidth = 0.045,
        );
      case MaterialType.mixedWaste:
        final patch = Paint()..color = const Color(0x5539352F);
        canvas.drawRect(
          Rect.fromLTWH(rect.left + 0.1, rect.top + 0.08, rect.width * 0.45, rect.height * 0.4),
          patch,
        );
    }
  }

  void _renderDamageOverlay(Canvas canvas, Rect rect) {
    final stage = damageStage;
    final crackCount = stage == 1 ? 3 : (stage == 2 ? 5 : _cracks.length);
    final crackPaint = Paint()
      ..color = materialType == MaterialType.glass
          ? const Color(0xE6FFFFFF)
          : const Color(0xDD111317)
      ..strokeWidth = stage >= 3 ? 0.065 : (stage == 2 ? 0.045 : 0.028)
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < crackCount; i++) {
      final c = _cracks[i];
      final mx = math.cos(c.angle) * halfWidth * c.mid;
      final my = math.sin(c.angle) * halfHeight * c.mid;
      final ex = math.cos(c.angle + c.bend) * halfWidth * c.length;
      final ey = math.sin(c.angle + c.bend) * halfHeight * c.length;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(mx, my)
        ..lineTo(ex, ey);
      canvas.drawPath(path, crackPaint);
    }

    // Exposed rusted rebar stubs on critical concrete/brick damage
    if (stage >= 3 &&
        (materialType == MaterialType.concrete || materialType == MaterialType.brick)) {
      final rebar = Paint()
        ..color = const Color(0xFF6B3520)
        ..strokeWidth = 0.04;
      canvas.drawLine(
        Offset(rect.left + 0.12, -0.05),
        Offset(rect.right - 0.12, 0.04),
        rebar,
      );
      canvas.drawRect(rect, Paint()..color = const Color(0x38000000));
    }
  }
}

class _CrackLine {
  const _CrackLine({
    required this.angle,
    required this.mid,
    required this.bend,
    required this.length,
  });
  final double angle;
  final double mid;
  final double bend;
  final double length;
}
