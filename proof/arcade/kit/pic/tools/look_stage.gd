extends Node2D
## A hero from pictures in a small painted room with a foe, moved by the rules of the action kit, for the motion viewer:
##   kit/look/film.sh cut_1 stage=kit/pic pack=res://art/hero            more: feel=painted, tall=300, px=res://art/hero_px (a baked pixel hero)
##   kit/look/film.sh moves stage=kit/pic pack=res://art/hero            which moves there are. Without pack: the paper hero of the tests
## Every move is played with the buttons. For one clip alone take tools/see.sh.

const J := ActInput.JUMP
const A := ActInput.ATTACK
const R := ActInput.RIGHT
const WAY: Dictionary = {"up": ActInput.UP | A, "crouch": ActInput.DOWN | A, "air_up": ActInput.UP | A, "air_down": ActInput.DOWN | A}
const ALONE: Array[String] = ["idle", "start", "run", "turn", "skid", "jump", "dash", "deep"]       # moves with the foe out of the way

var hands := Hands.new()
var words: Dictionary = {}
var asked: String = ""
var feel: ActFeel
var pixels: bool = false


class Hands extends LookPlayer:
	var hero: ActHero

	func _physics_process(_delta: float) -> void:
		step += int(playing != "" and ActStep.running())

	func look_busy() -> bool:
		return super() or playing != "" and (hero.st != "stand" or hero.state().clip in ["land", "land_hard", "skid", "turn"])

	func look_phase() -> String:
		return hero.state().phase if hero.st == "attack" else "loop"

	func look_body() -> CanvasItem:
		return hero.look_body()

	func look_smear() -> CanvasItem:
		return hero.look_smear()

	func look_points() -> Dictionary:
		return hero.look_points()


func look_for(move: String) -> void:
	asked = move


func _init() -> void:
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.get_slice("=", 1)
	pixels = words.has("px")
	var tall := 72.0 if pixels else float(words.get("tall", "300"))
	feel = ActFeel.preset("painted") if words.get("feel", "") == "painted" else ActFeel.preset("pixel480").scaled(tall / 72.0)
	var far := feel.rise_steps
	var m := {"idle": [[0, 0, 60]], "start": [[R, 0, 14]], "run": [[R, 0, 44]], "turn": [[R, 0, 24], [ActInput.LEFT, 24, 20]], "skid": [[R, 0, 20], [0, 20, 16]], "jump": [[J, 0, far]], "dash": [[ActInput.DASH | R, 0, 3]], "combo": []}
	for i in feel.chain.size():
		m[feel.chain[i]] = [[A, 0, 3]]
		m.combo.append([A, 13 * i, 3])
	for i in feel.air_chain.size():
		m[feel.air_chain[i]] = [[J, 0, 12], [A, 12, 3]]
	for way: String in feel.specials:
		if WAY.has(way) and not m.has(feel.specials[way]):
			m[feel.specials[way]] = [[J, 0, far], [WAY[way], far, 3]] if way == "air_down" else [[WAY[way], 0, 3]]
	hands.moves = m


func _ready() -> void:
	var view := ActPixelView.new(Vector2i(480, 270) if pixels else Vector2i(1920, 1080))
	add_child(view)
	add_child(hands)
	var tile := 16 if pixels else 64
	var floor_y := 16 * tile
	var map := ActMap.make(range(16).map(func(_i: int) -> String: return ".".repeat(60)) + ["#".repeat(60)], tile)
	var hero := ActHero.new()
	hands.hero = hero
	hero.set_feel(feel)
	hero.control = hands.bits
	var camera := ActCamera.new()
	view.world.add_child(_room(floor_y))
	for n: Node in [map, hero, ActJuice.new(), camera]:
		view.world.add_child(n)
	map.modulate.a = 0.0
	hero.place(Vector2(20 * tile, floor_y))
	if pixels:
		SprSkin.wear(hero, SprSheet.open(words.px))
	else:
		var skin := PicSkin.wear(hero, words.get("pack", "") if words.has("pack") else PicPaper.make("user://paper/sorrel"), 0.0)
		skin.light(Color("#fff0de"), Color("#8fd8ff"), Vector2(0.85, -0.5), 2.5, Color(0.10, 0.12, 0.26, 0.5))
	var foe := ActFoe.make("walker", {"hp": 9999, "speed": 0.0, "touch": false, "rest": 99999, "sight": 0, "bounce": 0.5}).scaled(feel.grown)
	view.world.add_child(foe)
	foe.place(Vector2(hero.position.x + (15.0 if asked in ALONE else 0.95) * feel.size.y, floor_y))
	if ProjectSettings.get_global_class_list().any(func(c: Dictionary) -> bool: return c["class"] == "FxFeel"):
		load("res://kit/feel/fx_feel.gd").wear(hero)
	camera.follow(hero)


## Sky, two rows of far walls and a floor, so that one sees whether he sits in a picture.
func _room(floor_y: int) -> Node2D:
	var room := Node2D.new()
	var wide := 60 * floor_y / 16.0
	room.draw.connect(func() -> void:
		for i in 24:
			room.draw_rect(Rect2(-wide, floor_y * (i / 24.0) - floor_y * 0.2, wide * 3.0, floor_y / 20.0), Color("#1a2440").lerp(Color("#c98a6a"), pow(i / 23.0, 1.8)))
		for row in 2:
			for i in 40:
				var high := floor_y * (0.32 - row * 0.12) * (1.0 + 0.35 * sin(i * 2.3 + row))
				room.draw_rect(Rect2(i * wide / 34.0 + row * 40, floor_y - high, wide / 40.0, high), Color("#5a4a66") if row == 0 else Color("#3a3350"))
		room.draw_rect(Rect2(-wide, floor_y, wide * 3.0, floor_y), Color("#221c2e"))
		room.draw_rect(Rect2(-wide, floor_y, wide * 3.0, floor_y * 0.006), Color("#a88672")))
	return room
