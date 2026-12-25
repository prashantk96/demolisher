# Demolition Empire — Asset Manifest

This project ships with **zero missing-asset crashes**: all 2.5D machinery, building textures, progressive cracks, dust/smoke/sparks, and parallax environments are rendered procedurally via Flutter/Flame `Canvas` shaders & paints.

To upgrade visuals and audio to pre-rendered studio assets, drop the following optional files into `assets/` and declare them under `flutter: assets:` in `pubspec.yaml`:

## Audio (`assets/audio/`) — Consumed safely by `AudioService`
| File | Usage | Status |
|---|---|---|
| `concrete_crack.wav` | Concrete impact / fracture | Optional placeholder slot |
| `brick_break.wav` | Brick shattering | Optional placeholder slot |
| `glass_shatter.wav` | Window pane breakage | Optional placeholder slot |
| `metal_impact.wav` | Steel beam collision / sparks | Optional placeholder slot |
| `wood_crack.wav` | Timber beam break | Optional placeholder slot |
| `rubble_collapse.wav` | Multi-block collapse rumble | Optional placeholder slot |
| `hydraulic_move.wav` | Boom / stick actuator hiss | Optional placeholder slot |
| `wrecking_ball.wav` | Heavy iron ball impact | Optional placeholder slot |
| `mission_complete.wav` | Contract completion fanfare | Optional placeholder slot |

## Sprites (`assets/images/`) — Future pre-rendered 3D sprite swap
Currently rendered procedurally inside:
- `lib/game/machinery/excavator_machine.dart` (tracks, cab, hydraulic cylinders, 4 attachments)
- `lib/game/machinery/other_machines.dart` (wrecking crane, bulldozer, wheel loader, dump truck)
- `lib/game/buildings/structural_component.dart` (brick, concrete, steel, wood, glass, damage cracks, rebar)
- `lib/game/environments/industrial_backdrop.dart` (sky, sun/moon, clouds, mountains, skyline)
