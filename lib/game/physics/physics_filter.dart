import 'package:flame_forge2d/flame_forge2d.dart';
import '../../core/constants.dart';

class PhysicsFilters {
  PhysicsFilters._();

  static Filter ground() => Filter(
    categoryBits: GameConstants.catGround,
    maskBits: Filter.allCategories,
  );

  static Filter building() => Filter(
    categoryBits: GameConstants.catBuilding,
    maskBits: GameConstants.catGround |
        GameConstants.catBuilding |
        GameConstants.catDebris |
        GameConstants.catMachine |
        GameConstants.catAttachment |
        GameConstants.catProtected,
  );

  static Filter debris() => Filter(
    categoryBits: GameConstants.catDebris,
    maskBits: GameConstants.catGround |
        GameConstants.catBuilding |
        GameConstants.catMachine |
        GameConstants.catAttachment,
  );

  /// Machine chassis parts use negative groupIndex so linked arm segments
  /// never fight or jam against each other.
  static Filter machine({int group = -10}) => Filter(
    categoryBits: GameConstants.catMachine,
    maskBits: GameConstants.catGround |
        GameConstants.catBuilding |
        GameConstants.catDebris |
        GameConstants.catProtected,
    groupIndex: group,
  );

  static Filter attachment({int group = -10}) => Filter(
    categoryBits: GameConstants.catAttachment,
    maskBits: GameConstants.catGround |
        GameConstants.catBuilding |
        GameConstants.catDebris |
        GameConstants.catProtected,
    groupIndex: group,
  );
}
