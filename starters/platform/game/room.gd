class_name GameRoom
extends Node2D
## One room of GameData.ROOMS with the hero in it. It knows when he falls, pulls, gathers and leaves; main.gd decides what comes then.
##   var room := GameRoom.new(GameData.ROOMS[0]); add_child(room)          room.hero.control = func() -> int: return ActInput.RIGHT      (a bot)

signal left                                # he went out
signal fell

const PICTURES: String = "art/hero.tres"       # as soon as it is there he wears it: tools/pictures/sprites.mjs makes it (AGENTS.md)

var hero := ActHero.new()
var skin: AnimatedSprite2D = null
var map: ActMap
var door: Array[ActSolid] = []
var lights: Array[Vector2] = []
var gathered: int = 0
var pulled: bool = false
var falls: int = 0
var _back: int = 0                         # steps until he stands at the start again
var _done: bool = false
var _time: float = 0.0


func _init(lines: Array) -> void:
	map = ActMap.make(lines, GameData.TILE)
	map.painter = _tile
	add_child(map)
	for at: Vector2 in map.spawns.get("D", []):
		var plank := ActSolid.make(Rect2i(int(at.x) - 6, int(at.y) - GameData.TILE, 12, GameData.TILE))
		plank.colour = GameData.DOOR
		door.append(plank)
		add_child(plank)
	lights.assign(map.spawns.get("o", []))
	var feel := ActFeel.preset("pixel480")
	for key: String in GameData.HERO:
		feel.set(key, GameData.HERO[key])
	hero.set_feel(feel)
	if ResourceLoader.exists("res://".path_join(PICTURES)):
		skin = AnimatedSprite2D.new()
		skin.sprite_frames = load("res://".path_join(PICTURES))
		skin.offset.y = skin.sprite_frames.get_meta("feet", 0.0)
		if skin.sprite_frames.get_meta("painted", false):
			skin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hero.set_skin(skin)                    # not add_child: only so the kit leaves out its own stand-in
	else:
		hero.painter = _hero
	add_child(hero)


func _ready() -> void:
	ActStep.reset()
	hero.place(map.spawn("P"))
	hero.died.connect(_fall)
	hero.was_hurt.connect(func(_damage: int) -> void: _fall())
	hero.moved.connect(func(what: String, _how: Dictionary) -> void:
		if what == "jump":
			SndBox.play("jump"))


func _fall() -> void:
	if _back == 0 and not _done:
		falls += 1
		_back = GameData.BACK_STEPS
		SndBox.play("hurt")
		fell.emit()


func _near(at: Vector2) -> bool:
	return absf(hero.position.x - at.x) < GameData.TILE * 0.7 and absf(hero.position.y - at.y) < GameData.TILE * 1.3


## idle, run and jump are what most 3D files bring; walk and fall are taken where they are there.
func _show() -> void:
	var wanted: Array = ["idle"]
	if not hero.on_floor:
		wanted = ["fall", "jump"] if hero.vel.y > 0.0 else ["jump"]
	elif absf(hero.vel.x) > 0.2:
		wanted = ["run", "walk"]
	for clip: String in wanted + ["idle"]:
		if skin.sprite_frames.has_animation(clip):
			if skin.animation != clip:
				skin.play(clip)
			break
	skin.flip_h = hero.facing < 0


func _physics_process(delta: float) -> void:
	_time += delta
	if skin != null:
		_show()
	queue_redraw()
	if _back > 0:
		_back -= 1
		hero.visible = _back % 6 < 3
		if _back == 0:
			hero.visible = true
			hero.revive(map.spawn("P"))
		return
	if _done:
		return
	for at in lights.duplicate():
		if _near(at):
			lights.erase(at)
			gathered += 1
			SndBox.play("coin")
	if not pulled and map.spawns.has("L") and _near(map.spawn("L")):
		pulled = true
		SndBox.play("door")
		for plank in door:
			plank.on = false
	if hero.on_floor and _near(map.spawn("G")):
		_done = true
		SndBox.play("select")
		left.emit()


