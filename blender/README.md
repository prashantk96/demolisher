# Blender 4.0 3D Production Pipeline — Demolition Empire

This folder contains a complete, reproducible headless **Blender 4.0.x (`bpy`)** pipeline covering:

| Discipline | Script / Asset | Details |
|---|---|---|
| **3D Modeling** | `scripts/build_demolition_scene.py` | Articulated hydraulic excavator (beveled tracks, tread shoes, rollers, slewing turret, counterweight, cab glass & ROPS frame, hydraulic pistons, breaker tool), 2-storey masonry building, background tower crane, and safety cones |
| **Digital Sculpting** | `scripts/build_demolition_scene.py` | High-resolution fractured concrete rubble boulders & chipped slabs built with `SUBSURF` + `DISPLACE` (`CLOUDS`/`VORONOI`) procedural displacement |
| **Animation & Rigging** | `scripts/build_demolition_scene.py` | Hierarchical pivots (`BoomPivot`, `StickPivot`, `BreakerPivot`) with keyframed demolition strike cycle (`frames 1..48`) and pulsing cab beacon |
| **Visual Effects (VFX)** | `scripts/build_demolition_scene.py` | Active Rigid Body physics debris chunks, glowing spark streaks, and translucent dust clouds around impact |
| **Rendering** | Cycles CPU (`AgX` / `Filmic`) | Golden-hour physical Sun + cool sky fill, ray-traced soft shadows, glossy reflections on cab glass & chrome pistons |
| **Compositing** | Blender Compositor node tree | `Render Layers → Glare (FOG_GLOW) → ColorBalance (Lift/Gamma/Gain) → Composite` |
| **Motion Tracking** | `scripts/setup_motion_tracking.py` | Movie Clip Editor affine tracker setup, `Camera Solver` constraint, Cycles `is_shadow_catcher` ground plane, and `AlphaOver` live-action VFX composite graph |

## Reproduce & Re-render

```bash
# Build master .blend, hero Cycles render, and transparent 2.5D game sprites
blender --background --python blender/scripts/build_demolition_scene.py

# Create motion-tracking & live-action VFX template from your own footage
blender --background --python blender/scripts/setup_motion_tracking.py -- \
  --footage /path/to/site_video.mp4 \
  --scene blender/scenes/demolition_empire_master.blend \
  --out blender/scenes/demolition_empire_tracked.blend
```

## Outputs
- `blender/scenes/demolition_empire_master.blend` — full editable scene (open in Blender GUI)
- `blender/scenes/demolition_empire_tracked.blend` — motion-tracking VFX template
- `assets/renders/demolition_empire_hero.png` — Cycles composited hero beauty shot
- `assets/images/blender/` — transparent orthographic pre-rendered sprites for Flutter/Flame:
  - `excavator_hero_sprite.png`
  - `concrete_column.png`
  - `brick_wall.png`
  - `steel_beam.png`
  - `rubble_chunk.png`
