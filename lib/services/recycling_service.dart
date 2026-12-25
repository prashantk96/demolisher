import '../models/material_type.dart';

/// Computes recycling sale values and upgrade costs for the Recycling Centre.
class RecyclingService {
  const RecyclingService();

  static const int maxFacilityLevel = 5;

  /// Each facility level adds +18% resale value to all recycled materials.
  double priceMultiplier(int facilityLevel) => 1.0 + (facilityLevel - 1) * 0.18;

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
