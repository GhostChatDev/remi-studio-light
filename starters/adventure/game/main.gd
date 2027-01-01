class_name GameMain
extends Node3D
## The whole game: title, play, won, lost. It builds the land, puts hero and foes into it and draws hearts and coins.

signal changed(mode: String)

static var hero: GameHero
static var playing: bool = false
static var _me: GameMain

var land: GameLand
var mode: String = "title"               # title, play, won, lost; show: the hero alone from near, for whoever dresses him
var light: Vector3
var hud := Control.new()
var foes: int = 0
var _t: float = 0.0
var comfort := GameComfort.new()
var _colours: int = 0
static var comfort_file: String = "user://comfort.cfg"      # a test uses its own
static var sharper_file: String = "user://sharper.cfg"      # the same name as in project.godot, which reads it at the start
var _flame: Node3D
var _sun := DirectionalLight3D.new()
var _sky := WorldEnvironment.new()


## The hero stands there to be looked at; the game waits.
func show_him() -> void:
	build()
	mode = "show"
	playing = false
	hero.state = "won"                       # he does nothing by himself
	hero.show_move("idle")
	TchPad.use("off")


## The world holds its breath for so many seconds.
static func stop(seconds: float) -> void:
	if _me != null and seconds > 0.0 and is_instance_valid(_me) and not _me.no_stop:
		Engine.time_scale = 0.05
		_me.get_tree().create_timer(seconds, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)

var no_stop: bool = false                # tests run faster than time


static func showing() -> bool:
	return _me != null and is_instance_valid(_me) and _me.mode == "show"


func _ready() -> void:
	_me = self
	ActInput.setup()
	TchPad.begin({"play": {"move": "stick", "buttons": GameData.THUMBS}, "menu": {"move": "stick", "buttons": [["A", "OK"]]}})
	TchPad.use("off")
	add_child(_sun)
	add_child(_sky)
	var over := CanvasLayer.new()
	add_child(over)
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	over.add_child(hud)
	add_child(comfort)
	var kept := ConfigFile.new()
	kept.load(comfort_file)
	GameComfort.easy = kept.get_value("comfort", "easy", false)
	_colours = kept.get_value("comfort", "colours", 0)
	comfort.colours(_colours)
	add_child(GameCamera.new())
	if GameData.STROKES:
		add_child(GameToon.strokes())
	build()
	if GameData.MUSIC != "":
		SndBox.music(GameData.MUSIC)


func _light() -> void:
	var s: Dictionary = GameData.SKIES[GameData.SKY]
	_sun.rotation_degrees = Vector3(s.down, s.round, 0)
	_sun.light_color = s.sun
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL      # everything is painted once more for the shadow, not four times
	_sun.directional_shadow_max_distance = 45.0
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var blue := ProceduralSkyMaterial.new()
	blue.sky_top_color = s.top
	blue.sky_horizon_color = s.low
	blue.ground_horizon_color = s.low
	blue.ground_bottom_color = s.water
	blue.sun_angle_max = 0.0
	e.sky.sky_material = blue
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	_sky.environment = e


func _exit_tree() -> void:
	TchPad.finish()
	Engine.time_scale = 1.0
	hero = null
	playing = false


func build() -> void:
	_light()
	if land != null:
		land.queue_free()
	land = GameLand.new()
	add_child(land)
	if GameData.AIR:
		land.add_child(GameAir.new())
	hero = GameHero.new()
	hero.position = land.spots.P[0] + Vector3(0, 0.1, 0)
	land.add_child(hero)
	for at: Vector3 in land.spots.get("f", []):
		var f := GameFoe.new()
		f.position = at + Vector3(0, 0.1, 0)
		land.add_child(f)
	foes = land.spots.get("f", []).size()
	for at: Vector3 in land.spots.get("o", []):
		var c := GameCoin.new()
		c.position = at + Vector3(0, 0.7, 0)
		land.add_child(c)
	light = land.spots.G[0]
	_flame = Node3D.new()
	_flame.position = light
	land.add_child(_flame)
	for i in 3:                                               # three rings that turn, and a drop of light
		var ring := MeshInstance3D.new()
		var mesh: PrimitiveMesh = TorusMesh.new() if i < 2 else SphereMesh.new()
		if mesh is TorusMesh:
			mesh.inner_radius = 0.62 + i * 0.22
			mesh.outer_radius = 0.70 + i * 0.22
			mesh.rings = 32
			mesh.ring_segments = 6
		else:
			mesh.radius = 0.30
			mesh.height = 0.72
			mesh.radial_segments = 16
			mesh.rings = 8
		ring.mesh = mesh
		ring.position.y = 1.1
		ring.material_override = GameToon.of(GameData.COLOURS.light, "glow")
		_flame.add_child(ring)


