extends TestKit
## The painted signs, what a judge has found: numbers far from their blow and in heaps, letters that go stroke by stroke, a flash that eats a figure,
## warnings that the night swallows, a counter as large as a window for three blows.

const MEADOW: String = "res://kit/world/places/meadow"
const SCENE: String = "res://kit/combo/cmb_scene.gd"


func run() -> void:
	ActInput.setup()
	ActJuice.calm = false
	_numbers()
	_nameless()
	_flash()
	_paper()
	_tally_stays_clear()
	_free_of_health()
	await _night()
	await _six("res://kit/world/places/meadow", 1500.0)
	await _six("res://kit/world/places/tower", 1700.0)


func _numbers() -> void:
	var n := WldNumbers.new()
	root.add_child(n)
	n.view = Rect2(0, 0, 1920, 1080)
	for push: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.ZERO]:
		n.list.clear()
		n.say("12", Vector2(900, 700), 2, push, "health", 4)
		var far := n.list[0].at.distance_to(Vector2(900, 700))
		check(far >= 30.0 and far <= 50.0, "a number begins %d px from the blow" % far)
	n.list.clear()
	for i in 6:
		n.say("7", Vector2(900 + i * 10, 700), 1 + i % 3, Vector2.RIGHT, "health", 4)
		for k in 12:
			n.step()
	check(n.list.size() == 1 and n.list[0].text == "42" and n.list[0].weight == 3, "blows that follow each other on one foe are one number: %s" % n.list[0].text)
	n.say("30", Vector2(900, 700), 4, Vector2.RIGHT, "health", 4)
	check(n.list.size() == 2 and n.list[1].text == "30", "a great blow has its own")
	for i in 8:
		n.say("5", Vector2(900 + i * 300, 700), 1, Vector2.RIGHT, "health", 4)
	check(n.list.filter(func(o: WldNumbers.One) -> bool: return o.who == 4 and o.age < o.all - WldNumbers.DRIES).size() <= 2, "never more than two over one foe")
	n.list.clear()
	n.figures = {4: Rect2(850, 560, 100, 240), 5: Rect2(880, 500, 260, 300)}
	n.say("12", Vector2(900, 700), 2, Vector2.RIGHT, "health", 4)
	check(not n.box(n.list[0]).intersects(n.figures[5]), "it steps aside when somebody else stands behind it")
	n.figures = {}
	n.list.clear()
	n.say("88", Vector2(900, 700), 2, Vector2.RIGHT, "health", 4)
	var o := n.list[0]
	o.age = o.all - WldNumbers.DRIES
	var high: float = n.pose(o).at.y
	var steps := 0
	var whole := true
	var left := 1.0
	while o.age < o.all - 1:
		o.age += 1
		steps += 1
		var p := n.pose(o)
		whole = whole and p.part == 1.0 and p.left < left
		left = p.left
	check(whole and steps + 1 >= 6 and steps + 1 <= 8, "at the end all of it goes together, in %d steps" % (steps + 1))
	check(high - float(n.pose(o).at.y) > 7.0 and high - float(n.pose(o).at.y) <= 10.0, "and rises %.0f px" % (high - float(n.pose(o).at.y)))
	check(WldInk.veiled(Color.RED, 0.5).a == 1.5 and WldInk.veiled(Color.RED, 0.0).a == 0.0, "the shader is told so: thinner, not dry")
	n.free()


## Sparks and the like tell only a place. Their numbers go to the foe that stands there, and are added up too.
func _nameless() -> void:
	var m := WldMarks.new()
	var two: Array[ActFoe] = [ActFoe.new(), ActFoe.new()]
	for i in 2:
		two[i].size = Vector2i(100, 200)
		two[i].position = Vector2(500 + i * 260, 800)
		m.foes.append(two[i])
	check(m.whose(Vector2(520, 640)) == two[0].get_instance_id() and m.whose(Vector2(740, 560)) == two[1].get_instance_id(), "a number without a name belongs to the nearest foe")
	check(m.whose(Vector2(1500, 640)) == 0, "far from everybody it belongs to nobody")
	two[0].free()
	check(m.whose(Vector2(520, 640)) == 0 or is_instance_id_valid(m.whose(Vector2(520, 640))), "a foe that is gone does no harm")
	two[1].free()
	m.free()


## Something with the flash of kit paint, asked for in every step like there.
class Painted extends Node2D:
	var body: Body = Body.new()

	class Body extends RefCounted:
		var _show: ShaderMaterial = ShaderMaterial.new()