func _draw() -> void:
	var wide := float(map.cols * GameData.TILE)
	var high := float(map.rows * GameData.TILE)
	draw_rect(Rect2(-400, -1200, wide + 800, 1001), GameData.SKY)              # an upright phone sees far above and below the room
	draw_rect(Rect2(-400, high + 199, wide + 800, 1001), GameData.SKY_LOW)
	draw_polygon([Vector2(-400, -200), Vector2(wide + 400, -200), Vector2(wide + 400, high + 200), Vector2(-400, high + 200)], [GameData.SKY, GameData.SKY, GameData.SKY_LOW, GameData.SKY_LOW])
	for hill: Array in [[90, 250, 120], [280, 265, 150], [430, 255, 110]]:
		draw_circle(Vector2(hill[0], hill[1]), hill[2], GameData.HILL)
	for at in lights:
		var lamp := at + Vector2(0, -12 + sin(_time * 3.0 + at.x) * 2.0)
		draw_circle(lamp, 9.0, Color(GameData.LIGHT, 0.2))
		draw_circle(lamp, 4.0, GameData.LIGHT)
	if map.spawns.has("L"):
		var foot := map.spawn("L")
		draw_line(foot, foot + Vector2(8 if pulled else -8, -16), GameData.TEXT, 3.0)
		draw_circle(foot + Vector2(8 if pulled else -8, -16), 3.5, GameData.LIGHT if pulled else GameData.HERO_COAT)
		draw_rect(Rect2(foot + Vector2(-7, -4), Vector2(14, 4)), GameData.DOOR)
	var out := map.spawn("G")
	draw_circle(out + Vector2(0, -24), 13.0, GameData.LIGHT)
	draw_rect(Rect2(out + Vector2(-13, -24), Vector2(26, 24)), GameData.LIGHT)
	draw_circle(out + Vector2(0, -24), 26.0, Color(GameData.LIGHT, 0.12))


func _tile(canvas: Node2D, of: ActMap, cell: Vector2i, kind: int, at: Vector2) -> bool:
	var t := float(GameData.TILE)
	match kind:
		ActMap.SOLID:
			canvas.draw_rect(Rect2(at, Vector2(t, t)), GameData.WALL)
			if cell.y > 0 and of.kind(cell.x, cell.y - 1) != ActMap.SOLID:
				canvas.draw_rect(Rect2(at, Vector2(t, 5)), GameData.TOP)
		ActMap.ONE_WAY:
			canvas.draw_rect(Rect2(at, Vector2(t, 6)), GameData.DOOR)
		ActMap.SPIKES:
			for i in 3:
				canvas.draw_colored_polygon([at + Vector2(i * t / 3.0, t), at + Vector2((i + 0.5) * t / 3.0, t * 0.45), at + Vector2((i + 1) * t / 3.0, t)], GameData.SPIKE)
		_:
			return false
	return true


## A small one in a red coat, until he has pictures of his own. Drawn from the feet, looking to hero.facing.
func _hero(on: Node2D, _state: Dictionary) -> void:
	var way := float(hero.facing)
	var goes := hero.on_floor and absf(hero.vel.x) > 0.2
	var swing := sin(_time * 18.0) * 5.0 if goes else 0.0
	var up := absf(swing) * 0.3
	for side: float in [-1.0, 1.0]:
		on.draw_circle(Vector2(side * 4.0 + swing * side, -3.0), 3.5, GameData.HERO_SKIN.darkened(0.35))
	on.draw_circle(Vector2(0, -11 - up), 8.0, GameData.HERO_COAT)
	on.draw_circle(Vector2(way * 1.0, -23 - up), 8.5, GameData.HERO_SKIN)
	for side: float in [-1.0, 1.0]:
		on.draw_circle(Vector2(way * 3.0 + side * 4.0, -30 - up), 3.8, GameData.HERO_SKIN)
		on.draw_circle(Vector2(way * 4.2 + side * 4.0, -30 - up), 1.8, GameData.SKY)
