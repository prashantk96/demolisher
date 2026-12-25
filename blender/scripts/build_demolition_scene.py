"""Demolition Empire — Master Blender 4.0 3D Modeling, Sculpting, Animation,
Rigid-Body VFX, Cycles Rendering & Compositing Pipeline.

Run headlessly:
  blender --background --python blender/scripts/build_demolition_scene.py
"""
import math
import os
import random
import sys
import bpy
from mathutils import Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", ".."))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

import materials as matlib  # noqa: E402

SCENES_DIR = os.path.join(PROJECT_ROOT, "blender", "scenes")
RENDERS_DIR = os.path.join(PROJECT_ROOT, "assets", "renders")
SPRITES_DIR = os.path.join(PROJECT_ROOT, "assets", "images", "blender")


def ensure_dirs():
    for d in (SCENES_DIR, RENDERS_DIR, SPRITES_DIR):
        os.makedirs(d, exist_ok=True)


def add_box(name, size, location, mat, rotation=(0, 0, 0), bevel=0.03, parent=None, coll=None):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location, rotation=rotation)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bevel > 0:
        bv = obj.modifiers.new("Bevel", type="BEVEL")
        bv.width = bevel
        bv.segments = 2
    if mat:
        obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if coll:
        for c in list(obj.users_collection):
            c.objects.unlink(obj)
        coll.objects.link(obj)
    return obj


def add_cyl(name, radius, depth, location, mat, rotation=(0, 0, 0), segs=20, parent=None, coll=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=radius, depth=depth, location=location, rotation=rotation)
    obj = bpy.context.active_object
    obj.name = name
    if mat:
        obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if coll:
        for c in list(obj.users_collection):
            c.objects.unlink(obj)
        coll.objects.link(obj)
    return obj


def add_sculpted_rubble(name, radius, location, mat, seed=1, coll=None):
    """Digital-sculpted fractured concrete boulder using Subsurf + Displace modifiers."""
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=radius, location=location)
    obj = bpy.context.active_object
    obj.name = name
    rng = random.Random(seed)
    obj.scale = (
        rng.uniform(0.85, 1.35),
        rng.uniform(0.75, 1.25),
        rng.uniform(0.55, 0.95),
    )
    bpy.ops.object.transform_apply(scale=True)

    sub = obj.modifiers.new("Subsurf", type="SUBSURF")
    sub.levels = 2
    sub.render_levels = 2

    tex = bpy.data.textures.new(f"SculptTex_{name}", type="VORONOI")
    tex.noise_scale = rng.uniform(0.28, 0.55)
    disp = obj.modifiers.new("SculptDisplace", type="DISPLACE")
    disp.texture = tex
    disp.strength = radius * 0.58
    disp.mid_level = 0.50

    bpy.ops.object.shade_flat()
    if mat:
        obj.data.materials.append(mat)
    if coll:
        for c in list(obj.users_collection):
            c.objects.unlink(obj)
        coll.objects.link(obj)
    return obj


def new_collection(name):
    c = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(c)
    return c


