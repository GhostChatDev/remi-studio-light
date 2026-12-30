extends Node2D
## The moves of a combo list on the stage of the motion viewer, played with the buttons:
##   kit/look/film.sh row rise_row spin stage=kit/combo            row, rise_row, spin, crowd, and every move of the list by its name
##   kit/look/film.sh row stage=kit/combo list=res://game/hero.json          paper=1: the hero as a painted figure of 240 px (needs kit pic)
##   kit/look/film.sh crowd stage=kit/combo most=400 movie=1 bot=mixed       a whole fight by a bot

const A := ActInput.ATTACK
const J := ActInput.JUMP
const X := 1200.0

var hands := Hands.new()
var words: Dictionary = {}
var asked: String = ""


class Hands extends Node2D:
	var s: CmbScene
	var todo: Dictionary = {}              # move -> [[buttons, steps] ...]; steps -1: until the blow lets the next one in
	var playing: String = ""
	var most: int = 90
	var _list: Array = []
	var _t: int = 0

	func _init() -> void:
		add_to_group("look")
		process_physics_priority = -100

	func _physics_process(_delta: float) -> void:
		if playing != "" and ActStep.running():
			_t += 1

	func bits() -> int:
		if playing == "crowd":
			return s.bot.bits() if _t < most else 0
		while not _list.is_empty():
			var now: Array = _list[0]
			var h := s.hero
			if now[1] == -1 and (h.st in ["attack"] and h.attack.allows("next", h.t + 1, h.connected) or h.st in ["stand", "air"] and _t > 3) or now[1] >= 0 and _t >= now[1]:
				_list.pop_front()
				_t = 0
				continue
			return now[0]
		return 0

	func look_moves() -> Array[String]:
		return Array(todo.keys(), TYPE_STRING, "", null)

	func look_play(move: String) -> void:
		playing = move
		_list = (todo[move] as Array).duplicate()
		_t = 0

	func look_busy() -> bool:
		return playing != "" and (not _list.is_empty() or s.hero.st != "stand" or playing == "crowd" and _t < most or CmbFoe.all.any(func(f: CmbFoe) -> bool: return f.st == "fly"))

	func look_body() -> CanvasItem:
		return s.hero.look_body()

	func look_smear() -> CanvasItem:
		return s.hero.look_smear()

	func look_phase() -> String:
		return s.hero.state().phase if s.hero.st in ["attack", "spin"] else "loop"

	func look_points() -> Dictionary:
		return s.hero.look_points()


func look_for(move: String) -> void:
	asked = move


func _init() -> void:
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.substr(word.find("=") + 1)


func _ready() -> void:
	var view := ActPixelView.new(Vector2i(1920, 1080))
	add_child(view)
	add_child(hands)
	var list := CmbList.open(words.get("list", CmbList.DEFAULT))
	var map := CmbScene.yard(60, 15, 64, 6)
	view.world.add_child(_paper(map))
	var s := CmbScene.make(view.world, map, {"list": list})
	hands.s = s
	hands.most = int(words.get("most", "400")) - 20
	s.play(words.get("bot", "mixed"))
	s.hero.control = hands.bits
	s.crowd.stop = asked != "crowd"
	_moves(list)
	if words.has("paper"):
		var skin: Node = load("res://kit/pic/pic_skin.gd").call("wear", s.hero, load("res://kit/pic/tests/pic_paper.gd").call("make", "user://paper/sorrel"))
		skin.call("light", Color("#fff0de"), Color("#ffd9a0"), Vector2(0.85, -0.5))
	var x := s.hero.position.x
	var y := s.hero.position.y
	match asked:
		"spin":
			for i in 5:
				var f := s.foe("dummy", Vector2(x + [-2.1, -1.4, 1.2, 1.9, 2.3][i] * 240, y), {"patience": 999, "health": 90})
				for k in i % 3 + 2:
					f.mark("ember", 9999, 5)
		"crowd":
			s.crowd.call_wave(["grunt", "grunt", "plated", "grunt", "grunt", "slinger"], view.world, 240.0, [Vector2(x - 700, y), Vector2(x + 700, y)])
		_:
			if not asked in ["idle", "run"]:
				var air: bool = list.data.air.values().has(asked)
				var foe := s.foe("dummy", Vector2(x + 0.8 * 240, y), {"patience": 999})
				if air and asked != "stone":
					foe.data.flies = true
					foe.place(Vector2(x + 0.75 * 240, y - 1.3 * 240))
	if asked != "crowd" and asked != "spin":
		s.camera.lock = Rect2i(int(x) - 860, int(y) - 820, 1920, 1080)


func _moves(list: CmbList) -> void:
	var m := {"idle": [[0, 60]], "run": [[ActInput.RIGHT, 50]], "roll": [[ActInput.DASH | ActInput.RIGHT, 3], [0, 24]],
		"row": [[A, 2], [0, -1], [A, 2], [0, -1], [A, 2], [0, -1], [A, 2], [0, 30]],
		"rise_row": [[ActInput.UP | A, 2], [0, 6], [J, 15], [A, 2], [0, -1], [A, 2], [0, -1], [A, 2], [0, -1], [A, 2], [0, -1], [A, 2], [0, 40]],
		"spin": [[ActInput.SPECIAL, 100], [0, 40]], "crowd": [[0, 1]]}
	for r in list.rows():
		if m.has(r.move):
			continue
		var go: Array = [[J, 16]] if r.book == "air" else []
		for word: String in r.path.split(", "):
			if go.size() > 1:
				go.append([0, -1])
			if word.begins_with("wait"):
				go.append([0, int(list.time("pause")) + 3])
			go.append([A | (ActInput.UP if "up" in word else ActInput.DOWN if "down" in word else ActInput.RIGHT if "forward" in word else 0), 2])
		m[r.move] = go + [[0, 20]]
	hands.todo = m


## Evening paper behind the gray people, with a line for every body height.
func _paper(map: ActMap) -> Node2D:
	var back := Node2D.new()
	var floor_y := map.spawn("P").y
	map.colours = {"wall": Color("#4a4238"), "edge": Color("#c9a56a"), "deep": Color("#2e2a28"), "wood": Color("#b27a45"), "spike": Color("#d5dbe8"), "weak": Color("#6b5a6e")}
	back.draw.connect(func() -> void:
		for i in 20:
			back.draw_rect(Rect2(0, floor_y - 1080 + i * 54, 3840, 55), Color("#2c3a40").lerp(Color("#7d6a55"), pow(i / 19.0, 1.6)))
		for i in 5:
			back.draw_rect(Rect2(0, floor_y - i * 240, 3840, 1), Color(1, 1, 1, 0.07)))
	return back
