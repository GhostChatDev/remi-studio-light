class_name Knobs
extends RefCounted
## For test_pictures.gd: every number of every shader with another value that must be seen, and a small stage for each shader.

static var white: ImageTexture = _white()              # instead of a noise: then there is none
static var ALL: Dictionary = {
	"outline_3d": {"line_color": Color.RED, "width": 9.0, "thickest": 0.004},
	"force_field": {"color": Color.RED, "cells": 9.0, "cell_light": 2.0, "rim_power": 8.0, "rim_light": 0.0, "touch": 1.5, "hit": Vector4(0.2, 0.3, 0.9, 0.3)},
	"dissolve_3d": {"picture": white, "color": Color.BLUE, "noise": white, "amount": 0.8, "grain": 0.3, "upward": 1.0, "height": 6.0, "edge": 0.4, "edge_color": Color.BLUE, "edge_light": 0.0, "roughness": 0.05},
	"water_3d": {"shallow": Color.RED, "deep": Color.RED, "depth_far": 0.2, "foam_color": Color.RED, "foam_width": 2.0, "bend": 0.2, "wave": 0.6, "size": 1.5, "wind": Vector2(-3, 2), "ripples": white, "swell": white, "foam": white},
	"flag": {"color": Color.BLUE, "border": Color.BLUE, "border_width": 0.25, "sign_picture": white, "sign_size": 0.25, "size": Vector2(1.6, 1.5), "wave": 0.05, "speed": 1.4, "droop": 0.8, "noise": white},
	"liquid": {"color": Color.BLUE, "surface": Color.BLUE, "level": -0.03, "tilt": Vector2(0.6, 0), "glow": 2.5, "foam_line": 0.05, "bubbles": 0.0},
	"fire": {"noise": white, "light": 0.3, "speed": 2.2, "grain": 3.0, "softness": 1.0, "heart": Color.BLUE},
	"grass": {"root_color": Color.RED, "tip_color": Color.BLUE, "dry_color": Color.RED, "dry": 1.0, "wind": Vector2(-1, 0.2), "wind_speed": 5.0, "strength": 1.5, "gust": 2.0, "noise": white, "walkers": PackedVector4Array([Vector4(0, 0, 0, 1.4), Vector4(), Vector4(), Vector4()])},
	"leaves": {"shade": Color.RED, "lit": Color.BLUE, "radius": 3.0, "wind": Vector2(-1, 0.2), "strength": 2.0, "speed": 3.3},
	"outline_2d": {"line_color": Color.RED, "width": 4.0, "thin": true},
	"dissolve_2d": {"amount": 0.8, "noise": white, "grain": 4.0, "upward": 1.0, "edge": 0.4, "hot": Color.BLUE, "ember": Color.BLUE},
	"water_2d": {"tint": Color.RED, "deep": Color.RED, "line_color": Color.RED, "dot_px": 8.0, "waver": 20.0, "speed": 2.1, "swell": 9.0, "squeeze": 0.7, "noise": white},
	"blur": {"amount": 0.0, "radius": 0.1, "tint": Color(1, 0, 0, 0.5), "grey": 1.0},
	"shockwave": {"progress": 0.8, "push": 0.2, "thickness": 0.45, "split": 1.0, "glow": Color(1, 0, 0, 0.9)},
}
## What must move the outline and not only a colour, or the thing no longer does what it is for.
const OUTLINE: Dictionary = {
	"outline_3d": ["width", "thickest", "without"], "dissolve_3d": ["amount", "noise", "upward", "without"], "flag": ["wave", "droop", "speed", "noise", "without", "time"], "liquid": ["level", "tilt", "without"],
	"fire": ["noise", "softness", "time"], "grass": ["wind", "strength", "walkers", "time"], "leaves": ["wind", "strength", "time"], "outline_2d": ["width", "without"], "dissolve_2d": ["amount", "noise", "without"],
}
## These stand still when nobody changes a number.
const STILL: Array[String] = ["outline_3d", "dissolve_3d", "outline_2d", "dissolve_2d", "blur", "shockwave"]


static func _white() -> ImageTexture:
	var image := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


## Puts the shader to work in this room. {"look": its material, "off": takes it away, "on": puts it back}
static func stage(item: String, room: SubViewport) -> Dictionary:
	var look: ShaderMaterial = load("res://art/shelf/%s/%s.tres" % [item, item]).duplicate()
	return _flat(item, look, room) if item in ["outline_2d", "dissolve_2d", "water_2d", "blur", "shockwave"] else _deep(item, look, room)


