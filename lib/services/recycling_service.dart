import '../models/material_type.dart';

/// Computes recycling sale values and upgrade costs for the Recycling Centre.
class RecyclingService {
  const RecyclingService();

  static const int maxFacilityLevel = 5;

  /// Contract recycling bonus percentage: +10% at Lv.1 up to +30% at Lv.5.
  int recyclingBonusPct(int facilityLevel) =>
      (10 + (facilityLevel.clamp(1, maxFacilityLevel) - 1) * 5);

  /// Resale multiplier aligned to the +10%..+30% material recycling bonus.
  double priceMultiplier(int facilityLevel) =>
      1.0 + recyclingBonusPct(facilityLevel) / 100.0;

  int unitSalePrice(MaterialType type, int facilityLevel) {
    final base = MaterialCatalog.of(type).recycleValuePerUnit;
    return (base * priceMultiplier(facilityLevel)).round();
  }

  int totalValue(Map<MaterialType, int> inventory, int facilityLevel) {
    var sum = 0;
    inventory.forEach((type, qty) {
      sum += qty * unitSalePrice(type, facilityLevel);
    });
    return sum;
  }

  int upgradeCost(int currentLevel) => (900 * currentLevel * 1.45).round();
}
