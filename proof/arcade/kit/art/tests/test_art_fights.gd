extends TestKit
## The hard moments of the arts, with a screen: six foes at night, against a low sun and in the rain, a foe who burns away, the bare margin of the page, the line that is drawn anew.
##   xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 60 -s kit/art/tests/test_art_fights.gd -- [tower,meadow,dusk,late,village,ash,page,beat] [arts=ink,paper]        without words: all of it, which takes many minutes

const Stage: Script = preload("../tools/art_stage.gd")
const HARD: Dictionary = {
	"tower": {"place": "tower", "at": 2300.0, "hour": 23.0, "weather": "clear", "nth": 3},
	"meadow": {"place": "meadow", "at": 1900.0, "hour": 18.5, "weather": "clear", "nth": 4},
	"dusk": {"place": "village", "at": 1100.0, "hour": 19.6, "weather": "clear", "nth": 3},                 # between day and night everything is of middle brightness: here people are lost first
	"late": {"place": "village", "at": 1100.0, "hour": 20.0, "weather": "clear", "nth": 3},
	"village": {"place": "village", "at": 3900.0, "hour": 21.0, "weather": "rain", "nth": 3},
}
const SIX: Array[String] = ["nibbler", "lancer", "hulk", "nibbler", "lancer", "flitter"]
const NOISE: float = 0.01                 # two pictures of the same moment differ by so much
const JUMPS: float = 25.0 / 255.0          # a pixel that changes by more is seen to jump
const MOST_JUMP: float = 0.025              # part of the picture that may do so when a line is drawn anew

var stage: RefCounted
var arts: Array = ArtLook.names()


func run() -> void:
	if DisplayServer.get_name() == "headless":
		print("NOT CHECKED: pictures need a screen: xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 60 -s kit/art/tests/test_art_fights.gd")
		check(ResourceLoader.exists("res://kit/art/tools/art_stage.gd"), "the stage of these tests is there")
		return
	var words := Array(OS.get_cmdline_user_args())
	for w: String in words.filter(func(one: String) -> bool: return one.begins_with("arts=")):
		words.erase(w)
		arts = Array(w.substr(5).split(","))
	if words.is_empty():
		words = HARD.keys() + ["ash", "page", "beat"]
	for w: String in words:
		if HARD.has(w):
			await _fight(w)
	if words.has("ash") or words.has("page") or words.has("beat"):
		await _open({"place": "meadow", "at": 1000.0, "hour": 12.0})
		stage.foe("nibbler", 1330.0)
		stage.foe("hulk", 1600.0)
		await stage.steps(40)
		paused = true
		for word: String in arts:
			if words.has("ash"):
				await _burns(word)
			if words.has("page"):
				await _page(word)
			if words.has("beat"):
				await _beat(word)


func _open(how: Dictionary) -> void:
	paused = false
	if stage != null:
		stage.view.free()
		await process_frame
	stage = Stage.new()
	await stage.build(self, how)


func _shot(word: String) -> Image:
	var look := ArtLook.put(stage.view.world, word)
	stage.place._follow()
	if look != null:
		look._follow()
	stage.same_bits(look)
	return await stage.picture()


func _box(who: Node2D) -> Rect2i:
	return Rect2i(Vector2i(who.position - stage.place.corner) - Vector2i(170, 270), Vector2i(340, 290))


## Everybody stands out at least as well as in the usual look, on average and the faintest of them.
func _fight(which: String) -> void:
	seed(7)
	await _open(HARD[which])
	var x: float = HARD[which].at + 330.0
	for one in SIX:
		stage.foe(one, x)
		x += 230.0
	await stage.steps(20)
	stage.fight.play("mixed")
	check(await stage.moment(1200, HARD[which].nth), which + ": a blow has landed")
	paused = true
	var least := {}
	for word: String in [""] + arts:
		var by := await _stands_out(word, least.get("who", {}))
		if word == "":
			least = by
			print("  %s, usual look: %.3f, the faintest %.3f, %d people" % [which, by.mean, by.least, by.who.size()])
		else:
			print("  %s one by one, usual %s, here %s" % [word, _short(least.who), _short(by.who)])
			check(by.mean >= least.mean - NOISE and by.least >= least.least - NOISE, "%s, %s: people stand out by %.3f, the faintest by %.3f (usual look %.3f, %.3f)" % [which, word, by.mean, by.least, least.mean, least.least])


func _short(who: Dictionary) -> String:
	return " ".join(who.values().map(func(by: float) -> String: return "%.2f" % by))