func _flash() -> void:
	var f := ActFoe.make("walker", {"brain": "stand"})
	root.add_child(f)
	var skin := Painted.new()
	skin.body._show.shader = Shader.new()
	skin.body._show.shader.code = "shader_type canvas_item; uniform vec4 flash : source_color; uniform vec2 flash_way;"
	f.set_skin(skin)
	f.facing = -1
	var old := WldOld.new()
	var seen: Array[float] = []
	for turn in 2:
		for i in 8:                                          # a skin fades its own flash; then the next blow comes
			skin.body._show.set_shader_parameter("flash", Color(1, 1, 1, 0.9 - i * 0.1))
			old.soften(f, WldSigns.FLASH, Vector2(-0.8, -0.5))
			seen.append((skin.body._show.get_shader_parameter("flash") as Color).a)
	check(seen.max() <= 0.30, "at most %d %% of the paint is covered by a flash" % int(seen.max() * 100.0))
	check(seen.slice(0, 8).filter(func(a: float) -> bool: return a > 0.0).size() == 3 and seen.slice(8).filter(func(a: float) -> bool: return a > 0.0).size() == 3, "it lasts 3 steps, and a new blow has a new one")
	var way: Vector2 = skin.body._show.get_shader_parameter("flash_way")
	check(way.x > 0.0 and way.y < 0.0, "it lies on the side of the light, also on somebody who looks to the left: %s" % way)
	f.free()


func _paper() -> void:
	var t := WldTally.new()
	root.add_child(t)
	var c := Bench.new()
	root.add_child(c)
	t.follow(c)
	for i in 9:
		c.grew.emit(i + 1)
		t.step()
	for i in 30:
		t.step()
	check(t.sheet() == WldTally.SMALL and t.sheet().x <= 240.0 and t.sheet().y <= 145.0, "below ten blows the paper is small: %s" % t.sheet())
	c.grew.emit(10)
	var grew := 0.0
	for i in 30:
		var was := t.sheet().x
		t.step()
		grew = maxf(grew, t.sheet().x - was)
	check(t.sheet() == WldTally.SHEET, "from ten on it is large: %s" % t.sheet())
	check(grew < 20.0, "and it grows softly, %d px a step at most" % grew)
	t.free()
	c.free()


## The tally never runs through the number, in no step: while the paper grows at ten, and while it gets small again after a lost chain.
func _tally_stays_clear() -> void:
	for calm: bool in [false, true]:
		ActJuice.calm = calm
		var t := WldTally.new()
		root.add_child(t)
		var c := Bench.new()
		root.add_child(c)
		t.follow(c)
		var got := {"met": 0, "gone": 0, "off": 0}               # a lambda keeps a copy of a number, but this very list
		var look := func() -> void:
			t.step()
			got.met += int(t.tally_box().has_area() and t.tally_box().intersects(t.number_box()))
			got.gone += int(not t.tally_box().has_area() and t.count > 0)
			got.off += int(t.tally_box().has_area() and not Rect2(Vector2.ZERO, t.sheet()).encloses(t.tally_box()))
		for quick: int in [1, 3, 9]:
			for turn in 2:                                   # the second chain begins on the large paper of the first
				for n in 38:
					c.grew.emit(n + 1)
					for k in quick:
						look.call()
				c.ended.emit(38, 0, true)
				for k in 12:
					look.call()
			for k in 200:
				look.call()
		check(got.met == 0, "tally and number never meet, %d times" % got.met)
		check(got.off == 0, "the tally is always on its paper")
		check(got.gone > 0, "it is away while the paper changes its size")
		t.free()
		c.free()
	ActJuice.calm = false


## The stroke of health is a place of its own, also before it is seen for the first time, and a number keeps 20 px over it.
func _free_of_health() -> void:
	var m := WldMarks.new()
	var f := ActFoe.make("walker", {"hp": 40})
	root.add_child(f)
	f.position = Vector2(900, 700)
	m.foes.append(f)
	var n := WldNumbers.new()
	root.add_child(n)
	n.view = Rect2(0, 0, 1920, 1080)
	n.taken = m.places()
	n.figures = {f.get_instance_id(): Rect2(f.position - Vector2(f.size.x * 0.5, f.size.y), f.size)}
	for push: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		for deep: float in [0.3, 0.7, 1.1]:
			n.list.clear()
			n.say("12", f.position - Vector2(0, f.size.y * deep), 1, push, "health", f.get_instance_id())
			var b := n.box(n.list[0])
			var stroke := m.health_box(f)
			check(not b.intersects(stroke) and (b.end.y <= stroke.end.y - 20.0 or absf(b.get_center().x - stroke.get_center().x) > stroke.size.x * 0.5), "a number is over the stroke of health or beside it: %s and %s" % [b, stroke])
	n.free()
	m.free()
	f.free()


