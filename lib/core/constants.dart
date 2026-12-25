/// Global physics, economy, and gameplay constants.
/// All structural physics values are fictional gameplay approximations.
class GameConstants {
  GameConstants._();

  // Physics world (in Forge2D meters; positive Y is DOWN in Flame's coordinate space)
  static const double gravityY = 12.5;
  static const double fixedTimestep = 1 / 60;
  static const double maxFrameDelta = 0.05;
  static const double metersToPixels = 34.0;
  static const double groundY = 12.0;
  static const double worldMinX = -18.0;
  static const double worldMaxX = 34.0;

  // Performance limits
  static const int maxActiveDebrisLow = 45;
  static const int maxActiveDebrisMedium = 80;
  static const int maxActiveDebrisHigh = 120;
  static const int maxParticlesLow = 90;
  static const int maxParticlesMedium = 180;
  static const int maxParticlesHigh = 320;

  // Collision category bitmasks (Forge2D Filter)
  static const int catGround = 1 << 0;
  static const int catBuilding = 1 << 1;
  static const int catDebris = 1 << 2;
  static const int catMachine = 1 << 3;
  static const int catAttachment = 1 << 4;
  static const int catProtected = 1 << 5;

  // Starting player economy
  static const int startingCash = 1800;
  static const int startingTokens = 25;
  static const int dailyLoginBaseCash = 350;

  // Hive storage box names
  static const String progressBox = 'demolition_progress_v1';
  static const String settingsBox = 'demolition_settings_v1';
  static const String recordsBox = 'demolition_records_v1';
}

enum GraphicsQuality { low, medium, high }

enum TimeOfDayMode { day, evening, night }
