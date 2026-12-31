class_name GameMain
extends Node2D
## Title, room after room, the end. The rooms are in data.gd, what happens in one in room.gd.

var room: GameRoom
var number: int = 0
var playing: bool = false
var over: bool = false
var control: Callable = ActInput.read      # a bot puts its own hands here
var gathered: int = 0
var falls: int = 0
var _now: int = 0                          # the buttons of this step, asked for once
var _old: int = 0


func _ready() -> void:
	ActInput.setup()
	TchPad.begin({"play": {"move": "cross", "buttons": GameData.THUMBS}, "menu": {"move": "", "buttons": [["A", "JUMP"]]}})
	TchPad.use("menu")
	_open(0)


func _exit_tree() -> void:
	TchPad.finish()


func _open(which: int) -> void:
	if room != null:
		room.queue_free()
	number = which
	room = GameRoom.new(GameData.ROOMS[which])
	room.show_behind_parent = true
	room.hero.control = func() -> int: return _now if playing else 0
	room.left.connect(_next)
	room.fell.connect(func() -> void: falls += 1)
	add_child(room)


## A tap on the title starts, too. And while the game is being made the keys 1 to 9 open that room: look '{"do":["tap jump at 5","tap 3 at 15"]}'.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not playing:
		_begin()
	elif event is InputEventKey and event.pressed and not event.echo and playing and OS.is_debug_build():
		var which: int = event.keycode - KEY_1
		if which >= 0 and which < mini(9, GameData.ROOMS.size()):
			_open.call_deferred(which)


## The back button of a phone: out of a game to the title, from the title out.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if playing:
			playing = false
			TchPad.use("menu")
		else:
			get_tree().quit()


func _next() -> void:
	gathered += room.gathered
	if number + 1 < GameData.ROOMS.size():
		_open.call_deferred(number + 1)
		return
	playing = false
	over = true
	TchPad.use("menu")


func _begin() -> void:
	if over:
		over = false
		gathered = 0
		falls = 0
		_open(0)
	playing = true
	TchPad.use("play")
	SndBox.play("menu")


func _physics_process(_delta: float) -> void:
	_old = _now
	_now = control.call()
	if not playing and _now & ~_old & ActInput.JUMP:
		_begin()
	var view := get_viewport_rect().size
	position = ((view - Vector2(room.map.cols, room.map.rows) * GameData.TILE) / 2.0).floor()
	queue_redraw()


func _draw() -> void:
	var wide := room.map.cols * GameData.TILE
	if playing:
		_line("Room %d of %d" % [number + 1, GameData.ROOMS.size()], 16.0, 11, wide)
		return
	draw_rect(Rect2(-position.x, 84, get_viewport_rect().size.x, 96), Color(GameData.SKY, 0.9))
	_line(GameData.WON if over else GameData.NAME, 120.0, 28, wide)
	_line("%d lights, %d falls" % [gathered, falls] if over else GameData.HINT, 144.0, 13, wide)
	_line(GameData.START, 166.0, 12, wide)


func _line(text: String, y: float, size: int, wide: float) -> void:
	while size > 8 and ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > wide - 16.0:
		size -= 1                              # a long name gets smaller letters
	draw_string(ThemeDB.fallback_font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, wide, size, GameData.TEXT)
