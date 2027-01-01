extends Node2D
## The 2D shaders and the pictures of light at work. The sprites are the 3D bodies of the shelf, taken as 56 x 56 pixels when the scene begins, so one
## animator serves 2D games too (the kit `sprite` bakes whole sheets of them: SprBake). Picture: side.png.

const SHELF: String = "res://art/shelf/"
const DOT: float = 4.0

var foe: Sprite2D
var ring: ColorRect
var burst: Sprite2D
var time: float = 0.75
var walks: Array[Texture2D] = []
var hero: Sprite2D


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_back()
	for i in 8:
		walks.append(await _take("rogue/Rogue_Hooded.glb", ["2H_Crossbow"], "Walking_A", i / 8.0))
	hero = _sprite(walks[0], 230)
	var talk := _sprite(await _take("knight/Knight.glb", ["1H_Sword", "Round_Shield"], "Idle_B", 0.2), 470)
	talk.material = load(SHELF + "outline_2d/outline_2d.tres")
	foe = _sprite(await _take("skeleton_warrior/Skeleton_Warrior.glb", [], "Hit_A", 0.45), 800)
	foe.scale.x *= -1.0
	foe.material = load(SHELF + "dissolve_2d/dissolve_2d.tres").duplicate()
	_lights()
	ring = _pane("shockwave", Rect2(640, 170, 330, 330))
	var water := _pane("water_2d", Rect2(0, 470, 1280, 250))
	(water.material as ShaderMaterial).set_shader_parameter("dot_px", DOT)
	_pane("blur", Rect2(985, 215, 250, 180))
	var word := Label.new()
	word.text = "PAUSE"
	word.position = Vector2(985, 280)
	word.size.x = 250
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.add_theme_font_size_override("font_size", 36)
	add_child(word)


func _process(delta: float) -> void:
	if ring == null:
		return
	time += delta
	var beat := fmod(time, 2.4) / 2.4
	(foe.material as ShaderMaterial).set_shader_parameter("amount", clampf(beat * 1.3, 0.0, 1.0))
	(ring.material as ShaderMaterial).set_shader_parameter("progress", clampf(beat * 1.5, 0.0, 1.0))
	burst.modulate.a = 1.0 - beat
	burst.scale = Vector2.ONE * (0.7 + beat * 0.4)
	hero.texture = walks[int(time * 8.0) % 8]


## A picture of a body in a pose, small, with clear air around it.
func _take(file: String, things: Array, move: String, t: float) -> Texture2D:
	var room := SubViewport.new()
	room.size = Vector2i(56, 56)
	room.transparent_bg = true
	room.own_world_3d = true
	room.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(room)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = 2.7
	room.add_child(eye)
	eye.look_at_from_position(Vector3(0, 1.25, 5), Vector3(0, 1.25, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, -40, 0)
	sun.light_energy = 1.1
	room.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("7a70b8")
	room.add_child(world)
	var body := ShfBody.make(load(SHELF + file))
	room.add_child(body)
	body.hold(things)
	body.rotation_degrees.y = 235
	body.snap(move, "loop", t)
	for i in 3:
		await RenderingServer.frame_post_draw
	var picture := ImageTexture.create_from_image(room.get_texture().get_image()) if DisplayServer.get_name() != "headless" else ImageTexture.create_from_image(Image.create_empty(56, 56, false, Image.FORMAT_RGBA8))
	room.queue_free()
	return picture


func _sprite(picture: Texture2D, x: float) -> Sprite2D:
	var one := Sprite2D.new()
	one.texture = picture
	one.scale = Vector2.ONE * DOT
	one.position = Vector2(x, 326)
	add_child(one)
	return one


func _pane(item: String, place: Rect2) -> ColorRect:
	var pane := ColorRect.new()
	pane.position = place.position
	pane.size = place.size
	pane.material = load(SHELF + "%s/%s.tres" % [item, item]).duplicate()
	add_child(pane)
	return pane


func _light(picture: String, at: Vector2, size: float, color: Color) -> Sprite2D:
	var light := Sprite2D.new()
	light.texture = load(SHELF + "lights/%s.png" % picture)
	light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	light.position = at
	light.scale = Vector2.ONE * size
	light.modulate = color
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = add
	add_child(light)
	return light


func _lights() -> void:
	burst = _light("burst_thin", Vector2(805, 335), 0.8, Color("ffb060"))
	_light("glow_wide", Vector2(1100, 130), 1.6, Color("ffd9a0"))
	_light("glow", Vector2(1100, 130), 0.6, Color("fff2d8"))
	for i in 9:
		_light("star_four" if i % 2 else "glint", Vector2(60 + i * 137, 40 + (i * 83) % 120), 0.12 + 0.05 * (i % 3), Color("cfd8ff"))


func _back() -> void:
	var sky := TextureRect.new()
	var fall := GradientTexture2D.new()
	fall.gradient = Gradient.new()
	fall.gradient.colors = PackedColorArray([Color("1f1a48"), Color("e8806a")])
	fall.fill_to = Vector2(0, 1)
	fall.height = 118
	sky.texture = fall
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	sky.size = Vector2(1280, 470)
	add_child(sky)
	for row in 2:
		for i in 9:
			var hill := Polygon2D.new()
			var top := 120.0 + (i * 71 + row * 37) % 90 - row * 50
			hill.polygon = PackedVector2Array([Vector2(-150, 0), Vector2(-20, -top), Vector2(24, -top * 0.78), Vector2(160, 0)])
			hill.position = Vector2(i * 165 + row * 80, 440)
			hill.color = Color("6b4378") if row == 0 else Color("3a2454")
			add_child(hill)
	var ground := ColorRect.new()
	ground.color = Color("241a33")
	ground.position = Vector2(0, 432)
	ground.size = Vector2(1280, 38)
	add_child(ground)
	var edge := ColorRect.new()
	edge.color = Color("5a8a5a")
	edge.position = Vector2(0, 432)
	edge.size = Vector2(1280, 8)
	add_child(edge)