func start() -> void:
	if mode in ["won", "lost"]:
		build()
	mode = "play"
	playing = true
	_t = 0.0
	TchPad.use("play" if TchPad.on_a_phone() else "off")
	SndBox.play("select")
	changed.emit(mode)


func _physics_process(delta: float) -> void:
	_t += delta
	if _flame != null and is_instance_valid(_flame):
		_flame.get_child(0).rotation = Vector3(_t * 1.1, _t * 0.7, 0)
		_flame.get_child(1).rotation = Vector3(0.6, _t * -0.9, _t * 0.5)
		_flame.get_child(2).position.y = 1.1 + sin(_t * 2.0) * 0.08
	if mode == "play":
		if hero.global_position.distance_to(light) < 1.6:
			_end("won")
		elif hero.hp <= 0 and hero._t > 1.2:
			_end("lost")
	elif mode != "show" and _t > 0.5 and Input.is_action_just_pressed("act_jump"):
		start()
	elif mode == "title" and Input.is_action_just_pressed("act_down"):
		set_comfort(not GameComfort.easy, _colours)
	elif mode == "title" and Input.is_action_just_pressed("act_up"):
		set_comfort(GameComfort.easy, (_colours + 1) % GameComfort.COLOURS.size())
	elif mode == "title" and Input.is_action_just_pressed("act_left") and on_a_pc():
		set_sharper(not sharper())
	hud.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not mode in ["play", "show"] and _t > 0.5 and (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		if mode == "title" and event.position.y < hud.size.y * 0.16:      # the two switches along the top
			if event.position.x < hud.size.x * 0.5:
				set_comfort(not GameComfort.easy, _colours)
			else:
				set_comfort(GameComfort.easy, (_colours + 1) % GameComfort.COLOURS.size())
		elif on_a_pc() and event.position.y < hud.size.y * 0.24:
			set_sharper(not sharper())
		else:
			start()


## FSR 2.2: draws fewer points and makes them up, for a slow graphics card; the picture gets softer, so it is off unless a player wants it.
## Only on a PC, where the game can use the renderer it needs. A browser and a phone stay as they are.
static func on_a_pc() -> bool:
	return (OS.has_feature("windows") or OS.has_feature("linuxbsd") or OS.has_feature("macos")) and not OS.has_feature("web") and not OS.has_feature("mobile")


static func sharper() -> bool:
	return FileAccess.file_exists(sharper_file)


## It counts from the next start: the renderer is chosen before the game begins. Off takes the file away, and all is as it was made.
static func set_sharper(yes: bool) -> void:
	if not yes:
		DirAccess.remove_absolute(sharper_file)
		return
	var file := ConfigFile.new()
	file.set_value("rendering", "renderer/rendering_method", "forward_plus")
	file.set_value("rendering", "scaling_3d/mode", 2)
	file.set_value("rendering", "scaling_3d/scale", 0.77)
	file.save(sharper_file)


## Easy mode and the colours for the colour-blind, kept for the next time.
func set_comfort(easy: bool, colours: int) -> void:
	GameComfort.easy = easy
	_colours = colours
	comfort.colours(colours)
	var kept := ConfigFile.new()
	kept.set_value("comfort", "easy", easy)
	kept.set_value("comfort", "colours", colours)
	kept.save(comfort_file)


func _end(how: String) -> void:
	mode = how
	changed.emit(mode)
	playing = false
	_t = 0.0
	if how == "won":
		hero.state = "won"
		hero.show_move("lift_light" if hero.moves.has_animation("lift_light") else "idle", 0.15)
		GameBits.burst(self, light + Vector3(0, 1, 0), GameData.COLOURS.light, 30, -7.0, 0.1)
		SndBox.play("level_up")
	TchPad.use("off")


## Letters of this size, or smaller ones if the words would not fit: on a narrow screen nothing is cut.
static func letters(text: String, size: float, room: float) -> int:
	var wide := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size)).x
	return int(size * minf(1.0, room / maxf(wide, 1.0)))


