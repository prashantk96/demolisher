/// Simultaneous multitouch control state polled inside Flame's update loop.
/// Kept completely outside GetX reactive rebuilds for steady 60 FPS physics.
class MachineControlInput {
  bool moveLeft = false;
  bool moveRight = false;

  bool boomUp = false;
  bool boomDown = false;

  bool stickExtend = false;
  bool stickRetract = false;

  bool attachLeft = false;
  bool attachRight = false;

  bool activate = false;

  double sensitivity = 1.0;

  double get driveAxis => (moveRight ? 1.0 : 0.0) - (moveLeft ? 1.0 : 0.0);
  double get boomAxis => (boomUp ? 1.0 : 0.0) - (boomDown ? 1.0 : 0.0);
  double get stickAxis => (stickExtend ? 1.0 : 0.0) - (stickRetract ? 1.0 : 0.0);
  double get attachAxis => (attachRight ? 1.0 : 0.0) - (attachLeft ? 1.0 : 0.0);

  void resetAll() {
    moveLeft = false;
    moveRight = false;
    boomUp = false;
    boomDown = false;
    stickExtend = false;
    stickRetract = false;
    attachLeft = false;
    attachRight = false;
    activate = false;
  }
}