static func _flat(item: String, look: ShaderMaterial, room: SubViewport) -> Dictionary:
	var on_it: CanvasItem
	if item.begins_with("outline") or item.begins_with("dissolve"):
		var sprite := Sprite2D.new()
		sprite.texture = _figure()
		sprite.scale = Vector2.ONE * 4.0
		sprite.position = Vector2(80, 80)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		on_it = sprite
		look.set_shader_parameter("amount", 0.4)
	else:
		for i in 100:                                  # a world of coloured fields
			var field := ColorRect.new()
			field.position = Vector2(i % 10, i / 10) * 16.0
			field.size = Vector2(16, 16)
			field.color = Color.from_hsv(fmod(i * 0.37, 1.0), 0.7, 0.35 + 0.6 * fmod(i * 0.61, 1.0))
			room.add_child(field)
		var pane := ColorRect.new()
		pane.size = Vector2(160, 160) if item != "water_2d" else Vector2(160, 90)
		pane.position.y = 160 - pane.size.y
		on_it = pane
		look.set_shader_parameter("progress", 0.45)
	on_it.material = look
	room.add_child(on_it)
	return {"look": look, "off": func() -> void: on_it.material = null, "on": func() -> void: on_it.material = look}


## A small sprite with holes and an empty edge.
static func _figure() -> ImageTexture:
	var image := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	for y in range(3, 21):
		for x in range(3, 21):
			if Vector2(x - 11.5, y - 11.5).length() < 9.0 and (x + y) % 9 > 1:
				image.set_pixel(x, y, Color(0.2, 0.5 + x * 0.02, 0.4))
	return ImageTexture.create_from_image(image)


static func _deep(item: String, look: ShaderMaterial, room: SubViewport) -> Dictionary:
	var eye := Camera3D.new()
	room.add_child(eye)
	eye.look_at_from_position(Vector3(0, 0.9, 2.6), Vector3.ZERO)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, -30, 0)
	room.add_child(sun)
	var on_it := MeshInstance3D.new()
	match item:
		"outline_3d":
			var skin := StandardMaterial3D.new()
			skin.next_pass = look
			on_it.mesh = CapsuleMesh.new()
			on_it.material_override = skin
			on_it.scale = Vector3.ONE * 0.8
			look.set_shader_parameter("thickest", 0.1)
			room.add_child(on_it)
			return {"look": look, "off": func() -> void: skin.next_pass = null, "on": func() -> void: skin.next_pass = look}
		"force_field":
			_block(room, Vector3(4, 0.4, 4), Vector3(0, -0.6, 0))
			on_it.mesh = SphereMesh.new()
			on_it.scale = Vector3.ONE * 1.8
		"dissolve_3d":
			var body := CapsuleMesh.new()
			body.radius = 0.6
			on_it.mesh = body
			look.set_shader_parameter("height", 1.0)
			look.set_shader_parameter("amount", 0.45)
			look.set_shader_parameter("picture", _figure())
		"water_3d":
			for i in 4:                                 # a bottom that rises to the shore
				_block(room, Vector3(3, 0.3, 0.75), Vector3(0, -1.0 + i * 0.3, 1.0 - i * 0.7))
			var plane := PlaneMesh.new()
			plane.size = Vector2(2.6, 2.6)
			plane.subdivide_width = 20
			plane.subdivide_depth = 20
			on_it.mesh = plane
		"flag":
			var cloth := QuadMesh.new()
			cloth.size = Vector2(2.4, 1.5)
			cloth.subdivide_width = 24
			cloth.subdivide_depth = 12
			on_it.mesh = cloth
			var sign_picture := GradientTexture2D.new()
			sign_picture.gradient = Gradient.new()
			sign_picture.gradient.colors = PackedColorArray([Color.WHITE, Color.TRANSPARENT])
			look.set_shader_parameter("sign_picture", sign_picture)
		"liquid":
			on_it.free()
			var potion := ShfLiquid.bottle(Color("d81e3a"), 0.6)
			on_it = potion.inside
			look = on_it.material_override
			potion.remove_child(on_it)
			potion.free()
			on_it.scale = Vector3.ONE * 8.0
		"fire":
			var fire: Node3D = load("res://art/shelf/fire/fire.tscn").instantiate()
			fire.position.y = -0.6
			room.add_child(fire)
			on_it.free()
			var flames: CPUParticles3D = fire.get_node("Flames")
			flames.material_override = look
			return {"look": look, "off": func() -> void: flames.visible = false, "on": func() -> void: flames.visible = true}
		"grass":
			var field := ShfGrass.field(Rect2(-1, -1, 2, 2), 160)
			field.material_override = look
			look.set_shader_parameter("dry_color", Color.BLUE)
			room.add_child(field)
			on_it.free()
			field.set_process(false)                    # it would tell the shader its own walkers
			return {"look": look, "off": func() -> void: field.material_override = null, "on": func() -> void: field.material_override = look}
		"leaves":
			var crown := ShfLeaves.crown(0.8, 200)
			look = crown.material_override
			room.add_child(crown)
			on_it.free()
			return {"look": look, "off": func() -> void: crown.material_override = null, "on": func() -> void: crown.material_override = look}
	on_it.material_override = look
	room.add_child(on_it)
	return {"look": look, "off": func() -> void: on_it.material_override = null, "on": func() -> void: on_it.material_override = look}


static func _block(room: SubViewport, size: Vector3, at: Vector3) -> void:
	var block := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	block.mesh = box
	block.position = at
	room.add_child(block)
