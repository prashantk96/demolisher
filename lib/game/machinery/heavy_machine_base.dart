import 'package:flame/components.dart';
import '../../models/machine_model.dart';
import 'machine_controls.dart';

/// Shared interface for playable heavy demolition & construction machinery.
abstract class HeavyMachineBase extends Component {
  HeavyMachineBase({
    required this.machineType,
    required this.spec,
    this.powerMultiplier = 1.0,
    this.speedMultiplier = 1.0,
    this.fuelEfficiencyMultiplier = 1.0,
    this.durabilityMultiplier = 1.0,
    this.headlightsEnabled = false,
    super.priority,
  });

  final MachineType machineType;
  final MachineSpec spec;
  final double powerMultiplier;
  final double speedMultiplier;
  final double fuelEfficiencyMultiplier;
  final double durabilityMultiplier;
  bool headlightsEnabled;

  double fuel = 100;
  double maxFuel = 100;
  double health = 100;
  double maxHealth = 100;
  int cargoLoaded = 0;

  Vector2 get focusPoint;
  void applyInput(MachineControlInput input, double dt);
  void resetToSpawn(Vector2 spawnPos);

  void consumeFuel(double amount) {
    final scaled = amount / fuelEfficiencyMultiplier;
    fuel = (fuel - scaled).clamp(0.0, maxFuel);
  }
}
