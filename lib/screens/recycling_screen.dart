import 'package:flutter/material.dart' hide MaterialType;
import 'package:get/get.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../models/material_type.dart';
import '../services/recycling_service.dart';

class RecyclingScreen extends StatelessWidget {
  const RecyclingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recycling Centre', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Obx(() => Text(
                '\$${c.progress.cash}',
                style: const TextStyle(fontWeight: FontWeight.w900, color: EmpireColors.success),
              )),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final lvl = c.progress.recyclingFacilityLevel;
        final upCost = c.recycling.upgradeCost(lvl);
        final maxed = lvl >= RecyclingService.maxFacilityLevel;
        final invMap = {for (final m in MaterialType.values) m: c.progress.materialUnits(m)};
        final totalVal = c.recycling.totalValue(invMap, lvl);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.recycling_rounded, color: EmpireColors.success, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Processing Plant Level $lvl',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                            ),
                            Text(
                              'Resale multiplier: ${(c.recycling.priceMultiplier(lvl) * 100).round()}%  •  Total inventory value: \$$totalVal',
                              style: const TextStyle(fontSize: 12, color: EmpireColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: (!maxed && c.progress.cash >= upCost) ? c.upgradeRecyclingFacility : null,
                        child: Text(maxed ? 'PLANT MAX' : 'UPGRADE \$$upCost'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: totalVal > 0 ? c.sellAllRecycledMaterials : null,
                        child: Text('SELL ALL (\$$totalVal)'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.2,
                  children: MaterialType.values.map((m) {
                    final spec = MaterialCatalog.of(m);
                    final qty = invMap[m] ?? 0;
                    final unit = c.recycling.unitSalePrice(m, lvl);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: spec.baseColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: spec.strokeColor),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(spec.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                                  Text('$qty units • \$$unit/ea', style: const TextStyle(fontSize: 11, color: EmpireColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
