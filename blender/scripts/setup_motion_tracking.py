"""Demolition Empire — Blender 4.0 Motion Tracking & Shadow-Catcher VFX Pipeline.

Usage:
  blender --background --python blender/scripts/setup_motion_tracking.py -- \\
    --footage /path/to/construction_site.mp4 \\
    --scene blender/scenes/demolition_empire_master.blend \\
    --out blender/scenes/demolition_empire_tracked.blend

What this script sets up automatically:
  1. Loads the live-action video clip into Blender's Movie Clip Editor.
  2. Configures tracking defaults (Affine motion model, normalized cross-correlation,
     keyframe selection, and optical-center refinement).
  3. Attaches a Camera Solver constraint to the main 3D camera.
  4. Adds a Cycles Shadow-Catcher ground plane so 3D excavator & falling debris
     shadows integrate seamlessly onto real asphalt/concrete footage.
  5. Builds a full Compositor node graph: Movie Clip -> AlphaOver with 3D Render Layer
     (including Fog Glow bloom & warm/cool color balance grade) -> Composite output.
"""
import argparse
import os
import sys
import bpy


def parse_args():
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1:]
    else:
        argv = []
    parser = argparse.ArgumentParser()
    parser.add_argument("--footage", required=False, default="", help="Path to real-world video clip (.mp4/.mov)")
    parser.add_argument("--scene", required=False, default="blender/scenes/demolition_empire_master.blend")
    parser.add_argument("--out", required=False, default="blender/scenes/demolition_empire_tracked.blend")
    return parser.parse_args(argv)


def main():
    args = parse_args()

    if os.path.exists(args.scene):
        bpy.ops.wm.open_mainfile(filepath=os.path.abspath(args.scene))
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)

    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.render.film_transparent = True

    clip = None
    if args.footage and os.path.exists(args.footage):
        clip = bpy.data.movieclips.load(os.path.abspath(args.footage))
        scene.render.resolution_x = clip.size[0]
        scene.render.resolution_y = clip.size[1]
        scene.frame_start = 1
        scene.frame_end = clip.frame_duration
        clip.tracking.settings.default_motion_model = "Affine"
        clip.tracking.settings.default_pattern_size = 21
        clip.tracking.settings.default_search_size = 71
        clip.tracking.settings.default_correlation_min = 0.78
        clip.tracking.settings.use_default_normalization = True
        clip.tracking.settings.refine_intrinsics_focal_length = True
        clip.tracking.settings.refine_intrinsics_principal_point = True
        print(f"[Tracking] Loaded movie clip: {clip.name} ({clip.size[0]}x{clip.size[1]}, {clip.frame_duration}f)")
    else:
        print("[Tracking] No --footage supplied; creating reusable tracking & shadow-catcher template.")

    # Camera Solver constraint on main camera
    cam = scene.camera
    if cam is None:
        bpy.ops.object.camera_add(location=(14, -18, 6))
        cam = bpy.context.active_object
        scene.camera = cam
    solver = cam.constraints.get("Camera Solver") or cam.constraints.new(type="CAMERA_SOLVER")
    solver.use_active_clip = True
    if clip is not None:
        solver.clip = clip

    # Shadow-catcher ground plane for photorealistic shadow integration
    catcher = bpy.data.objects.get("TrackingShadowCatcher")
    if catcher is None:
        bpy.ops.mesh.primitive_plane_add(size=80.0, location=(0, 0, 0))
        catcher = bpy.context.active_object
        catcher.name = "TrackingShadowCatcher"
    catcher.is_shadow_catcher = True

    # Compositor graph for live-action VFX integration
    scene.use_nodes = True
    nt = scene.node_tree
    nt.nodes.clear()

    rl = nt.nodes.new("CompositorNodeRLayers")
    rl.location = (-400, 120)

    glare = nt.nodes.new("CompositorNodeGlare")
    glare.glare_type = "FOG_GLOW"
    glare.quality = "HIGH"
    glare.threshold = 1.4
    glare.mix = -0.35
    glare.location = (-120, 120)

    bg_node = nt.nodes.new("CompositorNodeMovieClip")
    bg_node.location = (-400, -180)
    if clip is not None:
        bg_node.clip = clip

    scale = nt.nodes.new("CompositorNodeScale")
    scale.space = "RENDER_SIZE"
    scale.location = (-120, -180)

    alpha_over = nt.nodes.new("CompositorNodeAlphaOver")
    alpha_over.location = (180, 0)

    grade = nt.nodes.new("CompositorNodeColorBalance")
    grade.correction_method = "LIFT_GAMMA_GAIN"
    grade.lift = (0.97, 0.98, 1.01)
    grade.gamma = (1.0, 1.0, 0.99)
    grade.gain = (1.05, 1.01, 0.95)
    grade.location = (420, 0)

    comp = nt.nodes.new("CompositorNodeComposite")
    comp.location = (700, 0)

    nt.links.new(rl.outputs["Image"], glare.inputs["Image"])
    nt.links.new(bg_node.outputs["Image"], scale.inputs["Image"])
    nt.links.new(scale.outputs["Image"], alpha_over.inputs[1])
    nt.links.new(glare.outputs["Image"], alpha_over.inputs[2])
    nt.links.new(alpha_over.outputs["Image"], grade.inputs["Image"])
    nt.links.new(grade.outputs["Image"], comp.inputs["Image"])

    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(args.out))
    print(f"[Tracking] Saved motion-tracking template: {os.path.abspath(args.out)}")


if __name__ == "__main__":
    main()