## Drawn like everything else: flat, with the thin dark line.
func _draw_hud() -> void:
	var font := ThemeDB.fallback_font
	var view := hud.size
	var k := maxf(minf(view.y / 720.0, view.x / 640.0), 0.6)
	var ink: Color = GameData.COLOURS.ink
	var write := func(at: Vector2, text: String, size: int, colour: Color, part: float = 0.94) -> void:
		var big := letters(text, size * k, view.x * part)
		var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
		hud.draw_string_outline(font, at - Vector2(wide * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, int(maxf(size * 0.16, 5) * k), ink)
		hud.draw_string(font, at - Vector2(wide * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, colour)
	if mode == "show":
		return
	if mode == "title":
		var name_: String = ProjectSettings.get_setting("application/config/name")
		write.call(Vector2(view.x * 0.5, view.y * 0.27), name_, 76, GameData.COLOURS.paper)
		if fmod(_t, 1.2) < 0.8:
			write.call(Vector2(view.x * 0.5, view.y * 0.80), GameData.WORDS.begin_touch if TchPad.on_a_phone() else GameData.WORDS.begin, 32, GameData.COLOURS.light)
		if not TchPad.on_a_phone():
			write.call(Vector2(view.x * 0.5, view.y * 0.93), GameData.WORDS.keys, 20, GameData.COLOURS.paper)
		var ways := ["DOWN: ", "UP: "] if not TchPad.on_a_phone() else ["", ""]
		write.call(Vector2(view.x * 0.25, view.y * 0.09), "%sEASY %s" % [ways[0], "ON" if GameComfort.easy else "OFF"], 26, GameData.COLOURS.paper, 0.46)
		write.call(Vector2(view.x * 0.75, view.y * 0.09), "%sCOLOURS %s" % [ways[1], GameComfort.COLOURS[_colours]], 26, GameData.COLOURS.paper, 0.46)
		if on_a_pc():
			var next: String = " (next start)" if sharper() != (RenderingServer.get_current_rendering_method() == "forward_plus") else ""
			write.call(Vector2(view.x * 0.5, view.y * 0.18), "LEFT: FSR 2.2 %s%s" % ["ON" if sharper() else "OFF", next], 22, GameData.COLOURS.paper)
		return
	for i in int(GameData.HERO.hp):
		_heart(Vector2(38 + i * 40, 40) * k, 15.0 * k, GameData.COLOURS.hurt if i < hero.hp else Color(ink, 0.35))
	var at := Vector2(38, 86) * k if TchPad.on() else Vector2(view.x - 96 * k, 40 * k)          # under a finger's pause button nobody can read
	hud.draw_circle(at, 17 * k, ink)
	hud.draw_circle(at, 14 * k, GameData.COLOURS.coin)
	hud.draw_arc(at, 10 * k, 3.4, 4.9, 8, Color.WHITE, 2.5 * k)
	write.call(at + Vector2(46, 11) * k, str(hero.coins), 32, GameData.COLOURS.paper)
	if mode in ["won", "lost"]:
		write.call(Vector2(view.x * 0.5, view.y * 0.36), GameData.WORDS[mode], 68, GameData.COLOURS.light if mode == "won" else GameData.COLOURS.paper)
		if _t > 0.8:
			write.call(Vector2(view.x * 0.5, view.y * 0.80), GameData.WORDS.again_touch if TchPad.on_a_phone() else GameData.WORDS.again, 30, GameData.COLOURS.paper)


func _heart(at: Vector2, r: float, colour: Color) -> void:
	var shape := func(big: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in 26:
			var a := i * TAU / 26.0
			out.append(at + Vector2(16.0 * pow(sin(a), 3), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))) * big / 16.0)
		return out
	hud.draw_colored_polygon(shape.call(r + 3.0), GameData.COLOURS.ink)
	hud.draw_colored_polygon(shape.call(r), colour)
	hud.draw_arc(at + Vector2(-0.42, -0.30) * r, r * 0.26, 3.3, 5.0, 6, Color.WHITE, r * 0.16)
