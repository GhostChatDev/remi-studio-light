# Makes the models that the tests of the tool blender look at. A script for Blender: blender run script=model.py
# man.glb: a small man of boxes with 5 bones and the move walk. ball.glb: a round thing of 5120 triangles. plain.obj: a box without a picture.
import math

import bpy

NOW = bpy.context


def paint(name, colour):
    m = bpy.data.materials.new(name)
    if not m.node_tree:
        m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*colour, 1)
    return m


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def man():
    clear()
    bones = {"hip": ((0, 0, 0.8), (0, 0, 1.4)), "leg_l": ((0.12, 0, 0.8), (0.12, 0, 0)), "leg_r": ((-0.12, 0, 0.8), (-0.12, 0, 0)), "arm_l": ((0.3, 0, 1.35), (0.3, 0, 0.75)), "arm_r": ((-0.3, 0, 1.35), (-0.3, 0, 0.75))}
    bpy.ops.object.armature_add()
    rig = NOW.object
    rig.name = "Rig"
    bpy.ops.object.mode_set(mode="EDIT")
    rig.data.edit_bones.remove(rig.data.edit_bones[0])
    for name, (head, tail) in bones.items():
        b = rig.data.edit_bones.new(name)
        b.head, b.tail = head, tail
        if name != "hip":
            b.parent = rig.data.edit_bones["hip"]
    bpy.ops.object.mode_set(mode="OBJECT")
    coat, skin = paint("Coat", (0.1, 0.25, 0.6)), paint("Skin", (0.8, 0.5, 0.35))
    parts = [("hip", (0, 0, 1.1), (0.4, 0.25, 0.6), coat), ("hip", (0, 0, 1.6), (0.3, 0.3, 0.32), skin), ("hip", (0, -0.18, 1.58), (0.08, 0.12, 0.08), skin)]
    parts += [(n, (x, 0, 0.4), (0.17, 0.2, 0.8), coat) for n, x in (("leg_l", 0.12), ("leg_r", -0.12))] + [(n, (x, 0, 1.05), (0.14, 0.16, 0.6), skin) for n, x in (("arm_l", 0.3), ("arm_r", -0.3))]
    made = []
    for bone, at, size, colour in parts:
        bpy.ops.mesh.primitive_cube_add(size=1, location=at, scale=size)
        o = NOW.object
        bpy.ops.object.transform_apply(location=True, scale=True)
        o.data.materials.append(colour)
        o.vertex_groups.new(name=bone).add(range(8), 1, "REPLACE")
        made.append(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in made:
        o.select_set(True)
    NOW.view_layer.objects.active = made[0]
    bpy.ops.object.join()
    made[0].name = "Body"
    made[0].parent = rig
    made[0].modifiers.new("Rig", "ARMATURE").object = rig
    for name, sign in (("leg_l", 1), ("leg_r", -1), ("arm_l", -1), ("arm_r", 1)):
        b = rig.pose.bones[name]
        b.rotation_mode = "XYZ"
        for i in range(17):
            b.rotation_euler.x = sign * 0.6 * math.sin(i / 16 * 2 * math.pi)
            b.keyframe_insert("rotation_euler", frame=i)
    rig.animation_data.action.name = "walk"
    bpy.ops.export_scene.gltf(filepath="man.glb", export_format="GLB")


def ball():
    clear()
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, location=(0, 0, 1))
    for v in NOW.object.data.vertices:
        v.co *= 1 + 0.06 * math.sin(v.co.x * 9) * math.sin(v.co.y * 9) * math.sin(v.co.z * 9)
    for p in NOW.object.data.polygons:
        p.use_smooth = True
    NOW.object.data.materials.append(paint("Clay", (0.6, 0.3, 0.2)))
    bpy.ops.export_scene.gltf(filepath="ball.glb", export_format="GLB")


def plain():
    clear()
    bpy.ops.mesh.primitive_cube_add(size=100, location=(0, 0, 50), calc_uvs=False)
    bpy.ops.wm.obj_export(filepath="plain.obj", export_materials=False)


man()
ball()
plain()
print("made the models")
