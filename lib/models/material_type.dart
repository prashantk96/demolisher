import 'package:flutter/material.dart';

/// Material classifications used for structural physics, visuals, and recycling.
enum MaterialType {
  concrete,
  brick,
  steel,
  wood,
  glass,
  mixedWaste,
}

/// Fictional structural & recycling properties for each building material.
class MaterialSpec {
  const MaterialSpec({
    required this.type,
    required this.label,
    required this.density,
    required this.friction,
    required this.restitution,
    required this.durabilityPerArea,
    required this.impactResistance,
    required this.connectionStrength,
    required this.recycleValuePerUnit,
    required this.baseColor,
    required this.accentColor,
    required this.strokeColor,
  });

  final MaterialType type;
  final String label;
  final double density;
  final double friction;
  final double restitution;
  final double durabilityPerArea;
  final double impactResistance;
  final double connectionStrength;
  final int recycleValuePerUnit;
  final Color baseColor;
  final Color accentColor;
  final Color strokeColor;
}

class MaterialCatalog {
  MaterialCatalog._();

  static const Map<MaterialType, MaterialSpec> specs = {
    MaterialType.concrete: MaterialSpec(
      type: MaterialType.concrete,
      label: 'Concrete',
      density: 2.35,
      friction: 0.72,
      restitution: 0.05,
      durabilityPerArea: 95,
      impactResistance: 3.4,
      connectionStrength: 420,
      recycleValuePerUnit: 22,
      baseColor: Color(0xFF8E97A1),
      accentColor: Color(0xFF6B747E),
      strokeColor: Color(0xFF3E4650),
    ),
    MaterialType.brick: MaterialSpec(
      type: MaterialType.brick,
      label: 'Brick',
      density: 1.75,
      friction: 0.78,
      restitution: 0.04,
      durabilityPerArea: 58,
      impactResistance: 2.1,
      connectionStrength: 240,
      recycleValuePerUnit: 18,
      baseColor: Color(0xFF9F4436),
      accentColor: Color(0xFF7B3126),
      strokeColor: Color(0xFF471E18),
    ),
    MaterialType.steel: MaterialSpec(
      type: MaterialType.steel,
      label: 'Steel',
      density: 3.2,
      friction: 0.50,
      restitution: 0.12,
      durabilityPerArea: 165,
      impactResistance: 5.5,
      connectionStrength: 780,
      recycleValuePerUnit: 48,
      baseColor: Color(0xFF566575),
      accentColor: Color(0xFF7C4D34), // light industrial rust
      strokeColor: Color(0xFF28313A),
    ),
    MaterialType.wood: MaterialSpec(
      type: MaterialType.wood,
      label: 'Wood',
      density: 0.90,
      friction: 0.65,
      restitution: 0.08,
      durabilityPerArea: 38,
      impactResistance: 1.6,
      connectionStrength: 170,
      recycleValuePerUnit: 14,
      baseColor: Color(0xFF8E623A),
      accentColor: Color(0xFF6A4728),
      strokeColor: Color(0xFF3E2916),
    ),
    MaterialType.glass: MaterialSpec(
      type: MaterialType.glass,
      label: 'Glass',
      density: 0.75,
      friction: 0.25,
      restitution: 0.10,
      durabilityPerArea: 16,
      impactResistance: 0.8,
      connectionStrength: 95,
      recycleValuePerUnit: 16,
      baseColor: Color(0x9979B7D9),
      accentColor: Color(0xCCF0F9FF),
      strokeColor: Color(0xFF2B5972),
    ),
    MaterialType.mixedWaste: MaterialSpec(
      type: MaterialType.mixedWaste,
      label: 'Mixed Waste',
      density: 1.4,
      friction: 0.7,
      restitution: 0.05,
      durabilityPerArea: 45,
      impactResistance: 1.8,
      connectionStrength: 150,
      recycleValuePerUnit: 8,
      baseColor: Color(0xFF6B655D),
      accentColor: Color(0xFF4D4841),
      strokeColor: Color(0xFF2E2A25),
    ),
  };

  static MaterialSpec of(MaterialType type) => specs[type]!;
}
