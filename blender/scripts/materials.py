"""Reusable procedural PBR material library for Blender 4.0.x (Demolition Empire)."""
import bpy


def _set_input(node, name, value):
    if name in node.inputs:
        node.inputs[name].default_value = value


def _clear_and_base(name):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    out.location = (600, 0)
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.location = (260, 0)
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat, nt, bsdf, out


def make_weathered_amber_paint():
    mat, nt, bsdf, _ = _clear_and_base("DE_AmberPaint")
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 9.0
    noise.inputs["Detail"].default_value = 8.0
    noise.inputs["Roughness"].default_value = 0.65

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.30
    ramp.color_ramp.elements[0].color = (0.48, 0.19, 0.01, 1.0)  # worn dirty amber
    ramp.color_ramp.elements[1].position = 0.68
    ramp.color_ramp.elements[1].color = (0.85, 0.38, 0.01, 1.0)  # rich Caterpillar yellow-orange
    nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])

    rough_ramp = nt.nodes.new("ShaderNodeMapRange")
    rough_ramp.inputs["To Min"].default_value = 0.26
    rough_ramp.inputs["To Max"].default_value = 0.62
    nt.links.new(noise.outputs["Fac"], rough_ramp.inputs["Value"])
    nt.links.new(rough_ramp.outputs["Result"], bsdf.inputs["Roughness"])

    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.08
    nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

    _set_input(bsdf, "Metallic", 0.32)
    _set_input(bsdf, "Coat Weight", 0.25)
    return mat


def make_dark_rubber_track():
    mat, nt, bsdf, _ = _clear_and_base("DE_RubberTrack")
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 18.0
    noise.inputs["Detail"].default_value = 6.0
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.04, 0.042, 0.045, 1.0)
    ramp.color_ramp.elements[1].color = (0.12, 0.11, 0.09, 1.0)  # dusty tread wear
    nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    _set_input(bsdf, "Roughness", 0.85)
    _set_input(bsdf, "Metallic", 0.15)
    return mat


def make_brushed_chrome():
    mat, _, bsdf, _ = _clear_and_base("DE_Chrome")
    _set_input(bsdf, "Base Color", (0.86, 0.88, 0.90, 1.0))
    _set_input(bsdf, "Metallic", 1.0)
    _set_input(bsdf, "Roughness", 0.14)
    return mat


def make_rusted_steel():
    mat, nt, bsdf, _ = _clear_and_base("DE_RustedSteel")
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 6.5
    noise.inputs["Detail"].default_value = 8.0
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.38
    ramp.color_ramp.elements[0].color = (0.14, 0.17, 0.21, 1.0)
    ramp.color_ramp.elements[1].position = 0.65
    ramp.color_ramp.elements[1].color = (0.34, 0.14, 0.06, 1.0)
    nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    _set_input(bsdf, "Metallic", 0.78)
    _set_input(bsdf, "Roughness", 0.46)
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.15
    nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_dark_gunmetal():
    mat, _, bsdf, _ = _clear_and_base("DE_Gunmetal")
    _set_input(bsdf, "Base Color", (0.09, 0.10, 0.12, 1.0))
    _set_input(bsdf, "Metallic", 0.65)
    _set_input(bsdf, "Roughness", 0.42)
    return mat


def make_tinted_glass():
    mat, _, bsdf, _ = _clear_and_base("DE_CabGlass")
    _set_input(bsdf, "Base Color", (0.38, 0.66, 0.80, 1.0))
    _set_input(bsdf, "Roughness", 0.06)
    _set_input(bsdf, "Metallic", 0.12)
    _set_input(bsdf, "Transmission Weight", 0.72)
    _set_input(bsdf, "IOR", 1.52)
    return mat


def make_concrete(name="DE_Concrete", bright=1.0):
    mat, nt, bsdf, _ = _clear_and_base(name)
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 7.5
    noise.inputs["Detail"].default_value = 10.0
    noise.inputs["Roughness"].default_value = 0.72
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.28 * bright, 0.29 * bright, 0.30 * bright, 1.0)
    ramp.color_ramp.elements[1].color = (0.55 * bright, 0.54 * bright, 0.52 * bright, 1.0)
    nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    _set_input(bsdf, "Roughness", 0.88)
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.22
    nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_brick_wall():
    mat, nt, bsdf, _ = _clear_and_base("DE_Brick")
    brick = nt.nodes.new("ShaderNodeTexBrick")
    brick.inputs["Scale"].default_value = 2.6
    brick.inputs["Color1"].default_value = (0.36, 0.08, 0.04, 1.0)
    brick.inputs["Color2"].default_value = (0.22, 0.05, 0.025, 1.0)
    brick.inputs["Mortar"].default_value = (0.42, 0.39, 0.35, 1.0)
    brick.inputs["Mortar Size"].default_value = 0.028
    brick.inputs["Brick Width"].default_value = 0.65
    brick.inputs["Row Height"].default_value = 0.25

    coord = nt.nodes.new("ShaderNodeTexCoord")
    mapping = nt.nodes.new("ShaderNodeMapping")
    mapping.inputs["Rotation"].default_value = (1.5708, 0.0, 0.0)
    nt.links.new(coord.outputs["Object"], mapping.inputs["Vector"])
    nt.links.new(mapping.outputs["Vector"], brick.inputs["Vector"])
    nt.links.new(brick.outputs["Color"], bsdf.inputs["Base Color"])
    _set_input(bsdf, "Roughness", 0.88)
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.42
    nt.links.new(brick.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_timber():
    mat, nt, bsdf, _ = _clear_and_base("DE_Timber")
    wave = nt.nodes.new("ShaderNodeTexWave")
    wave.inputs["Scale"].default_value = 4.5
    wave.inputs["Distortion"].default_value = 5.5
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.24, 0.13, 0.05, 1.0)
    ramp.color_ramp.elements[1].color = (0.48, 0.28, 0.12, 1.0)
    nt.links.new(wave.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    _set_input(bsdf, "Roughness", 0.78)
    return mat


def make_emission(name, color, strength):
    mat, _, bsdf, _ = _clear_and_base(name)
    _set_input(bsdf, "Base Color", (*color, 1.0))
    _set_input(bsdf, "Emission Color", (*color, 1.0))
    _set_input(bsdf, "Emission Strength", strength)
    _set_input(bsdf, "Roughness", 0.25)
    return mat


def make_dust_cloud():
    mat = bpy.data.materials.get("DE_DustCloud") or bpy.data.materials.new("DE_DustCloud")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    _set_input(bsdf, "Base Color", (0.76, 0.69, 0.59, 1.0))
    _set_input(bsdf, "Roughness", 0.98)
    _set_input(bsdf, "Alpha", 0.34)
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def build_library():
    return {
        "amber": make_weathered_amber_paint(),
        "track": make_dark_rubber_track(),
        "chrome": make_brushed_chrome(),
        "steel": make_rusted_steel(),
        "gunmetal": make_dark_gunmetal(),
        "glass": make_tinted_glass(),
        "concrete": make_concrete("DE_Concrete", 1.0),
        "ground": make_concrete("DE_GroundPad", 0.58),
        "brick": make_brick_wall(),
        "timber": make_timber(),
        "beacon": make_emission("DE_Beacon", (1.0, 0.42, 0.04), 14.0),
        "spark": make_emission("DE_Spark", (1.0, 0.78, 0.22), 26.0),
        "cone": make_emission("DE_SafetyCone", (0.98, 0.28, 0.02), 0.15),
        "dust": make_dust_cloud(),
    }
