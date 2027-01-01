extends SceneTree
## The picture of the add-ons, demo/addons.png: each start file at work, as a game of the studio shows it. It runs inside a game that has all five, and `knight` and `dungeon`:
##   godot --headless -s tools/studio.gd -- new side-action ../photo "Photo"      then `add` those seven to ../photo
##   xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --resolution 480x270 --fixed-fps 60 --path ../photo -s <studio>/shelf/tools/addon_photo.gd -- <out.png>

const PANEL: Vector2i = Vector2i(480, 270)
const PANELS: Array[Array] = [["tilemap_dual", "a cave that is dug while the game runs"], ["metroidvania_system", "rooms, and the map of what was seen"], ["dialogue_manager", "a talk with answers, from a plain text"],
	["state_charts", "what the game does now, drawn from the chart"], ["phantom_camera", "behind and above the hero"], ["phantom_camera", "turn(): on an arm that walls make shorter"]]
const INK: Color = Color("1b1d2c")
const LIT: Color = Color("ffd24a")

var world: Node


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(INK)
	var all := Image.create_empty(PANEL.x * 2, PANEL.y * 3, false, Image.FORMAT_RGB8)
	for i in PANELS.size():
		world = Node.new()
		root.add_child(world)
		RenderingServer.set_default_clear_color(Color("7f8ab8") if i == 1 else INK)
		match i:
			0: await _cave()
			1: await _house()
			2: await _talk()
			3: await _chart()
			_: await _behind(i == 5)
		_name(PANELS[i][0], PANELS[i][1])
		for k in 3:
			await RenderingServer.frame_post_draw
		var picture := root.get_texture().get_image()
		picture.convert(Image.FORMAT_RGB8)
		all.blit_rect(picture, Rect2i(Vector2i.ZERO, PANEL), Vector2i(i % 2, i / 2) * PANEL)
		world.free()
		await process_frame
	all.save_png(OS.get_cmdline_user_args()[0])
	print("wrote " + OS.get_cmdline_user_args()[0])
	quit()


func _steps(n: int) -> void:
	for i in n:
		await physics_frame


func _name(item: String, says: String) -> void:
	var over := CanvasLayer.new()
	over.layer = 50
	world.add_child(over)
	var bar := ColorRect.new()
	bar.color = Color(0, 0, 0, 0.6)
	bar.size = Vector2(PANEL.x, 24)
	bar.position.y = PANEL.y - 24
	over.add_child(bar)
	_word(over, "%s: %s" % [item, says], Vector2(8, PANEL.y - 23), 14, Color.WHITE)
	var edge := ReferenceRect.new()
	edge.size = PANEL
	edge.border_color = Color.BLACK
	edge.border_width = 2.0
	edge.editor_only = false
	over.add_child(edge)


func _word(on: Node, text: String, at: Vector2, size: int, color: Color) -> Label:
	var word := Label.new()
	word.text = text
	word.position = at
	word.add_theme_font_size_override("font_size", size)
	word.add_theme_color_override("font_color", color)
	on.add_child(word)
	return word


func _cave() -> void:
	var rock: GDScript = load("res://game/tilemap_dual/rock.gd")
	var ground: TileMapLayer = load("res://addons/TileMapDual/tile_map_dual.gd").new()
	ground.tile_set = rock.tile_set()
	ground.scale = Vector2.ONE * 2.0
	ground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(ground)
	for y in range(-1, 11):
		for x in range(-1, 17):
			ground.set_cell(Vector2i(x, y), 0, rock.FULL)
	for hole: Array in [[Vector2(4, 3), 2.7], [Vector2(8, 4), 2.3], [Vector2(12, 3.4), 2.6], [Vector2(6, 5.2), 1.2], [Vector2(13, 6), 1.0]]:
		for y in 10:
			for x in 16:
				if Vector2(x, y).distance_to(hole[0]) < hole[1]:
					ground.erase_cell(Vector2i(x, y))
	ground.set_cell(Vector2i(8, 4), 0, rock.FULL)
	ground.set_cell(Vector2i(9, 4), 0, rock.FULL)
	await _steps(5)


func _figure(on: Node, at: Vector2, color: Color) -> Node2D:
	var who := CharacterBody2D.new()
	who.position = at
	var shape := CollisionShape2D.new()
	shape.shape = CapsuleShape2D.new()
	(shape.shape as CapsuleShape2D).radius = 6.0
	(shape.shape as CapsuleShape2D).height = 20.0
	who.add_child(shape)
	who.draw.connect(func() -> void:
		who.draw_circle(Vector2(0, -7), 5.0, color.lightened(0.3))
		who.draw_rect(Rect2(-5, -3, 10, 13), color))
	on.add_child(who)
	return who


func _house() -> void:
	var house: Node = load("res://game/metroidvania_system/house.gd").new()
	world.add_child(house)
	var hero := _figure(house, Vector2.ZERO, Color("5fc8d8"))
	await house.begin(hero, "first/hall", Vector2(40, 140))
	for x in range(150, 330, 6):                             # takes what lies in the hall and goes out by its door
		hero.position = Vector2(x, 140)
		await _steps(1)
	await _steps(8)
	hero.position = Vector2(60, 140)
	await _steps(5)
	for thing: Node2D in [house.get("map"), hero]:
		thing.scale = Vector2.ONE * 1.36
	hero.position *= 1.36
	var hud := CanvasLayer.new()
	world.add_child(hud)
	var map: Control = load("res://addons/MetroidvaniaSystem/Template/Nodes/Minimap.tscn").instantiate()
	map.area = Vector2i(5, 3)
	map.display_player_location = true
	hud.add_child(map)
	map.position = Vector2(PANEL.x - map.size.x - 22, 22)
	await _steps(5)


