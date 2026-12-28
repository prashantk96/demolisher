import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Full-screen celebratory confetti cannons, foil streamers, and radial golden
/// sunburst wave played on mission clear to reward player achievement.
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({super.key, required this.stars});

  final int stars;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  final math.Random _rng = math.Random();
  final List<_ConfettiPiece> _pieces = [];
  final List<_SparkRing> _rings = [];
  double _elapsed = 0;
  double _lastT = 0;
  double _nextWave = 0.0;
  int _wavesFired = 0;

  static const _palette = [
    Color(0xFFFBBF24), // gold
    Color(0xFFF97316), // ember orange
    Color(0xFF34D399), // emerald
    Color(0xFF38BDF8), // sky blue
    Color(0xFFFB7185), // coral rose
    Color(0xFFFEF3C7), // bright champagne
    Color(0xFFA78BFA), // celebratory violet
  ];

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..addListener(_onTick);
    _ticker.repeat();
    _rings.add(_SparkRing(age: 0, maxAge: 1.05));
    _fireCannonWave(initial: true);
  }

  @override
  void dispose() {
    _ticker.removeListener(_onTick);
    _ticker.dispose();
    super.dispose();
  }

  void _spawnBurst(double ox, double oy, double baseAngle, double spread, int count, double speedMin, double speedMax) {
    for (int i = 0; i < count; i++) {
      final ang = baseAngle + (_rng.nextDouble() - 0.5) * spread;
      final spd = speedMin + _rng.nextDouble() * (speedMax - speedMin);
      final isRibbon = _rng.nextDouble() < 0.28;
      final isStar = !isRibbon && _rng.nextDouble() < 0.18;
      _pieces.add(
        _ConfettiPiece(
          x: ox,
          y: oy,
          vx: math.cos(ang) * spd,
          vy: math.sin(ang) * spd,
          w: isRibbon ? (4 + _rng.nextDouble() * 4) : (6 + _rng.nextDouble() * 6),
          h: isRibbon ? (14 + _rng.nextDouble() * 12) : (5 + _rng.nextDouble() * 5),
          rot: _rng.nextDouble() * math.pi * 2,
          vRot: (_rng.nextDouble() - 0.5) * 9.5,
          flip: _rng.nextDouble() * math.pi * 2,
          vFlip: 4.5 + _rng.nextDouble() * 7.5,
          swayPhase: _rng.nextDouble() * math.pi * 2,
          swayAmp: 18 + _rng.nextDouble() * 34,
          color: _palette[_rng.nextInt(_palette.length)],
          isStar: isStar,
          gravity: isRibbon ? 0.28 : 0.36,
          drag: 0.986,
        ),
      );
    }
  }

  void _fireCannonWave({bool initial = false}) {
    final scale = widget.stars >= 3 ? 1.25 : (widget.stars == 2 ? 1.0 : 0.85);
    final sideCount = ((initial ? 42 : 24) * scale).round();
    // Normalized coordinates (0..1) scaled inside painter
    _spawnBurst(0.06, 0.96, -math.pi * 0.33, 0.62, sideCount, 0.68, 1.32);
    _spawnBurst(0.94, 0.96, -math.pi * 0.67, 0.62, sideCount, 0.68, 1.32);
    if (initial || widget.stars >= 2) {
      // Top golden shower
      final topCount = ((initial ? 32 : 18) * scale).round();
      for (int i = 0; i < topCount; i++) {
        _pieces.add(
          _ConfettiPiece(
            x: 0.08 + _rng.nextDouble() * 0.84,
            y: -0.06 - _rng.nextDouble() * 0.14,
            vx: (_rng.nextDouble() - 0.5) * 0.18,
            vy: 0.18 + _rng.nextDouble() * 0.28,
            w: 6 + _rng.nextDouble() * 5,
            h: 4 + _rng.nextDouble() * 4,
            rot: _rng.nextDouble() * math.pi * 2,
            vRot: (_rng.nextDouble() - 0.5) * 8.0,
            flip: _rng.nextDouble() * math.pi * 2,
            vFlip: 4.0 + _rng.nextDouble() * 6.5,
            swayPhase: _rng.nextDouble() * math.pi * 2,
            swayAmp: 20 + _rng.nextDouble() * 28,
            color: _palette[_rng.nextInt(_palette.length)],
            isStar: _rng.nextDouble() < 0.22,
            gravity: 0.20,
            drag: 0.992,
          ),
        );
      }
    }
    _wavesFired++;
    _nextWave = _elapsed + (widget.stars >= 3 ? 1.15 : 1.55);
  }

  void _onTick() {
    final now = _ticker.value * 60.0;
    double dt = now - _lastT;
    if (dt < 0 || dt > 0.08) dt = 1 / 60;
    _lastT = now;
    _elapsed += dt;

    if (_wavesFired < (widget.stars >= 3 ? 5 : 3) && _elapsed >= _nextWave) {
      _fireCannonWave();
      _rings.add(_SparkRing(age: 0, maxAge: 0.95));
    }
    // Gentle ongoing celebration trickle so the screen feels alive while player reads results
    if (_pieces.length < 75 && _rng.nextDouble() < dt * 16) {
      _pieces.add(
        _ConfettiPiece(
          x: _rng.nextDouble(),
          y: -0.05,
          vx: (_rng.nextDouble() - 0.5) * 0.08,
          vy: 0.14 + _rng.nextDouble() * 0.18,
          w: 5 + _rng.nextDouble() * 5,
          h: 4 + _rng.nextDouble() * 4,
          rot: _rng.nextDouble() * math.pi * 2,
          vRot: (_rng.nextDouble() - 0.5) * 6.5,
          flip: _rng.nextDouble() * math.pi * 2,
          vFlip: 3.5 + _rng.nextDouble() * 5.0,
          swayPhase: _rng.nextDouble() * math.pi * 2,
          swayAmp: 16 + _rng.nextDouble() * 24,
          color: _palette[_rng.nextInt(_palette.length)],
          isStar: _rng.nextDouble() < 0.16,
          gravity: 0.16,
          drag: 0.995,
        ),
      );
    }

    for (final p in _pieces) {
      p.vy += p.gravity * dt;
      p.vx *= math.pow(p.drag, dt * 60).toDouble();
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.rot += p.vRot * dt;
      p.flip += p.vFlip * dt;
    }
    _pieces.removeWhere((p) => p.y > 1.18 || p.x < -0.15 || p.x > 1.15);

    for (final r in _rings) {
      r.age += dt;
    }
    _rings.removeWhere((r) => r.age >= r.maxAge);

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CelebrationPainter(
            pieces: _pieces,
            rings: _rings,
            elapsed: _elapsed,
            stars: widget.stars,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  _ConfettiPiece({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.w,
    required this.h,
    required this.rot,
    required this.vRot,
    required this.flip,
    required this.vFlip,
    required this.swayPhase,
    required this.swayAmp,
    required this.color,
    required this.isStar,
    required this.gravity,
    required this.drag,
  });

  double x, y, vx, vy, w, h, rot, vRot, flip, vFlip, swayPhase, swayAmp, gravity, drag;
  final Color color;
  final bool isStar;
}

class _SparkRing {
  _SparkRing({required this.age, required this.maxAge});
  double age;
  final double maxAge;
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter({
    required this.pieces,
    required this.rings,
    required this.elapsed,
    required this.stars,
  });

  final List<_ConfettiPiece> pieces;
  final List<_SparkRing> rings;
  final double elapsed;
  final int stars;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;

    // Rotating subtle golden sunburst rays behind the results card
    final rayAlpha = (stars >= 3 ? 0.16 : 0.10) * math.min(1.0, elapsed / 0.35);
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(elapsed * 0.18);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height) * 0.65;
    final rayPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          EmpireColors.accent.withValues(alpha: rayAlpha * 1.4),
          EmpireColors.accent.withValues(alpha: rayAlpha * 0.4),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: maxR));
    const rays = 12;
    for (int i = 0; i < rays; i++) {
      final a0 = (i / rays) * math.pi * 2;
      final a1 = a0 + math.pi / rays * 0.58;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(math.cos(a0) * maxR, math.sin(a0) * maxR)
        ..lineTo(math.cos(a1) * maxR, math.sin(a1) * maxR)
        ..close();
      canvas.drawPath(path, rayPaint);
    }
    canvas.restore();

    // Expanding celebratory shockwave rings
    for (final r in rings) {
      final t = (r.age / r.maxAge).clamp(0.0, 1.0);
      final rad = (0.06 + t * 0.56) * math.max(size.width, size.height);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.0 - t) * 5.0
        ..color = EmpireColors.accentBright.withValues(alpha: (1.0 - t) * 0.45);
      canvas.drawCircle(Offset(cx, cy), rad, paint);
    }

    // Tumbling foil confetti pieces & mini stars
    final pPaint = Paint()..style = PaintingStyle.fill;
    for (final p in pieces) {
      final px = p.x * size.width + math.sin(elapsed * 3.2 + p.swayPhase) * p.swayAmp;
      final py = p.y * size.height;
      final flipScale = math.cos(p.flip);
      final sheen = 0.68 + 0.32 * flipScale.abs();
      pPaint.color = Color.lerp(p.color, Colors.white, sheen > 0.90 ? 0.42 : 0.0)!
          .withValues(alpha: 0.94);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rot);
      if (p.isStar) {
        final s = p.w * 0.72;
        final star = Path();
        for (int k = 0; k < 8; k++) {
          final a = (k / 8) * math.pi * 2;
          final rr = k.isEven ? s : s * 0.42;
          final sx = math.cos(a) * rr * (0.45 + 0.55 * flipScale.abs());
          final sy = math.sin(a) * rr;
          if (k == 0) {
            star.moveTo(sx, sy);
          } else {
            star.lineTo(sx, sy);
          }
        }
        star.close();
        canvas.drawPath(star, pPaint);
      } else {
        canvas.scale(1.0, 0.25 + 0.75 * flipScale.abs());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h),
            const Radius.circular(1.4),
          ),
          pPaint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) => true;
}
