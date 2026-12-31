class_name GameMain
extends Node3D
## The whole game: title, play, won, lost. It builds the town, puts the hero before the post and draws the letters, the sun and what people say.

signal changed(mode: String)

const SAY: float = 4.2                   # seconds a word stays

static var hero: GameHero
static var playing: bool = false
static var comfort_file: String = "user://comfort.cfg"      # a test uses its own

var land: GameLand
var place: GameTown
var mode: String = "title"               # title, play, won, lost
var hud := Control.new()
var comfort := GameComfort.new()
var left: Array[GameFolk] = []           # who still waits for a letter
var day: float = 90.0                    # seconds until the lamps go out
var clock: float = 0.0
var said: String = ""
var _said: float = 0.0
var _t: float = 0.0
var _colours: int = 0
var _sun := DirectionalLight3D.new()
var _sky := WorldEnvironment.new()
var _blue := ProceduralSkyMaterial.new()


func _ready() -> void:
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


func _exit_tree() -> void:
	TchPad.finish()
	hero = null
	playing = false


func build() -> void:
	if land != null:
		land.queue_free()
		for f in land.folk:
			f.remove_from_group("folk")
	place = GameTown.read(GameData.PLACE)
	land = GameLand.new(place)
	add_child(land)
	left = []
	for f in land.folk:
		if not f.home.is_empty():
			left.append(f)
	hero = GameHero.new()
	hero.position = place.spot(place.start()) + Vector3(0, 0.1, 0)
	hero.look = Vector3(0, 0, 1)
	hero.talked.connect(_talk)
	land.add_child(hero)
	hero.turn_to(hero.look, 1.0, 1.0)
	day = float(place.data.get("tour", 40.0)) * GameData.DAY
	clock = 0.0
	said = ""
	_set_light()
	_light(0.0)


func _set_light() -> void:
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL      # everything is painted once more for the shadow, not four times
	_sun.directional_shadow_max_distance = 42.0
	RenderingServer.directional_shadow_atlas_set_size(2048 if OS.has_feature("mobile") or OS.has_feature("web") else 4096, false)      # 32 bits: with 16 the shadow under the eaves has teeth
	_sun.shadow_bias = 0.05
	_sun.shadow_normal_bias = 1.5
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	_blue.sun_angle_max = 0.0
	e.sky.sky_material = _blue
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_depth_begin = GameData.HAZE[0]
	e.fog_depth_end = GameData.HAZE[1]
	e.fog_sun_scatter = 0.0
	e.fog_sky_affect = 0.0
	_sky.environment = e


## gone: 0 the light the town begins with, 1 night. By day it is evening after two thirds.
func _light(gone: float) -> void:
	var begin: String = place.data.get("sky", "day")
	var a: Dictionary = GameData.SKIES[begin]
	var b: Dictionary = GameData.SKIES.night
	var part := gone
	if begin == "day":
		b = GameData.SKIES.evening if gone < 0.66 else b
		a = a if gone < 0.66 else GameData.SKIES.evening
		part = smoothstep(0.3, 0.66, gone) if gone < 0.66 else smoothstep(0.66, 1.0, gone)
	var s := {}
	for what: String in a:
		s[what] = lerp(a[what], b[what], part)
	_sun.rotation_degrees = Vector3(s.down, s.round, 0)
	_sun.light_color = s.sun.lerp(Color.WHITE, 0.35 * float(GameData.SEASONS[place.data.get("season", "spring")].white))
	_sky.environment.fog_light_color = s.low
	_blue.sky_top_color = s.top
	_blue.sky_horizon_color = s.low
	_blue.ground_horizon_color = s.low
	_blue.ground_bottom_color = s.water
	land.shine(s)


func start() -> void:
	if mode in ["won", "lost"]:
		build()
	mode = "play"
	playing = true
	_t = 0.0
	TchPad.use("play" if TchPad.on_a_phone() else "off")
	SndBox.play("select")
	say(GameData.WORDS.start % left.size())
	changed.emit(mode)