func _talk() -> void:
	var stage := Node2D.new()
	stage.scale = Vector2.ONE * 3.0
	world.add_child(stage)
	_figure(stage, Vector2(45, 32), Color("5fc8d8"))
	_figure(stage, Vector2(112, 32), Color("d88a5f"))
	var hud := CanvasLayer.new()
	world.add_child(hud)
	var back := ColorRect.new()
	back.color = Color("2c3048")
	back.position = Vector2(20, 128)
	back.size = Vector2(440, 104)
	hud.add_child(back)
	var box: RichTextLabel = load("res://game/dialogue_manager/box.gd").new()
	box.position = Vector2(34, 138)
	box.size = Vector2(410, 90)
	box.add_theme_font_size_override("normal_font_size", 20)
	hud.add_child(box)
	var purse := GDScript.new()
	purse.source_code = "extends Node\nvar coins := 4\n"
	purse.reload()
	var state: Node = purse.new()
	world.add_child(state)
	box.open("res://game/dialogue_manager/first.dialogue", "start", state)
	await _steps(10)


func _chart() -> void:
	var made: GDScript = load("res://game/state_charts/chart.gd")
	var chart: Node = made.make(made.one("Game", [made.leaf("Title", [made.way("Play", "start")]),
		made.one("Play", [made.leaf("Walk", [made.way("Fight", "meet")]), made.leaf("Fight"), made.last("Last", "Walk"), made.way("Pause", "pause")]),
		made.leaf("Pause", [made.way("Play/Last", "pause")])]))
	world.add_child(chart)
	await _steps(3)
	chart.send_event("start")
	chart.send_event("meet")
	await _steps(3)
	var page := CanvasLayer.new()
	world.add_child(page)
	_state(page, chart.get_child(0), Rect2(16, 12, 448, 222))


## A state as a box, its parts beside each other in it; what is active is bright. Under the name: the ways out.
func _state(on: Node, state: Node, box: Rect2) -> void:
	var active: bool = state.get("active")
	var pane := Panel.new()
	var look := StyleBoxFlat.new()
	look.bg_color = Color("3a4060") if active else Color("22253a")
	look.border_color = LIT if active else Color("555b7a")
	look.set_border_width_all(2)
	look.set_corner_radius_all(6)
	pane.add_theme_stylebox_override("panel", look)
	pane.position = box.position
	pane.size = box.size
	on.add_child(pane)
	_word(on, state.name, box.position + Vector2(8, 3), 15, LIT if active else Color("9aa0c0"))
	var parts: Array = state.get_children().filter(func(one: Node) -> bool: return one.get("active") != null)
	var ways: Array = state.get_children().filter(func(one: Node) -> bool: return one.get("event") != null)
	for i in ways.size():
		_word(on, "%s\n> %s" % [ways[i].event, str(ways[i].to).trim_prefix("../../")], box.position + Vector2(8, 24 + i * 34), 12, Color.WHITE)
	var top := 28.0 + ways.size() * 38
	var shares := parts.map(func(one: Node) -> float: return 1.0 + 1.9 * int(one.get_children().any(func(inner: Node) -> bool: return inner.get("active") != null)))
	var x := box.position.x + 8
	for i in parts.size():
		var wide: float = (box.size.x - 8 * (parts.size() + 1)) * shares[i] / shares.reduce(func(sum: float, one: float) -> float: return sum + one)
		_state(on, parts[i], Rect2(x, box.position.y + top, wide, box.size.y - top - 8))
		x += wide + 8


func _behind(turned: bool) -> void:
	var place := Node3D.new()
	world.add_child(place)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.shadow_enabled = true
	place.add_child(sun)
	var air := WorldEnvironment.new()
	air.environment = Environment.new()
	air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.environment.ambient_light_color = Color("8a90c8")
	air.environment.background_mode = Environment.BG_COLOR
	air.environment.background_color = INK
	place.add_child(air)
	for x in range(-2, 3):
		for z in range(-3, 2):
			_piece(place, "floor_tile_large", Vector3(x * 4, 0, z * 4))
	for i in 5:
		_piece(place, ["wall", "wall_doorway", "wall_shelves", "wall", "wall_cracked"][i], Vector3(i * 4 - 8, 0, -8))
	_piece(place, "wall", Vector3(-3.0, 0, 1.0), 90.0)
	for one: Array in [["pillar", Vector3(3.2, 0, -5)], ["chest_gold", Vector3(-2.4, 0, -6.6)], ["barrel_large", Vector3(1.4, 0, -6.6)]]:
		_piece(place, one[0], one[1])
	var hero: Node3D = load("res://art/shelf/moves/shf_body.gd").make(load("res://art/shelf/knight/Knight.glb"))
	place.add_child(hero)
	hero.hold(["1H_Sword", "Round_Shield"])
	hero.play("Running_A")
	var eye: Node3D = load("res://game/phantom_camera/follow_3d.gd").new()
	place.add_child(eye)
	eye.start(hero, Vector3(0, 4, 6))
	for i in 90:
		hero.position = Vector3(0, 0, 2.0 - i * 0.05)
		if turned:
			eye.turn(16.0, 38.0)
		await _steps(1)


func _piece(on: Node3D, name: String, at: Vector3, turn: float = 0.0) -> void:
	var piece: Node3D = load("res://art/shelf/dungeon/%s.glb" % name).instantiate()
	piece.position = at
	piece.rotation_degrees.y = turn
	on.add_child(piece)
