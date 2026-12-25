import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import '../../core/constants.dart';
import '../../models/world_model.dart';

/// Layered parallax industrial sky, skyline silhouettes, cranes, and weather tint.
class IndustrialBackdrop extends Component {
  IndustrialBackdrop({required this.worldDef}) : super(priority: -20);

  final WorldDefinition worldDef;
  double _time = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final gy = GameConstants.groundY;
    final top = gy - 26.0;

    // Sky gradient matching world time-of-day
    final skyPaint = Paint()
      ..shader = Gradient.linear(
        Offset(0, top),
        Offset(0, gy),
        [worldDef.skyTop, worldDef.skyBottom],
      );
    canvas.drawRect(Rect.fromLTRB(-34, top, 48, gy + 1), skyPaint);

    // Sun / moon atmospheric glow
    final sunPos = Offset(22.0, worldDef.timeOfDay == TimeOfDayMode.evening ? 4.8 : 0.2);
    final sunColor = switch (worldDef.timeOfDay) {
      TimeOfDayMode.day => const Color(0x55FFF9D2),
      TimeOfDayMode.evening => const Color(0x66FB923C),
      TimeOfDayMode.night => const Color(0x44CBD5E1),
    };
    canvas.drawCircle(sunPos, 5.2, Paint()..color = sunColor);
    canvas.drawCircle(
      sunPos,
      1.6,
      Paint()
        ..color = worldDef.timeOfDay == TimeOfDayMode.night
            ? const Color(0xFFE2E8F0)
            : const Color(0xFFFFF7CD),
    );

    // Twinkling stars in night mega-contract zones
    if (worldDef.timeOfDay == TimeOfDayMode.night) {
      final starPaint = Paint();
      for (var i = 0; i < 36; i++) {
        final sx = -18.0 + ((i * 7.3) % 54);
        final sy = -10.0 + ((i * 3.1) % 14);
        final tw = 0.4 + 0.6 * math.sin(_time * 2.0 + i).abs();
        starPaint.color = Color.fromRGBO(240, 248, 255, tw * 0.75);
        canvas.drawCircle(Offset(sx, sy), 0.08, starPaint);
      }
    }

    // Drifting clouds
    final cloudColor = worldDef.timeOfDay == TimeOfDayMode.night
        ? const Color(0x2294A3B8)
        : (worldDef.timeOfDay == TimeOfDayMode.evening
              ? const Color(0x44FED7AA)
              : const Color(0x70FFFFFF));
    final cloudPaint = Paint()..color = cloudColor;
    for (var i = 0; i < 6; i++) {
      final cx = ((-16.0 + i * 9.5 + _time * (0.28 + (i % 3) * 0.08)) % 56) - 18.0;
      final cy = -5.5 + (i % 3) * 2.4;
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 6.2, height: 1.5), cloudPaint);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx - 1.6, cy + 0.35), width: 3.2, height: 1.1), cloudPaint);
    }

    // Distant ridge / mountain silhouette for mountain world
    if (worldDef.id == 'mountain') {
      final mtn = Path()
        ..moveTo(-30, gy)
        ..lineTo(-14, gy - 9.5)
        ..lineTo(-2, gy - 4.5)
        ..lineTo(12, gy - 11.2)
        ..lineTo(26, gy - 5.2)
        ..lineTo(44, gy - 8.5)
        ..lineTo(44, gy)
        ..close();
      canvas.drawPath(mtn, Paint()..color = const Color(0x66313E48));
    }

    // Distant industrial skyline & tower cranes (adds huge scale depth)
    final silColor = worldDef.timeOfDay == TimeOfDayMode.night
        ? const Color(0xCC0F172A)
        : (worldDef.timeOfDay == TimeOfDayMode.evening
              ? const Color(0x663A2A3B)
              : const Color(0x44516A82));
    final sil = Paint()..color = silColor;
    final bldgs = [
      (-18.0, 4.8, 3.2),
      (-13.8, 7.6, 2.8),
      (-9.5, 3.9, 4.0),
      (-4.2, 6.1, 3.1),
      (20.5, 8.2, 3.5),
      (25.2, 5.4, 4.2),
      (30.4, 9.6, 3.6),
      (35.0, 6.0, 4.5),
    ];
    for (final (x, h, w) in bldgs) {
      canvas.drawRect(Rect.fromLTWH(x, gy - h, w, h), sil);
    }

    // Background construction tower crane silhouette
    final cranePaint = Paint()
      ..color = silColor
      ..strokeWidth = 0.22;
    canvas.drawLine(Offset(27.5, gy), Offset(27.5, gy - 14.5), cranePaint);
    canvas.drawLine(Offset(20.0, gy - 14.0), Offset(32.5, gy - 14.0), cranePaint);
  }
}