func say(text: String) -> void:
	said = text
	_said = SAY


func _talk(to: GameFolk) -> void:
	SndBox.play("menu", to.global_position)
	if to in left:
		left.erase(to)
		to.take()
		hero.coins += 1
		say(GameData.THANKS[left.size() % GameData.THANKS.size()] % to.home.who)
		SndBox.play("heal", to.global_position)
		GameBits.burst(self, to.global_position + Vector3(0, 2.0, 0), GameData.COLOURS.light, 18, -4.0, 0.08)
	elif to.home.is_empty():
		var next := _nearest(to)
		say(hint(next.home) if next != null else GameData.WORDS.back)
	else:
		say(GameData.WORDS.wrong % to.home.who)


func _nearest(to: Node3D) -> GameFolk:
	var best: GameFolk = null
	for f in left:
		if best == null or f.position.distance_to(to.position) < best.position.distance_to(to.position):
			best = f
	return best


## What people say about the way to a house: which roof, on which side of the post, up or down, and what is near.
func hint(h: Dictionary) -> String:
	var at := GameTown.door(h)
	var from := place.start()
	var way := at - from
	var where := ""
	if absi(way.y) > 3:
		where = "up there, behind the post" if way.y < 0 else "down here, before the post"
	if absi(way.x) > 3:
		where += (", " if where != "" else "") + ("to the right" if way.x > 0 else "to the left")
	var beside: Array[String] = []
	if place.level(at) > place.level(from):
		beside.append("up the stairs")
	elif place.level(at) < place.level(from):
		beside.append("down the stairs")
	for r in 3:
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				var near := place.sign_at(at + Vector2i(x, z))
				if near == "=" and not "by the bridge" in beside:
					beside.append("by the bridge")
				elif near == "~" and not "by the water" in beside:
					beside.append("by the water")
	return "%s? The %s roof %s%s." % [h.who, h.roof, where if where != "" else "near the post", ", " + beside[-1] if not beside.is_empty() else ""]


