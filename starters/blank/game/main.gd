class_name GameMain
extends Node2D
## Shows GameRules and passes the hands on to it. It decides nothing itself: every rule lives in rules.gd.

const KEYS: Dictionary = {                 # action -> keys, buttons of a controller
	"left": [[KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT]],
	"right": [[KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT]],
	"up": [[KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP]],
	"down": [[KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN]],
	"act": [[KEY_ENTER, KEY_SPACE], [JOY_BUTTON_A, JOY_BUTTON_START]],
}
const PICTURES: String = "art/hero.tres"       # as soon as it is there he wears it: tools/pictures/sprites.mjs makes it (AGENTS.md)
const WAYS: Dictionary = {"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN}

var game: GameRules
var playing: bool = false
var number: int = 1                        # of the board; the next game has the next one
var _shown: Vector2                        # where the hero is drawn, in cells: it glides after the rules
var _wait: float = 0.0
var hero: AnimatedSprite2D = null
var _down: Array = []                     # the ways that are held
var _last: String = ""
var _walk: Array[Vector2i] = []            # cells still to go after a tap


func _ready() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in KEYS[action][0]:
			var pressed := InputEventKey.new()
			pressed.physical_keycode = key
			InputMap.action_add_event(action, pressed)
		for button: JoyButton in KEYS[action][1]:
			var pushed := InputEventJoypadButton.new()
			pushed.button_index = button
			InputMap.action_add_event(action, pushed)
	if ResourceLoader.exists("res://".path_join(PICTURES)):
		hero = AnimatedSprite2D.new()
		hero.sprite_frames = load("res://".path_join(PICTURES))
		hero.offset.y = hero.sprite_frames.get_meta("feet", 0.0)
		hero.z_index = 1
		if hero.sprite_frames.get_meta("painted", false):
			hero.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(hero)
	get_window().size_changed.connect(_turned)
	_turned()
	_new()


## A phone held upright: larger words.
func _turned() -> void:
	var window := get_window()
	var wants := Vector2i(540, 960) if window.size.y > window.size.x else Vector2i(960, 540)
	if window.content_scale_size != wants:
		window.content_scale_size = wants


func _new() -> void:
	game = GameRules.new(number)
	number += 1
	_shown = game.hero
	_walk.clear()


func _begin() -> void:
	if game.over():
		_new()
	playing = true


func _physics_process(delta: float) -> void:
	if not playing:
		if Input.is_action_just_pressed("act"):
			_begin()
		return
	_wait -= delta
	var down := WAYS.keys().filter(func(a: String) -> bool: return Input.is_action_pressed(a))
	var fresh := down.filter(func(a: String) -> bool: return not a in _down)
	_down = down                                           # by ourselves: Godot says "pressed" one step before "just pressed", that made two steps of one
	if not fresh.is_empty() or (not down.is_empty() and _wait <= 0.0):
		_last = fresh[0] if not fresh.is_empty() else (_last if _last in down else down[0])
		_walk.clear()
		_go(WAYS[_last])
	if not _walk.is_empty() and _wait <= 0.0:
		_go(_walk.pop_front() - game.hero)


func _go(way: Vector2i) -> void:
	_wait = GameData.REPEAT_S
	if WAYS.find_key(way) != null:
		_last = WAYS.find_key(way)
	if not game.step(way):
		_walk.clear()
	if game.over():
		playing = false


## The back button of a phone: out of a game to the title, from the title out.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if playing:
			playing = false
		else:
			get_tree().quit()


func _process(delta: float) -> void:
	_shown = _shown.lerp(Vector2(game.hero), 1.0 - exp(-GameData.GLIDE * delta))
	if hero != null:
		_wear()
	queue_redraw()


## Walking or standing, to the side he goes; left is right in the mirror.
func _wear() -> void:
	var side: String = {"up": "up", "left": "right", "right": "right"}.get(_last, "down")
	var goes := _shown.distance_to(Vector2(game.hero)) > 0.05
	for move: String in (["walk", "run"] if goes else ["idle", "stand"]) + ["idle", "walk", "still"]:
		if hero.sprite_frames.has_animation(move + "_" + side):
			if hero.animation != move + "_" + side:
				hero.play(move + "_" + side)
			break
	hero.flip_h = _last == "left"
	hero.visible = playing
	hero.position = corner() + (_shown + Vector2(0.5, 0.82)) * cell_px()


func _unhandled_input(event: InputEvent) -> void:          # a finger counts as the mouse, too
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not playing:
			_begin()
		else:
			_walk = game.way_to(cell_at(event.position))


## px of a cell: the board fits every window, with room for a line of text above.
func cell_px() -> float:
	var room := get_viewport_rect().size - Vector2(60, 110)
	return floorf(minf(room.x / GameData.SIZE.x, room.y / GameData.SIZE.y))


func corner() -> Vector2:
	var view := get_viewport_rect().size
	return Vector2((view.x - GameData.SIZE.x * cell_px()) / 2.0, (view.y - GameData.SIZE.y * cell_px()) / 2.0 + 20.0).floor()


func cell_at(at: Vector2) -> Vector2i:
	return Vector2i(((at - corner()) / cell_px()).floor())


func _draw() -> void:
	var view := get_viewport_rect().size
	var px := cell_px()
	var from := corner()
	var dusk := 1.0 - float(game.steps_left) / GameData.STEPS
	draw_rect(Rect2(Vector2.ZERO, view), GameData.NIGHT)
	for y in GameData.SIZE.y:
		for x in GameData.SIZE.x:
			draw_rect(Rect2(from + Vector2(x, y) * px, Vector2(px, px)), (GameData.GROUND if (x + y) % 2 == 0 else GameData.GROUND_2).lerp(GameData.NIGHT, dusk * 0.6))
	for cell in game.stones:
		var at := from + (Vector2(cell) + Vector2(0.5, 0.56)) * px
		draw_circle(at + Vector2(0, px * 0.06), px * 0.36, GameData.NIGHT.lerp(GameData.STONE, 0.3))
		draw_circle(at, px * 0.33, GameData.STONE.lerp(GameData.NIGHT, dusk * 0.5))
	for cell in game.lights:
		var at := from + (Vector2(cell) + Vector2(0.5, 0.5)) * px
		draw_circle(at, px * 0.42, Color(GameData.LIGHT, 0.18))
		draw_circle(at, px * 0.17, GameData.LIGHT)
	var feet := from + (_shown + Vector2(0.5, 0.82)) * px
	draw_circle(feet, px * 0.2, Color(0, 0, 0, 0.3))
	if hero == null:
		draw_circle(feet - Vector2(0, px * 0.22), px * 0.24, GameData.HERO)
		draw_circle(feet - Vector2(0, px * 0.52), px * 0.19, GameData.HERO)
	_line("%d lights to find      %d steps until dusk" % [game.lights.size(), game.steps_left], from.y - 18.0, 22)
	if not playing:
		draw_rect(Rect2(0, view.y * 0.32, view.x, view.y * 0.36), Color(GameData.NIGHT, 0.88))
		_line(GameData.NAME if not game.over() else (GameData.WON if game.won() else GameData.LOST), view.y * 0.46, 46)
		_line(GameData.HINT, view.y * 0.54, 22)
		_line(GameData.START, view.y * 0.63, 20)


func _line(text: String, y: float, size: int) -> void:
	while size > 10 and ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > get_viewport_rect().size.x - 40.0:
		size -= 2                          # a long name gets smaller letters
	draw_string(ThemeDB.fallback_font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, get_viewport_rect().size.x, size, GameData.TEXT)