def build_excavator(mats, coll, origin=(-2.6, 0.0, 0.0)):
    root = bpy.data.objects.new("Excavator_Root", None)
    root.location = origin
    coll.objects.link(root)

    # 1. Undercarriage & dual caterpillar tracks
    for side, y in (("L", -1.15), ("R", 1.15)):
        add_box(f"TrackFrame_{side}", (3.8, 0.58, 0.62), (0, y, 0.48), mats["track"], bevel=0.14, parent=root, coll=coll)
        for idx, rx in enumerate((-1.55, -0.78, 0.0, 0.78, 1.55)):
            r = 0.34 if abs(rx) > 1.2 else 0.22
            add_cyl(
                f"Roller_{side}_{idx}", r, 0.66, (rx, y, 0.46), mats["gunmetal"],
                rotation=(math.pi * 0.5, 0, 0), parent=root, coll=coll,
            )
        # Individual tread shoes on top & bottom run
        for i in range(9):
            tx = -1.55 + i * 0.39
            add_box(f"TreadT_{side}_{i}", (0.28, 0.64, 0.07), (tx, y, 0.81), mats["track"], bevel=0.01, parent=root, coll=coll)
            add_box(f"TreadB_{side}_{i}", (0.28, 0.64, 0.07), (tx, y, 0.14), mats["track"], bevel=0.01, parent=root, coll=coll)

    # Cross axle & slewing turntable
    add_box("UndercarriageBeam", (1.6, 2.0, 0.36), (0, 0, 0.62), mats["gunmetal"], bevel=0.05, parent=root, coll=coll)
    add_cyl("SlewRing", 0.92, 0.28, (0, 0, 0.95), mats["gunmetal"], parent=root, coll=coll)

    # 2. Rotating Upper Turret
    turret = bpy.data.objects.new("Excavator_Turret", None)
    turret.location = (0, 0, 1.12)
    turret.parent = root
    coll.objects.link(turret)

    add_box("EngineHouse", (3.1, 2.25, 1.15), (-0.42, 0, 0.56), mats["amber"], bevel=0.12, parent=turret, coll=coll)
    add_box("Counterweight", (0.95, 2.32, 1.05), (-1.92, 0, 0.54), mats["gunmetal"], bevel=0.18, parent=turret, coll=coll)
    add_box("CounterweightStripe", (0.98, 2.36, 0.16), (-1.92, 0, 0.36), mats["amber"], bevel=0.02, parent=turret, coll=coll)
    add_cyl("ExhaustStack", 0.09, 1.05, (-1.15, 0.68, 1.52), mats["gunmetal"], parent=turret, coll=coll)
    add_cyl("ExhaustTip", 0.09, 0.22, (-1.22, 0.68, 2.06), mats["gunmetal"], rotation=(0, -0.55, 0), parent=turret, coll=coll)

    # Operator Cab + Glass + ROPS safety frame + Beacon
    add_box("CabShell", (1.42, 1.08, 1.48), (0.38, -0.56, 1.32), mats["gunmetal"], bevel=0.06, parent=turret, coll=coll)
    add_box("CabGlassFront", (0.06, 0.92, 1.12), (1.07, -0.56, 1.38), mats["glass"], bevel=0.01, parent=turret, coll=coll)
    add_box("CabGlassSide", (1.12, 0.06, 1.05), (0.38, -1.09, 1.38), mats["glass"], bevel=0.01, parent=turret, coll=coll)
    add_box("CabRoof", (1.52, 1.18, 0.12), (0.38, -0.56, 2.08), mats["amber"], bevel=0.03, parent=turret, coll=coll)
    beacon = add_cyl("CabBeacon", 0.11, 0.22, (0.28, -0.56, 2.25), mats["beacon"], parent=turret, coll=coll)

    # 3. Articulated Hydraulic Boom -> Stick -> Breaker Rig
    boom_pivot = bpy.data.objects.new("BoomPivot", None)
    boom_pivot.location = (0.72, 0.18, 0.68)
    boom_pivot.parent = turret
    coll.objects.link(boom_pivot)

    add_box("MainBoom", (4.15, 0.44, 0.56), (1.92, 0, 1.25), mats["amber"], rotation=(0, -0.58, 0), bevel=0.06, parent=boom_pivot, coll=coll)
    add_cyl("BoomCylinderL", 0.11, 1.9, (0.85, -0.34, 0.45), mats["gunmetal"], rotation=(0, 1.02, 0), parent=boom_pivot, coll=coll)
    add_cyl("BoomPistonL", 0.065, 1.6, (1.42, -0.34, 0.78), mats["chrome"], rotation=(0, 1.02, 0), parent=boom_pivot, coll=coll)
    add_cyl("BoomCylinderR", 0.11, 1.9, (0.85, 0.34, 0.45), mats["gunmetal"], rotation=(0, 1.02, 0), parent=boom_pivot, coll=coll)
    add_cyl("BoomPistonR", 0.065, 1.6, (1.42, 0.34, 0.78), mats["chrome"], rotation=(0, 1.02, 0), parent=boom_pivot, coll=coll)
    add_cyl("BoomElbowPin", 0.18, 0.62, (3.65, 0, 2.38), mats["chrome"], rotation=(math.pi * 0.5, 0, 0), parent=boom_pivot, coll=coll)

    stick_pivot = bpy.data.objects.new("StickPivot", None)
    stick_pivot.location = (3.65, 0, 2.38)
    stick_pivot.parent = boom_pivot
    coll.objects.link(stick_pivot)

    add_box("StickArm", (3.05, 0.34, 0.42), (1.15, 0, -0.92), mats["amber"], rotation=(0, 0.68, 0), bevel=0.05, parent=stick_pivot, coll=coll)
    add_cyl("StickCylinder", 0.09, 1.35, (-0.35, 0, 0.45), mats["gunmetal"], rotation=(0, 2.08, 0), parent=stick_pivot, coll=coll)
    add_cyl("StickPiston", 0.055, 1.15, (0.28, 0, 0.14), mats["chrome"], rotation=(0, 2.08, 0), parent=stick_pivot, coll=coll)
    add_cyl("StickTipPin", 0.15, 0.50, (2.28, 0, -1.84), mats["chrome"], rotation=(math.pi * 0.5, 0, 0), parent=stick_pivot, coll=coll)

    breaker_pivot = bpy.data.objects.new("BreakerPivot", None)
    breaker_pivot.location = (2.28, 0, -1.84)
    breaker_pivot.parent = stick_pivot
    coll.objects.link(breaker_pivot)

    add_box("BreakerHousing", (1.15, 0.42, 0.46), (0.58, 0, 0.0), mats["gunmetal"], bevel=0.05, parent=breaker_pivot, coll=coll)
    add_cyl("BreakerChisel", 0.095, 0.92, (1.42, 0, 0.0), mats["chrome"], rotation=(0, math.pi * 0.5, 0), parent=breaker_pivot, coll=coll)

    # 4. Keyframed Demolition Strike Animation (Frames 1..48)
    turret.rotation_euler = (0, 0, 0.06)
    turret.keyframe_insert("rotation_euler", frame=1)
    turret.rotation_euler = (0, 0, -0.02)
    turret.keyframe_insert("rotation_euler", frame=24)
    turret.rotation_euler = (0, 0, 0.06)
    turret.keyframe_insert("rotation_euler", frame=48)

    boom_pivot.rotation_euler = (0, -0.12, 0)
    boom_pivot.keyframe_insert("rotation_euler", frame=1)
    boom_pivot.rotation_euler = (0, 0.04, 0)
    boom_pivot.keyframe_insert("rotation_euler", frame=18)
    boom_pivot.rotation_euler = (0, -0.02, 0)
    boom_pivot.keyframe_insert("rotation_euler", frame=24)
    boom_pivot.rotation_euler = (0, -0.12, 0)
    boom_pivot.keyframe_insert("rotation_euler", frame=48)

    stick_pivot.rotation_euler = (0, -0.18, 0)
    stick_pivot.keyframe_insert("rotation_euler", frame=1)
    stick_pivot.rotation_euler = (0, 0.14, 0)
    stick_pivot.keyframe_insert("rotation_euler", frame=18)
    stick_pivot.rotation_euler = (0, -0.18, 0)
    stick_pivot.keyframe_insert("rotation_euler", frame=48)

    beacon.rotation_euler = (0, 0, 0)
    beacon.keyframe_insert("rotation_euler", frame=1)
    beacon.rotation_euler = (0, 0, math.pi * 4)
    beacon.keyframe_insert("rotation_euler", frame=48)

    return root


