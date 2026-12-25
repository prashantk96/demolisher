# Demolition Empire — Asset Manifest

## Generated Blender 4.0 Cycles Assets (Bundled in `pubspec.yaml`)
| File | Type | Usage |
|---|---|---|
| `assets/renders/demolition_empire_hero.png` | 960×540 Cycles + Compositor render (AgX, Fog Glow, Color Balance) | MainMenuScreen hero card artwork |
| `assets/images/blender/excavator_hero_sprite.png` | 512×320 transparent orthographic sprite | Articulated excavator preview sprite in GarageScreen |
| `assets/images/blender/concrete_column.png` | 192×384 transparent orthographic sprite | Pre-rendered beveled concrete column |
| `assets/images/blender/brick_wall.png` | 320×320 transparent orthographic sprite | Pre-rendered running-bond brick masonry |
| `assets/images/blender/steel_beam.png` | 512×128 transparent orthographic sprite | Pre-rendered rusted structural steel beam |
| `assets/images/blender/rubble_chunk.png` | 224×224 transparent orthographic sprite | Sculpted fractured concrete rubble boulder |

Re-generate all Blender assets, `.blend` scenes, and motion-tracking template using [`blender/README.md`](blender/README.md).

## Offline 3D WebGL Engine (`assets/game3d/`)
| File | Type | Usage |
|---|---|---|
| `assets/game3d/demolition_empire_3d.html` | Self-contained WebGL HTML/JS engine (zero external CDN deps) | Default immersive 3D gameplay mode loaded via `webview_flutter` with bidirectional `EmpireBridge` (`GameplayScreen`) |

## Optional Audio Placeholders (`assets/audio/`) — Consumed safely by `AudioService`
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