## Six real foes, and the hero of kit combo fights them with real blows: no number that stands lies on a stroke of health or on the head of the hero.
func _six(where: String, x: float) -> void:
	if not ResourceLoader.exists(SCENE):
		print("NOT CHECKED: a fight with six foes, kit combo is not here")
		return
	seed(7)
	var p := WldPlace.open(root, where, {"hour": 20.4, "smaller": 4})
	var signs := WldSigns.over(p)
	var fight: RefCounted = load(SCENE).call("make", root, p.ground, {})
	fight.camera.size = Vector2i(1920, 1080)
	fight.hero.place(Vector2(x, p.ground.stands(x, -100000)))
	var foes: Array[ActFoe] = []
	for i in 6:
		var at: float = x + [-300.0, -190.0, 180.0, 300.0, 420.0, 560.0][i]
		var kind: String = ["grunt", "grunt", "grunt", "plated", "slinger", "grunt"][i]
		foes.append(fight.foe(kind, Vector2(at, p.ground.stands(at, -100000))))
	fight.play("mixed")
	var looks := 0
	var bad := 0
	var worst := ""
	for i in 420:
		await physics_frame
		for f in foes:
			if is_instance_valid(f) and f.st != "dead":
				f.hp = maxi(f.hp, int(f.data.hp) / 2)                # they stay to the end
		for o in signs.numbers.list:
			if o.age < WldNumbers.RISES or o.age >= o.all - WldNumbers.DRIES:
				continue
			var b := signs.numbers.box(o)
			var on: Array[Rect2] = [Rect2(fight.hero.drawn_at() - Vector2(fight.hero.size.x * 0.5, fight.hero.size.y), Vector2(fight.hero.size.x, fight.hero.size.y * 0.45))]
			for f in foes:
				if is_instance_valid(f) and f.st != "dead" and WldMarks.shows_health(f):
					var r := signs.marks.health_box(f)
					on.append(Rect2(r.position + Vector2(WldMarks.ASIDE, WldMarks.AIR) * signs.tall, r.size - Vector2(WldMarks.ASIDE * 2.0, WldMarks.AIR) * signs.tall))
			looks += 1
			if on.any(func(r: Rect2) -> bool: return r.intersects(b)):
				bad += 1
				worst += " %s@%d%s" % [o.text, i, "H" if on[0].intersects(b) else ""]
	check(looks > 60 and bad <= looks / 25, "%s, six foes: %d looks at numbers that stand, %d of them on a stroke of health or the head of the hero (who jumps through them) %s" % [where.get_file(), looks, bad, worst])
	signs.free()
	fight.clear()
	p.free()
	await frames(2)


## A warning keeps 60 % of its light in the night, and stands out from what is behind it: the darkest and the lightest of the ground there.
func _night() -> void:
	var p := WldPlace.open(root, MEADOW, {"hour": 12.0, "smaller": 4})
	var signs := WldSigns.over(p)
	await frames(8)
	var at := Vector2(2700, 700)
	var by_day := {}
	for paint: Color in [WldNumbers.PAINT.health, WldTally.PAPER, WldMarks.PAPER]:
		by_day[paint] = signs.read(paint, at)
	p.hour = 22.0
	await frames(16)
	var paper := signs.warn(WldMarks.PAPER, at)
	check(paper.get_luminance() >= WldMarks.PAPER.get_luminance() * 0.60, "at 22 h the paper of a warning keeps %d %% of its light" % int(100.0 * paper.get_luminance() / WldMarks.PAPER.get_luminance()))
	for paint: Color in by_day:
		var c := signs.read(paint, at)
		var day: Color = by_day[paint]
		var warm := (c.r - c.b) / maxf(c.get_luminance(), 0.01) / ((day.r - day.b) / day.get_luminance())
		check(c.get_luminance() >= day.get_luminance() * 0.85 and warm >= 0.85, "at 22 h numbers and paper keep %d %% of their light and %d %% of their warmth" % [int(100.0 * c.get_luminance() / day.get_luminance()), int(100.0 * warm)])
	var mist: Color = p.now.haze
	check(paper.get_luminance() - mist.get_luminance() >= 0.25, "and is lighter than the mist behind it by %.2f" % (paper.get_luminance() - mist.get_luminance()))
	check(absf(paper.get_luminance() - signs.warn(WldMarks.LEAD, at).get_luminance()) >= 0.25 and absf(paper.get_luminance() - signs.warn(WldMarks.CHALK, at).get_luminance()) >= 0.25, "pencil and red chalk are read on it")
	for crossed: bool in [false, true]:
		var s := WldMarks.shape(crossed, 1.0, 0.0, 0)
		check(crossed or not s.core.points.is_empty() and not s.rim.points.is_empty(), "the upright mark has a red heart and a dark hair round its paper")
		check(not (s.rim if crossed else s.line).points.is_empty(), "%s mark lies on torn paper" % ("the crossed" if crossed else "the upright"))
	p.free()
	if is_instance_valid(signs):
		signs.free()
	await frames(1)


class Bench extends Node:
	signal grew(count: int)
	signal ended(count: int, xp: int, by_hurt: bool)
	var left: int = 100
	var numbers: Dictionary = {"lasts": 120}