def build_destructible_site(mats, coll):
    # Concrete construction pad
    pad = add_box("GroundPad", (48, 42, 0.6), (4, 0, -0.3), mats["ground"], bevel=0.0, coll=coll)
    bpy.context.view_layer.objects.active = pad
    bpy.ops.rigidbody.object_add(type="PASSIVE")

    # Safety cones framing hero foreground
    for i, (cx, cy) in enumerate(((-0.5, -3.4), (5.8, -3.6), (9.2, -3.2))):
        bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=0.22, radius2=0.04, depth=0.62, location=(cx, cy, 0.31))
        cone = bpy.context.active_object
        cone.name = f"SafetyCone_{i}"
        cone.data.materials.append(mats["cone"])
        for c in list(cone.users_collection):
            c.objects.unlink(cone)
        coll.objects.link(cone)

    # 2-storey masonry & steel building being struck by excavator breaker
    bx = 6.2
    for row in range(2):
        z0 = row * 2.9
        # Concrete columns
        for col_x in (bx - 1.8, bx + 1.0, bx + 3.8):
            add_box(f"Col_F{row}_{col_x:.1f}", (0.52, 2.2, 2.7), (col_x, 0, z0 + 1.35), mats["concrete"], bevel=0.04, coll=coll)
        # Running-bond brick infill wall
        add_box(f"Wall_F{row}_R", (2.3, 1.9, 2.55), (bx + 2.4, 0.15, z0 + 1.28), mats["brick"], bevel=0.03, coll=coll)
        if row == 1:
            add_box("UpperGlassPane", (2.25, 0.12, 1.45), (bx - 0.4, -0.82, z0 + 1.55), mats["glass"], bevel=0.01, coll=coll)
            add_box("UpperParapet", (2.35, 1.8, 0.92), (bx - 0.4, 0.1, z0 + 0.46), mats["brick"], bevel=0.03, coll=coll)
        # Rusted steel I-beam / concrete floor slab
        add_box(f"Slab_F{row}", (6.4, 2.55, 0.36), (bx + 1.0, 0, z0 + 2.82), mats["steel"] if row == 1 else mats["concrete"], bevel=0.04, coll=coll)

    # Sculpted rubble pile + flying VFX chunks & sparks at impact zone
    rng = random.Random(42)
    for i in range(14):
        rx = rng.uniform(3.2, 6.2)
        ry = rng.uniform(-2.3, 1.6)
        rz = rng.uniform(0.22, 2.65)
        r_mat = mats["concrete"] if i % 3 != 0 else mats["brick"]
        rubble = add_sculpted_rubble(f"Rubble_{i}", rng.uniform(0.22, 0.48), (rx, ry, rz), r_mat, seed=100 + i, coll=coll)
        if rz > 0.65:
            bpy.context.view_layer.objects.active = rubble
            bpy.ops.rigidbody.object_add(type="ACTIVE")
            rubble.rigid_body.mass = 12.0

    # Glowing demolition spark streaks at breaker contact point
    impact = Vector((4.65, 0.18, 1.85))
    for i in range(12):
        ang = rng.uniform(0, math.pi * 2)
        elev = rng.uniform(-0.3, 0.9)
        dist = rng.uniform(0.35, 1.45)
        loc = impact + Vector((math.cos(ang) * dist, math.sin(ang) * dist * 0.6, elev * dist))
        add_box(
            f"Spark_{i}", (0.28, 0.035, 0.035), loc, mats["spark"],
            rotation=(0, -elev, ang), bevel=0.0, coll=coll,
        )

    # Translucent billowing impact dust puffs
    for i in range(6):
        dpos = impact + Vector((rng.uniform(-0.8, 1.2), rng.uniform(-0.9, 0.7), rng.uniform(-0.6, 1.3)))
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=rng.uniform(0.65, 1.25), location=dpos)
        puff = bpy.context.active_object
        puff.name = f"DustPuff_{i}"
        bpy.ops.object.shade_smooth()
        puff.data.materials.append(mats["dust"])
        for c in list(puff.users_collection):
            c.objects.unlink(puff)
        coll.objects.link(puff)

    # Background distant tower crane silhouette for industrial depth
    add_box("BgCraneMast", (0.75, 0.75, 15.0), (15.5, 9.5, 7.5), mats["amber"], bevel=0.02, coll=coll)
    add_box("BgCraneJib", (14.5, 0.65, 0.75), (11.5, 9.5, 14.8), mats["amber"], bevel=0.02, coll=coll)