func _physics_process(delta: float) -> void:
	_t += delta
	_said = maxf(_said - delta, 0.0)
	if mode == "play":
		if not GameComfort.easy:
			clock += delta
		if Engine.get_physics_frames() % 12 == 0:
			_light(clampf(clock / day, 0.0, 1.0))
		if left.is_empty() and hero.global_position.distance_to(place.spot(place.start())) < 1.6:
			_end("won")
		elif clock > day:
			_end("lost")
	elif _t > 0.5 and Input.is_action_just_pressed("act_jump"):
		start()
	elif mode == "title" and Input.is_action_just_pressed("act_down"):
		set_comfort(not GameComfort.easy, _colours)
	elif mode == "title" and Input.is_action_just_pressed("act_up"):
		set_comfort(GameComfort.easy, (_colours + 1) % GameComfort.COLOURS.size())
	hud.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if mode != "play" and _t > 0.5 and (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		if mode == "title" and event.position.y < hud.size.y * 0.16:      # the two switches along the top
			if event.position.x < hud.size.x * 0.5:
				set_comfort(not GameComfort.easy, _colours)
			else:
				set_comfort(GameComfort.easy, (_colours + 1) % GameComfort.COLOURS.size())
		else:
			start()


## Easy (the night waits) and the colours for the colour-blind, kept for the next time.
func set_comfort(easy: bool, colours: int) -> void:
	GameComfort.easy = easy
	_colours = colours
	comfort.colours(colours)
	var kept := ConfigFile.new()
	kept.set_value("comfort", "easy", easy)
	kept.set_value("comfort", "colours", colours)
	kept.save(comfort_file)


func stars() -> int:
	return 3 if clock < day * GameData.STARS[0] else 2 if clock < day * GameData.STARS[1] else 1


func _end(how: String) -> void:
	mode = how
	playing = false
	_t = 0.0
	said = ""
	hero.state = "won"
	if how == "won":
		hero.show_move("lift_light", 0.15)
		GameBits.burst(self, hero.global_position + Vector3(0, 1.8, 0), GameData.COLOURS.light, 30, -7.0, 0.1)
		SndBox.play("level_up")
	else:
		hero.show_move("idle", 0.2)
		SndBox.play("ko")
	TchPad.use("off")
	changed.emit(mode)


## Drawn like everything else: flat, with the thin dark line.
func _draw_hud() -> void:
	var font := ThemeDB.fallback_font
	var view := hud.size
	var k := maxf(minf(view.y / 720.0, view.x / 640.0), 0.5)
	var ink: Color = GameData.COLOURS.ink
	var paper: Color = GameData.COLOURS.paper
	var write := func(at: Vector2, text: String, size: float, colour: Color, middle: bool = true) -> void:
		var big := int(size * k)
		var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
		if middle and wide > view.x * 0.94:                      # a narrow screen: smaller, never cut
			big = int(big * view.x * 0.94 / wide)
			wide = view.x * 0.94
		var from := at - Vector2(wide * 0.5 if middle else 0.0, 0)
		hud.draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, int(maxf(size * 0.16, 5) * k), ink)
		hud.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, colour)
	var phone := TchPad.on_a_phone()
	if mode == "title":
		write.call(Vector2(view.x * 0.5, view.y * 0.27), ProjectSettings.get_setting("application/config/name"), 76, paper)
		write.call(Vector2(view.x * 0.5, view.y * 0.35), place.data.get("name", ""), 32, GameData.COLOURS.light)
		if fmod(_t, 1.2) < 0.8:
			write.call(Vector2(view.x * 0.5, view.y * 0.82), GameData.WORDS.begin_touch if phone else GameData.WORDS.begin, 32, GameData.COLOURS.light)
		if not phone:
			write.call(Vector2(view.x * 0.5, view.y * 0.93), GameData.WORDS.keys, 20, paper)
		write.call(Vector2(view.x * 0.25, view.y * 0.09), "%sEASY %s" % ["" if phone else "DOWN: ", "ON" if GameComfort.easy else "OFF"], 26, paper)
		write.call(Vector2(view.x * 0.75, view.y * 0.09), "%sCOLOURS %s" % ["" if phone else "UP: ", GameComfort.COLOURS[_colours]], 26, paper)
		return
	var row := 0
	for f in land.folk:                                          # the letters: whose, and the roof
		if f.home.is_empty():
			continue
		var at := Vector2(20, 22 + row * 42) * k
		row += 1
		var gone := not f in left
		hud.draw_rect(Rect2(at - Vector2(3, 3) * k, Vector2(174, 38) * k), Color(ink, 0.35 if gone else 0.85))
		hud.draw_rect(Rect2(at, Vector2(168, 32) * k), Color(GameData.COLOURS.letter, 0.25 if gone else 1.0))
		var roof: Color = GameData.ROOFS[f.home.roof]
		if not gone:
			hud.draw_colored_polygon(PackedVector2Array([at + Vector2(8, 17) * k, at + Vector2(22, 5) * k, at + Vector2(36, 17) * k]), roof)
			hud.draw_rect(Rect2(at + Vector2(12, 17) * k, Vector2(20, 10) * k), roof.lerp(Color.WHITE, 0.55))
		hud.draw_string(font, at + Vector2(46, 24) * k, f.home.who, HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * k), Color(ink, 0.5 if gone else 1.0))
		if gone:
			hud.draw_polyline(PackedVector2Array([at + Vector2(12, 16) * k, at + Vector2(20, 25) * k, at + Vector2(34, 7) * k]), GameData.COLOURS.light, 5 * k)
	if not GameComfort.easy:                                     # the day: a sun that goes down
		var c := Vector2(view.x - 82 * k, 74 * k)
		var gone := clampf(clock / day, 0.0, 1.0)
		hud.draw_arc(c, 46 * k, PI, TAU, 24, ink, 12 * k)
		hud.draw_arc(c, 46 * k, PI, TAU, 24, Color(paper, 0.55), 6 * k)
		hud.draw_arc(c, 46 * k, PI, PI + PI * gone, 24, GameData.COLOURS.hurt if gone > 0.75 else GameData.COLOURS.coin, 6 * k)
		var sun := c + Vector2.from_angle(PI + PI * gone) * 46 * k
		hud.draw_circle(sun, 14 * k, ink)
		hud.draw_circle(sun, 11 * k, GameData.COLOURS.coin.lerp(Color("#dfe6ff"), smoothstep(0.7, 0.95, gone)))
	hud.draw_circle(Vector2(view.x - 110 * k, 108 * k), 14 * k, ink)
	hud.draw_circle(Vector2(view.x - 110 * k, 108 * k), 11 * k, GameData.COLOURS.coin)
	write.call(Vector2(view.x - 88 * k, 118 * k), str(hero.coins), 28, paper, false)
	if _said > 0.0:
		var big := int(26 * k)
		var wide := minf(font.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x, view.x * 0.86)
		var tall := font.get_multiline_string_size(said, HORIZONTAL_ALIGNMENT_CENTER, wide + 4, big).y
		var at := Vector2((view.x - wide) * 0.5, view.y * (0.60 if phone else 0.80))
		hud.draw_rect(Rect2(at - Vector2(21, 15) * k, Vector2(wide + 42 * k, tall + 26 * k)), ink)
		hud.draw_rect(Rect2(at - Vector2(18, 12) * k, Vector2(wide + 36 * k, tall + 20 * k)), paper)
		hud.draw_multiline_string(font, at + Vector2(0, font.get_ascent(big)), said, HORIZONTAL_ALIGNMENT_CENTER, wide + 4, big, -1, ink)
	var to := hero.near()
	if mode == "play" and to != null and not (to in land.folk and to.got):      # a small sign over whom he can talk to
		var at := get_viewport().get_camera_3d().unproject_position(to.global_position + Vector3(0, 2.75, 0))
		var word: String = GameData.WORDS.talk_touch if phone else GameData.WORDS.talk
		var wide := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * k)).x + 18 * k
		hud.draw_rect(Rect2(at - Vector2(wide * 0.5 + 3 * k, 19 * k), Vector2(wide + 6 * k, 38 * k)), ink)
		hud.draw_rect(Rect2(at - Vector2(wide * 0.5, 16 * k), Vector2(wide, 32 * k)), GameData.COLOURS.light)
		hud.draw_string(font, at + Vector2(-wide * 0.5 + 9 * k, 8 * k), word, HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * k), ink)
	if mode == "play" and left.is_empty():
		write.call(Vector2(view.x * 0.5, view.y * 0.16), GameData.WORDS.back, 34, GameData.COLOURS.light)
	if mode in ["won", "lost"]:
		write.call(Vector2(view.x * 0.5, view.y * 0.32), GameData.WORDS[mode], 64, GameData.COLOURS.light if mode == "won" else paper)
		if mode == "won":
			for i in 3:
				_star(Vector2(view.x * 0.5 + (i - 1) * 78 * k, view.y * 0.43), 30 * k, GameData.COLOURS.coin if i < stars() else Color(ink, 0.5))
		if _t > 0.8:
			write.call(Vector2(view.x * 0.5, view.y * 0.82), GameData.WORDS.again_touch if phone else GameData.WORDS.again, 30, paper)


func _star(at: Vector2, r: float, colour: Color) -> void:
	for big: Array in [[r + 5.0, GameData.COLOURS.ink], [r, colour]]:
		var points := PackedVector2Array()
		for i in 10:
			points.append(at + Vector2.from_angle(-PI * 0.5 + i * PI / 5) * big[0] * (1.0 if i % 2 == 0 else 0.46))
		hud.draw_colored_polygon(points, big[1])