## who: whom one can see at all in the usual look (not behind a wall, not beside the picture).
func _stands_out(word: String, who: Dictionary) -> Dictionary:
	var with := await _shot(word)
	var sum := 0.0
	var least := 1.0
	var seen := {}
	for one: Node2D in [stage.hero] + stage.foes.filter(func(f: Variant) -> bool: return is_instance_valid(f)):
		if not Rect2(60, 60, 1800, 1020).has_point(one.position - stage.place.corner - Vector2(0, 60)):
			continue                                               # half of him or more is beside the picture
		if not who.is_empty() and not who.has(one):
			continue
		one.visible = false
		var bare: Image = await stage.picture()
		one.visible = true
		var by: float = WldSee.stands_out(with, bare, _box(one)).by
		if by > 0.02:
			seen[one] = by
			sum += by
			least = minf(least, by)
		elif not who.is_empty():
			seen[one] = by
			least = 0.0
	if OS.has_environment("ART_KEEP"):
		with.save_png("%s/fight_%s.png" % [OS.get_environment("ART_KEEP"), word])
	return {"mean": sum / maxi(seen.size(), 1), "least": least, "who": seen}


## Through the holes in one who burns away one sees the land, not the border an art puts round him.
func _burns(word: String) -> void:
	var foe: Node2D = stage.foes[1]
	var box := _box(foe)
	var holes := {}
	for art: String in ["", word]:
		await _shot(art)
		foe.visible = false
		var bare: Image = await stage.picture()
		foe.visible = true
		var whole: Image = await stage.picture()
		foe.get("skin").body.ash(0.5)
		var half: Image = await stage.picture()
		foe.get("skin").body.ash(0.0)
		if art == "":
			for y in range(box.position.y + 4, box.end.y - 24, 2):
				for x in range(box.position.x + 4, box.end.x - 4, 2):
					if _far(whole, bare, x, y) > 0.15 and _far(half, bare, x, y) == 0.0 and _inside(whole, bare, x, y):
						holes[Vector2i(x, y)] = true
			continue
		var wrong := 0
		for at: Vector2i in holes:
			wrong += int(_far(half, bare, at.x, at.y) > 0.03)
		check(holes.size() > 100 and wrong == 0, "%s: of %d pixels in the holes of a burning foe %d show something else than the land" % [word, holes.size(), wrong])


func _inside(whole: Image, bare: Image, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i(5, 0), Vector2i(-5, 0), Vector2i(0, 5), Vector2i(0, -5)]:
		if _far(whole, bare, clampi(x + d.x, 0, 1919), clampi(y + d.y, 0, 1079)) < 0.05:
			return false
	return true


func _far(a: Image, b: Image, x: int, y: int) -> float:
	var p := a.get_pixel(x, y)
	var q := b.get_pixel(x, y)
	return maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b)))


## The margin of the page lies under the people: a hero at the edge of the picture is whole.
func _page(word: String) -> void:
	var look := ArtLook.put(stage.view.world, word)
	if look.number("frame") <= 0.0:
		return
	var had: Vector2 = stage.hero.position
	var seen: Array[float] = []
	for x: float in [had.x - stage.place.corner.x, 40.0]:
		stage.hero.position.x = stage.place.corner.x + x
		var with := await _shot(word)
		stage.hero.visible = false
		var bare: Image = await stage.picture()
		stage.hero.visible = true
		var changed := 0
		var box := _box(stage.hero).intersection(Rect2i(0, 0, 1920, 1080))
		var from := 0 if x < 100.0 else int(x) - 40                      # the same part of him in both pictures
		for y in range(box.position.y, box.end.y - 24, 2):
			for px in range(from, from + 40 + 60, 2):
				changed += int(_far(with, bare, px, y) > 0.06)
		seen.append(changed)
	stage.hero.position = had
	check(seen[1] >= seen[0] * 0.75, "%s: at the edge of the page one sees as much of him as in the middle: %d of %d" % [word, seen[1], seen[0]])


## The camera stands, nothing moves, the line is drawn anew: the land must not flicker.
func _beat(word: String) -> void:
	var a := await _shot(word)
	var look := ArtLook.put(stage.view.world, word)
	if look.number("boil") <= 0.0:
		return
	var was := look._beat
	look._t += ceili(1.0 / (ArtLook.STEP * look.number("boil")))
	look._follow()
	check(look._beat != was, word + ": the line is drawn anew")
	var b: Image = await stage.picture()
	var jumps := 0
	var all := 0
	for y in range(0, 1080, 3):
		for x in range(0, 1920, 3):
			all += 1
			jumps += int(_far(a, b, x, y) > JUMPS)
	check(float(jumps) / all <= MOST_JUMP, "%s: %.2f of a hundred pixels jump when the line is drawn anew" % [word, 100.0 * jumps / all])