def setup_lighting_and_compositor(scene):
    # Cycles CPU with adaptive sampling + filmic AgX color management
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.use_denoising = False
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = 0.03
    scene.cycles.threads_mode = "AUTO"
    try:
        scene.view_settings.view_transform = "AgX"
    except Exception:
        scene.view_settings.view_transform = "Filmic"
    scene.view_settings.exposure = -1.85

    # Physical Nishita Sky (Golden Hour!)
    world = scene.world or bpy.data.worlds.new("DE_World")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    sky = nt.nodes.new("ShaderNodeTexSky")
    sky.sky_type = "NISHITA"
    sky.sun_disc = True
    sky.sun_elevation = math.radians(11.5)
    sky.sun_rotation = math.radians(118.0)
    sky.dust_density = 2.2
    bg.inputs["Strength"].default_value = 0.22
    nt.links.new(sky.outputs["Color"], bg.inputs["Color"])
    nt.links.new(bg.outputs["Background"], out.inputs["Surface"])

    # Strong rim/key sun highlight lamp
    bpy.ops.object.light_add(type="SUN", location=(-6, -10, 12), rotation=(math.radians(70), 0, math.radians(-38)))
    sun = bpy.context.active_object
    sun.name = "KeySun"
    sun.data.energy = 1.6
    sun.data.color = (1.0, 0.78, 0.50)
    sun.data.angle = math.radians(1.8)

    # Compositor graph: Fog Glow bloom + cinematic Golden/Slate Color Balance
    scene.use_nodes = True
    cnt = scene.node_tree
    cnt.nodes.clear()
    rl = cnt.nodes.new("CompositorNodeRLayers")
    rl.location = (-360, 0)
    glare = cnt.nodes.new("CompositorNodeGlare")
    glare.glare_type = "FOG_GLOW"
    glare.quality = "MEDIUM"
    glare.threshold = 1.15
    glare.mix = -0.35
    glare.location = (-80, 0)
    grade = cnt.nodes.new("CompositorNodeColorBalance")
    grade.correction_method = "LIFT_GAMMA_GAIN"
    grade.lift = (0.94, 0.96, 1.02)
    grade.gamma = (1.01, 0.99, 0.96)
    grade.gain = (1.08, 1.01, 0.90)
    grade.location = (180, 0)
    comp = cnt.nodes.new("CompositorNodeComposite")
    comp.location = (460, 0)
    cnt.links.new(rl.outputs["Image"], glare.inputs["Image"])
    cnt.links.new(glare.outputs["Image"], grade.inputs["Image"])
    cnt.links.new(grade.outputs["Image"], comp.inputs["Image"])


