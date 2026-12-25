import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import '../../models/material_type.dart';

enum ParticleKind { dust, chip, spark, smoke, rain, exhaust }

class _Particle {
  _Particle({
    required this.kind,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.grow,
    required this.life,
    required this.maxLife,
    required this.color,
    required this.gravity,
  });

  final ParticleKind kind;
  double x, y, vx, vy, size, grow, life, maxLife, gravity;
  Color color;
}

/// Lightweight visual-only particle pool for dust, sparks, exhaust, and rain.
class DemolitionParticleSystem extends Component {
  DemolitionParticleSystem({required this.maxParticles}) : super(priority: 12);

  int maxParticles;
  final List<_Particle> _particles = [];
  final math.Random _rng = math.Random();
  bool rainEnabled = false;
  double _rainAcc = 0;

  void emitDust(Vector2 pos, {int count = 6, double scale = 1.0, Color? tint}) {
    final c = tint ?? const Color(0xFFBDB5A8);
    for (var i = 0; i < count; i++) {
      _push(
        _Particle(
          kind: ParticleKind.dust,
          x: pos.x + (_rng.nextDouble() - 0.5) * 0.8 * scale,
          y: pos.y + (_rng.nextDouble() - 0.5) * 0.4 * scale,
          vx: (_rng.nextDouble() - 0.5) * 2.2 * scale,
          vy: -0.6 - _rng.nextDouble() * 1.4 * scale,
          size: (0.28 + _rng.nextDouble() * 0.35) * scale,
          grow: 0.55 * scale,
          life: 0.7 + _rng.nextDouble() * 0.75,
          maxLife: 1.45,
          color: c,
          gravity: -0.4,
        ),
      );
    }
  }

  void emitMaterialChips(Vector2 pos, MaterialType mat, {int count = 8}) {
    final spec = MaterialCatalog.of(mat);
    for (var i = 0; i < count; i++) {
      _push(
        _Particle(
          kind: ParticleKind.chip,
          x: pos.x,
          y: pos.y,
          vx: (_rng.nextDouble() - 0.5) * 6.5,
          vy: -1.5 - _rng.nextDouble() * 4.5,
          size: 0.08 + _rng.nextDouble() * 0.11,
          grow: 0,
          life: 0.5 + _rng.nextDouble() * 0.55,
          maxLife: 1.05,
          color: spec.baseColor,
          gravity: 11.5,
        ),
      );
    }
  }

  void emitSparks(Vector2 pos, {int count = 8}) {
    for (var i = 0; i < count; i++) {
      _push(
        _Particle(
          kind: ParticleKind.spark,
          x: pos.x,
          y: pos.y,
          vx: (_rng.nextDouble() - 0.5) * 9.0,
          vy: -2.0 - _rng.nextDouble() * 5.0,
          size: 0.06 + _rng.nextDouble() * 0.06,
          grow: 0,
          life: 0.25 + _rng.nextDouble() * 0.25,
          maxLife: 0.5,
          color: _rng.nextBool() ? const Color(0xFFFDE047) : const Color(0xFFFB923C),
          gravity: 9.0,
        ),
      );
    }
  }

  void emitExhaust(Vector2 pos) {
    _push(
      _Particle(
        kind: ParticleKind.exhaust,
        x: pos.x,
        y: pos.y,
        vx: -0.4 + (_rng.nextDouble() - 0.5) * 0.4,
        vy: -1.1 - _rng.nextDouble() * 0.5,
        size: 0.16,
        grow: 0.35,
        life: 0.65,
        maxLife: 0.65,
        color: const Color(0x663B3F46),
        gravity: -0.6,
      ),
    );
  }

  void _push(_Particle p) {
    if (_particles.length >= maxParticles) {
      _particles.removeAt(0);
    }
    _particles.add(p);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (rainEnabled) {
      _rainAcc += dt * 45;
      while (_rainAcc >= 1) {
        _rainAcc -= 1;
        _push(
          _Particle(
            kind: ParticleKind.rain,
            x: -10 + _rng.nextDouble() * 44,
            y: -4,
            vx: -1.8,
            vy: 20,
            size: 0.04,
            grow: 0,
            life: 0.9,
            maxLife: 0.9,
            color: const Color(0x889CC5E8),
            gravity: 0,
          ),
        );
      }
    }
    for (final p in _particles) {
      p.life -= dt;
      p.vy += p.gravity * dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.size += p.grow * dt;
    }
    _particles.removeWhere((p) => p.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint();
    for (final p in _particles) {
      final a = (p.life / p.maxLife).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: a * p.color.a);
      if (p.kind == ParticleKind.rain) {
        paint.strokeWidth = 0.035;
        canvas.drawLine(Offset(p.x, p.y), Offset(p.x + 0.14, p.y - 0.55), paint);
      } else if (p.kind == ParticleKind.chip) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(p.x, p.y), width: p.size, height: p.size * 0.75),
          paint,
        );
      } else {
        canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
      }
    }
  }

  void clear() => _particles.clear();
}
