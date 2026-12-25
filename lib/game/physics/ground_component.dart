import 'dart:ui';
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../core/constants.dart';
import '../../models/world_model.dart';
import 'physics_filter.dart';

/// Static ground slab, concrete foundation pad, and site boundary retaining walls.
class GroundComponent extends BodyComponent {
  GroundComponent({required this.worldDef}) : super(renderBody: false, priority: -5);

  final WorldDefinition worldDef;

  @override
  Body createBody() {
    final bodyDef = BodyDef(
      type: BodyType.static,
      position: Vector2.zero(),
      userData: this,
    );
    final body = world.createBody(bodyDef);

    // Main asphalt / soil floor extending across the site
    body.createShape(
      Polygon.offsetBox(
        34,
        1.5,
        center: Vector2(8, GameConstants.groundY + 1.5),
      ),
      ShapeDef(
        material: SurfaceMaterial(friction: 0.92, restitution: 0.04),
        filter: PhysicsFilters.ground(),
        enableHitEvents: true,
        userData: this,
      ),
    );

    // Left retaining wall
    body.createShape(
      Polygon.offsetBox(
        1.0,
        18,
        center: Vector2(GameConstants.worldMinX - 1.0, GameConstants.groundY - 12),
      ),
      ShapeDef(
        material: SurfaceMaterial(friction: 0.7, restitution: 0.1),
        filter: PhysicsFilters.ground(),
      ),
    );

    // Right retaining wall
    body.createShape(
      Polygon.offsetBox(
        1.0,
        18,
        center: Vector2(GameConstants.worldMaxX + 1.0, GameConstants.groundY - 12),
      ),
      ShapeDef(
        material: SurfaceMaterial(friction: 0.7, restitution: 0.1),
        filter: PhysicsFilters.ground(),
      ),
    );

    return body;
  }

  @override
  void render(Canvas canvas) {
    final gy = GameConstants.groundY;

    // Deep earth / sub-grade
    final earthPaint = Paint()
      ..shader = Gradient.linear(
        Offset(0, gy),
        Offset(0, gy + 5.0),
        [worldDef.groundColor, const Color(0xFF1A1815)],
      );
    canvas.drawRect(Rect.fromLTRB(-30, gy, 44, gy + 9), earthPaint);

    // Crushed asphalt band
    final asphaltPaint = Paint()..color = const Color(0xFF2B2E34);
    canvas.drawRect(Rect.fromLTRB(-22, gy, 38, gy + 0.42), asphaltPaint);

    // Reinforced concrete demolition foundation slab
    const slabLeft = 2.0;
    const slabRight = 25.0;
    final slabRect = Rect.fromLTRB(slabLeft, gy - 0.08, slabRight, gy + 0.36);
    canvas.drawRect(slabRect, Paint()..color = const Color(0xFF646C75));
    canvas.drawRect(
      Rect.fromLTRB(slabLeft, gy - 0.08, slabRight, gy + 0.04),
      Paint()..color = const Color(0xFF9AA3AD),
    );

    // Safety hazard stripe curbing along slab edges
    final stripePaint = Paint()..color = const Color(0xFFF59E0B);
    final darkPaint = Paint()..color = const Color(0xFF181C22);
    for (double x = slabLeft; x < slabRight - 0.4; x += 0.9) {
      canvas.drawRect(Rect.fromLTWH(x, gy + 0.18, 0.45, 0.14), stripePaint);
      canvas.drawRect(Rect.fromLTWH(x + 0.45, gy + 0.18, 0.45, 0.14), darkPaint);
    }

    // Subtle expansion joint marks
    final jointPaint = Paint()
      ..color = const Color(0x441E242C)
      ..strokeWidth = 0.04;
    for (double x = slabLeft + 2.0; x < slabRight; x += 2.0) {
      canvas.drawLine(Offset(x, gy - 0.08), Offset(x, gy + 0.18), jointPaint);
    }

    // Industrial recycling drop-off zone on far right
    final zoneRect = Rect.fromLTRB(26.2, gy - 0.05, 32.0, gy + 0.30);
    canvas.drawRect(zoneRect, Paint()..color = const Color(0xFF1E3A2F));
    canvas.drawRect(
      zoneRect,
      Paint()
        ..color = const Color(0xFF22C55E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.08,
    );
  }
}