def point_camera_at(cam, target):
    direction = Vector(target) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def render_hero(scene):
    bpy.ops.object.camera_add(location=(1.8, -17.8, 3.8))
    cam = bpy.context.active_object
    cam.name = "HeroCamera"
    cam.data.lens = 30.0
    point_camera_at(cam, (2.4, 0.0, 2.7))
    scene.camera = cam

    scene.frame_set(18)  # peak dramatic breaker strike pose!
    scene.render.film_transparent = False
    scene.render.resolution_x = 960
    scene.render.resolution_y = 540
    scene.cycles.samples = 36
    out_path = os.path.join(RENDERS_DIR, "demolition_empire_hero.png")
    scene.render.filepath = out_path
    bpy.ops.render.render(write_still=True)
    print(f"[Render] Saved hero shot -> {out_path}")


def render_transparent_sprite(scene, show_objs, out_name, cam_loc, target, ortho_scale, res=(512, 384), samples=16):
    # Hide everything except requested objects
    prev_hide = {}
    show_set = set(show_objs)
    for o in bpy.data.objects:
        if o.type in ("MESH",):
            prev_hide[o.name] = o.hide_render
            o.hide_render = o not in show_set

    prev_nodes = scene.use_nodes
    scene.use_nodes = False
    scene.render.film_transparent = True
    scene.render.resolution_x = res[0]
    scene.render.resolution_y = res[1]
    scene.cycles.samples = samples

    bpy.ops.object.camera_add(location=cam_loc)
    cam = bpy.context.active_object
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ortho_scale
    point_camera_at(cam, target)
    old_cam = scene.camera
    scene.camera = cam

    path = os.path.join(SPRITES_DIR, out_name)
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print(f"[Sprite] Saved {path}")

    scene.camera = old_cam
    bpy.data.objects.remove(cam, do_unlink=True)
    scene.use_nodes = prev_nodes
    scene.render.film_transparent = False
    for o in bpy.data.objects:
        if o.name in prev_hide:
            o.hide_render = prev_hide[o.name]


def collect_hierarchy_meshes(root_obj):
    out = []
    def walk(o):
        if o.type == "MESH":
            out.append(o)
        for ch in o.children:
            walk(ch)
    walk(root_obj)
    return out


def main():
    ensure_dirs()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.frame_start = 1
    scene.frame_end = 48
    scene.render.fps = 24
    bpy.ops.rigidbody.world_add()

    mats = matlib.build_library()
    exc_coll = new_collection("Excavator")
    site_coll = new_collection("DemolitionSite")

    exc_root = build_excavator(mats, exc_coll)
    build_destructible_site(mats, site_coll)
    setup_lighting_and_compositor(scene)

    blend_path = os.path.join(SCENES_DIR, "demolition_empire_master.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    print(f"[Blend] Saved master scene -> {blend_path}")

    # 1. Cinematic Golden-Hour Cycles Hero Render
    render_hero(scene)

    # 2. Pre-rendered transparent 2.5D game sprites for Flutter/Flame
    exc_meshes = collect_hierarchy_meshes(exc_root)
    render_transparent_sprite(
        scene, exc_meshes, "excavator_hero_sprite.png",
        cam_loc=(0.45, -15.0, 2.35), target=(0.45, 0.0, 2.35), ortho_scale=12.4, res=(512, 320), samples=18,
    )
    render_transparent_sprite(
        scene, [bpy.data.objects["Col_F0_4.4"]], "concrete_column.png",
        cam_loc=(4.4, -8.0, 1.35), target=(4.4, 0.0, 1.35), ortho_scale=3.2, res=(192, 384), samples=14,
    )
    render_transparent_sprite(
        scene, [bpy.data.objects["Wall_F0_R"]], "brick_wall.png",
        cam_loc=(8.6, -8.0, 1.28), target=(8.6, 0.15, 1.28), ortho_scale=3.2, res=(320, 320), samples=14,
    )
    render_transparent_sprite(
        scene, [bpy.data.objects["Slab_F1"]], "steel_beam.png",
        cam_loc=(7.2, -10.0, 5.72), target=(7.2, 0.0, 5.72), ortho_scale=6.8, res=(512, 128), samples=14,
    )
    scene.frame_set(1)
    r0 = bpy.data.objects["Rubble_0"]
    render_transparent_sprite(
        scene, [r0], "rubble_chunk.png",
        cam_loc=(r0.location.x, -4.0, r0.location.z),
        target=tuple(r0.location), ortho_scale=1.6, res=(192, 192), samples=14,
    )


if __name__ == "__main__":
    main()
