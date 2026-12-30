extends TestKit
## The painted signs: when a mark is there, how it is told apart, how large and how bright all is, that nothing flickers, and that the older signs
## go and come back. With kit combo beside it: the same fight, step by step, with and without signs.

const SCENE: String = "res://kit/combo/cmb_scene.gd"
const FEEL: String = "res://kit/feel/fx_feel.gd"
const MEADOW: String = "res://kit/world/places/meadow"
const PHONE: float = 720.0 / 1080.0
const TYPES: Array[String] = ["strike", "swoop", "charge", "leap", "aimed", "fan", "ring", "spiral", "lob", "rain", "beam", "wave"]


func run() -> void:
	ActInput.setup()
	ActJuice.calm = false
	_marks()
	_hand()
	_numbers()
	_calm()
	_tally()
	await _world()
	await _light()
	await _fight()
	ActJuice.calm = false


# --- before a blow ----------------------------------------------------------------------------------------------------------------------------

func _warning(type: String, warn: int, more: Dictionary = {}) -> ActFoe:
	var f := ActFoe.make("walker")
	f.pattern = {"type": type, "warn": warn}.merged(more)
	f.st = "warn"
	return f


func _marks() -> void:
	var late := 0
	var gone := 0
	for type in TYPES:
		for warn: int in [6, 15, 32, 60]:
			for more: Dictionary in [{}, {"pierces_guard": true}]:
				var f := _warning(type, warn, more)
				for t in warn:
					f.t = t
					var o := WldMarks.over(f)
					gone += int(o.is_empty())
					late += int(t >= 3 and (o.is_empty() or o.part < 1.0))
				f.free()
	check(gone == 0, "a foe that warns has a mark in every step, whatever the kind of blow and however long it warns")
	check(late == 0, "and it is whole from the fourth step on")
	var plain := WldMarks.shape(false, 1.0, 0.0, 0)
	var crossed := WldMarks.shape(true, 1.0, 0.0, 0)
	var slim := _around(plain.fill.points).size
	var broad := _around(crossed.fill.points).size
	check(slim.x < slim.y * 0.35 and broad.x > broad.y * 0.6, "told by shape: one is slim (%.2f wide), one that no guard stops is broad (%.2f)" % [slim.x / slim.y, broad.x / broad.y])
	var both := absf(WldMarks.CHALK.get_luminance() - WldMarks.DARK.get_luminance())
	check(both > 0.12 and absf(WldMarks.PAPER.get_luminance() - WldMarks.LEAD.get_luminance()) > 0.5, "each has a light and a dark part, so it stands on day and on night")
	var hard := _warning("strike", 32, {"unblockable": true})
	check(WldMarks.over(hard).crossed and WldMarks.crossed({"pierces_guard": true}) and not WldMarks.crossed({"type": "strike"}), "the crossed one stands for blows that go through a guard, and only for them")
	hard.t = 31
	check(WldMarks.over(hard).press == 1.0, "just before the blow it is drawn again, thicker")
	hard.st = "rest"
	check(WldMarks.over(hard).is_empty(), "a foe that does nothing has none")
	var view := Rect2(1000, 500, 1920, 1080)
	var out := 0
	for x: float in [900.0, 1000.0, 1960.0, 2920.0, 3000.0]:
		for y: float in [400.0, 560.0, 1580.0, 1900.0]:
			hard.position = Vector2(x, y)
			var size := WldMarks.high(240.0, true)
			var foot := WldMarks.foot(hard, size, view)
			out += int(not view.encloses(Rect2(foot - Vector2(size * 0.45, size * 1.3), Vector2(size * 0.9, size * 1.3))))
	check(out == 0, "over a foe at the edge of the picture it is still inside")
	hard.free()
	check(WldMarks.high(60.0, false) * PHONE >= 38.0 and WldMarks.high(240.0, true) * PHONE >= 50.0, "large enough on a phone: %d px of 720 at least" % int(WldMarks.high(60.0, false) * PHONE))


func _around(points: PackedVector2Array) -> Rect2:
	var r := Rect2(points[0], Vector2.ZERO)
	for p in points:
		r = r.expand(p)
	return r


# --- lettering and numbers --------------------------------------------------------------------------------------------------------------------

func _hand() -> void:
	check(WldHand.unknown("0123456789+-") == "", "our hand can write every digit, plus and minus")
	var same := {}
	for digit in "0123456789":
		var a := WldHand.write(digit)
		var r := _around(a.fill.points)
		same[str(a.fill.points)] = true
		check(r.size.y > 0.85 and r.size.y < 1.35 and r.end.y < 0.25, "%s is as high as the others and stands on the line: %.2f" % [digit, r.size.y])
	check(same.size() == 10, "no two digits are the same")
	check(WldHand.write("7", {"own": 0}).fill.points != WldHand.write("7", {"own": 1}).fill.points, "the next 7 is written anew, not printed")
	check(WldHand.write("88", {"part": 0.4}).fill.points.size() < WldHand.write("88").fill.points.size(), "it is written stroke by stroke")
	for i in 1500:
		WldHand.write(str(i))
	check(WldHand._made.size() <= WldHand.KEPT + 1, "what was written is not kept for ever: %d" % WldHand._made.size())


func _numbers() -> void:
	var n := WldNumbers.new()
	root.add_child(n)
	check(WldNumbers.high(80.0, 1) * PHONE >= 28.0, "the smallest number is %.0f px high on a phone" % (WldNumbers.high(80.0, 1) * PHONE))
	check(WldNumbers.high(240.0, 4) >= WldNumbers.high(240.0, 1) * 1.7 and WldNumbers.high(240.0, 3) > WldNumbers.high(240.0, 2), "a great blow has a far larger one")
	for i in 5:
		n.say(str(20 + i), Vector2(500, 500), 3, Vector2.RIGHT, "health", i + 1)
	var cross := 0
	for i in n.list.size():
		for k in i:
			cross += int(n.box(n.list[i]).intersects(n.box(n.list[k])))
	check(n.list.size() == 5 and cross == 0, "five in one step, and none lies on another")
	n.list.clear()
	n.taken = [Rect2(400, 300, 200, 160)]
	n.say("12", Vector2(500, 480), 2, Vector2.ZERO)
	check(not n.box(n.list[0]).intersects(n.taken[0]), "none stands on a mark or on a stroke of health")
	n.taken = []
	n.list.clear()
	n.view = Rect2(0, 0, 1920, 1080)
	var out := 0
	for at: Vector2 in [Vector2(5, 5), Vector2(1915, 20), Vector2(900, -300), Vector2(1950, 1200)]:
		for i in 4:
			n.say("128", at, 4, Vector2.RIGHT, "health", int(at.y) + 9)
			out += int(not n.view.encloses(n.box(n.list[-1])))
	check(out == 0, "every one is written inside the picture, also at its edge")
	n.list.clear()
	n.say("48", Vector2(500, 500), 4, Vector2.ZERO, "health", 7)
	var alone := n.list[0].home
	n.list.clear()
	for i in 3:
		n.say("8", Vector2(500, 500), 1, Vector2.ZERO, "health", 7)
	n.say("48", Vector2(500, 500), 4, Vector2.ZERO, "health", 7)
	check(n.list[-1].home == alone, "the others make room for a great one, it stands where it would stand alone")
	n.list.clear()
	n.say("6", Vector2(500, 500), 1, Vector2.ZERO, "health", 7)
	for i in 4:
		n.step()
		n.say("6", Vector2(500, 500), 1, Vector2.ZERO, "health", 7, true)
	check(n.list.size() == 1 and n.list[0].text == "30", "small ones on the same foe are added up: %s" % n.list[0].text)
	n.say("6", Vector2(500, 500), 1, Vector2.ZERO, "health", 8, true)
	check(n.list.size() == 2, "on another foe they are not")
	n.list.clear()
	for i in 30:
		n.say("5", Vector2(500 + i * 40, 500), 1, Vector2.ZERO, "health", 7)
	var stay := n.list.filter(func(o: WldNumbers.One) -> bool: return o.age < o.all - WldNumbers.DRIES).size()
	check(n.list.size() <= WldNumbers.MOST and stay <= WldNumbers.EACH, "never more than %d, and %d over one foe" % [n.list.size(), stay])
	for i in 200:
		n.step()
	check(n.list.is_empty(), "all dry in the end")
	n.free()


func _calm() -> void:
	var n := WldNumbers.new()
	root.add_child(n)
	var b := WldBits.new()
	root.add_child(b)
	var many := {}
	for calm: bool in [false, true]:
		ActJuice.calm = calm
		b.over.clear()
		b.under.clear()
		b.strike(Vector2(500, 500), Vector2.RIGHT, 4)
		b.puff(Vector2(500, 500), Vector2.RIGHT, 0.8, "earth")
		many[calm] = b.count()
	check(many[true] < many[false] * 0.8, "calm: fewer things fly, %d for %d" % [many[true], many[false]])
	n.say("88", Vector2(500, 500), 4, Vector2.RIGHT)
	var first := n.pose(n.list[0])
	var moved := false
	var rises := false
	var left: float = first.left
	for i in 70:
		n.step()
		if n.list.is_empty():
			break
		var p := n.pose(n.list[0])
		moved = moved or p.at != first.at or p.size != first.size
		rises = rises or p.left > left
		left = p.left
	check(not moved and not rises, "calm: a number stands still, does not spring, and its paint only gets less")
	ActJuice.calm = false
	var turns := 0
	var was := -1.0
	for left_ in range(200, 0, -1):
		var now := WldEmbers.size_of(left_)
		turns += int(was >= 0.0 and now > was)
		was = now
	check(turns == 0 and WldEmbers.size_of(1) < 0.5, "a mark of the companion gets smaller before it goes, it does not blink")
	n.free()
	b.free()


func _tally() -> void:
	check(WldTally.tally(1) == Vector2i(1, 0) and WldTally.tally(25) == Vector2i(25, 0) and WldTally.tally(26) == Vector2i(1, 1) and WldTally.tally(68) == Vector2i(18, 2), "the tally: 25 strokes in a row, then a new row")
	var t := WldTally.new()
	root.add_child(t)
	var c := Bench.new()
	root.add_child(c)
	t.follow(c)
	c.grew.emit(1)
	for i in 20:
		t.step()
	check(t.shown() == 0.0, "one blow is not yet a chain")
	for i in 4:
		c.grew.emit(i + 2)
	for i in 20:
		t.step()
	check(t.shown() == 1.0 and t.count == 5, "after five the paper lies there")
	c.ended.emit(5, 3, true)
	t.step()
	check(t.over == "hurt" and t.count == 5, "the number stays to be read when the chain is over")
	for i in 120:
		t.step()
	check(t.shown() == 0.0 and not t.visible, "then the paper goes")
	c.grew.emit(2)
	t.step()
	check(t.over == "" and t.count == 2, "a new chain begins a new paper")
	var out := 0
	for picture: Vector2 in [Vector2(1920, 1080), Vector2(1280, 720), Vector2(960, 540), Vector2(2560, 1080)]:
		t.fits(picture)
		out += int(not Rect2(Vector2.ZERO, picture).encloses(Rect2(t.at * t.scale.x, WldTally.SHEET * t.scale.x)))
	check(out == 0, "the paper lies inside a picture of any size")
	t.free()
	c.free()


# --- over the older signs ---------------------------------------------------------------------------------------------------------------------

func _world() -> void:
	var world := Node2D.new()
	root.add_child(world)
	var juice := ActJuice.new()
	world.add_child(juice)
	var shots := ActShots.new()
	world.add_child(shots)
	var foe := ActFoe.make("walker", {"brain": "stand", "hp": 50})
	world.add_child(foe)
	foe.set_skin(Figure.new())
	foe.position = Vector2(200, 200)
	foe.pattern = {"type": "strike", "warn": 30}
	var signs := WldSigns.over(world)
	await frames(2)
	check(not juice.numbers and juice.painter.is_valid() and shots.painter.is_valid(), "the numbers, sparks and shots of kit action are switched off")
	check(foe.self_modulate.a == 0.0 and foe.skin.modulate.a == 1.0 and not foe.skin.get("bars"), "and what a foe with a skin draws itself, but not its skin")
	if ResourceLoader.exists(FEEL):
		check(WldOld.LAYERS.all(func(l: String) -> bool: return load(FEEL).call("is_off", l)), "and the hard layers of kit feel")
	else:
		print("NOT CHECKED: the layers of kit feel, it is not here")
	ActJuice.number(Vector2(200, 100), "+12")
	ActJuice.burst(Vector2(200, 100), 10, Color.WHITE)
	juice.veil = 1.0
	await frames(1)
	check(juice.texts.is_empty() and juice.sparks.is_empty() and juice.veil == 0.0, "what they lay ready is taken: words, squares, the white over all")
	check(signs.numbers.list.size() == 1 and signs.numbers.list[0].kind == "gift" and signs.bits.count() > 0, "and is painted")
	signs.numbers.list.clear()
	foe.was_hit.emit(14, "hit")
	foe.tell("hurt", {"at": Vector2(200, 150), "push": Vector2.RIGHT, "weight": 4})
	check(signs.numbers.list.size() == 1 and signs.numbers.list[0].text == "14" and signs.numbers.list[0].weight == 4, "a blow says its number once, as heavy as it was")
	foe.was_hit.emit(0, "block")
	juice.painter.call("hit", Vector2(200, 150), 1, Vector2.LEFT)
	var bows := signs.bits.bows.size()
	foe.was_hit.emit(5, "hit")
	juice.painter.call("hit", Vector2(200, 150), 1, Vector2.LEFT)
	check(bows == 1 and signs.bits.bows.size() == 1, "a guard that holds has a sign of its own, a blow beside it in the same step has not")
	var later := ActFoe.make("walker", {"brain": "stand"})
	world.add_child(later)
	later.set_skin(Figure.new())
	await frames(2)
	check(signs.marks.foes.has(later) and later.self_modulate.a == 0.0, "somebody who comes later is met too")
	var bare := ActFoe.make("walker", {"brain": "stand"})
	world.add_child(bare)
	await frames(2)
	check(bare.self_modulate.a == 1.0, "a gray foe without a skin goes on drawing itself")
	for i in 60:
		signs.bits.strike(Vector2(200, 150), Vector2.RIGHT, 4)
		signs.bits.leaves(Vector2(200, 150), 200, 24)
		signs.bits.splash(Vector2(200, 150), 1.0)
	check(signs.bits.count() <= WldBits.MOST, "never more than %d small things" % WldBits.MOST)
	signs.free()
	check(juice.numbers and not juice.painter.is_valid() and not shots.painter.is_valid() and foe.self_modulate.a == 1.0 and foe.skin.get("bars"), "when they go, all of it is given back")
	if ResourceLoader.exists(FEEL):
		check(not WldOld.LAYERS.any(func(l: String) -> bool: return load(FEEL).call("is_off", l)), "also to kit feel")
	world.free()
	await frames(1)


## In the light of the day nothing may shine: over all hours a sign is no lighter than its paint, by night clearly darker, and still to be read.
func _light() -> void:
	var p := WldPlace.open(root, MEADOW, {"hour": 12.0, "smaller": 4})
	var signs := WldSigns.over(p)
	var paper := {}
	var least := 9.0
	var red := 9.0
	var over_ := 0
	for hour in 24:
		p.hour = hour
		await frames(8)
		var at := Vector2(2700, 700)
		var pale := signs.read(WldMarks.PAPER, at)
		var dark := signs.read(WldMarks.LEAD, at)
		paper[hour] = pale.get_luminance()
		over_ += int(pale.get_luminance() > WldMarks.PAPER.get_luminance() + 0.01)
		least = minf(least, (pale.get_luminance() + 0.05) / (dark.get_luminance() + 0.05))
		var chalk := signs.read(WldMarks.CHALK, at)
		over_ += int(chalk.v > WldMarks.CHALK.v + 0.01)
		red = minf(red, (chalk.get_luminance() + 0.05) / (signs.read(WldMarks.DARK, at).get_luminance() + 0.05))
		least = minf(least, (signs.read(WldNumbers.PAINT.health, at).get_luminance() + 0.05) / (signs.read(WldNumbers.LINE[1], at).get_luminance() + 0.05))
	check(red > 2.2, "the red chalk stands out from its dark rim at every hour, %.1f to 1 at least" % red)
	check(over_ == 0, "no hour makes a sign lighter than its paint")
	check(paper[0] < paper[12] * 0.88, "by night the paper is darker, it does not shine: %.2f, by day %.2f" % [paper[0], paper[12]])
	check(paper[0] > 0.35 and least > 3.0, "and can be read at every hour: light to dark %.1f to 1 at least" % least)
	p.free()
	if is_instance_valid(signs):
		signs.free()
	await frames(1)


# --- the same fight ---------------------------------------------------------------------------------------------------------------------------

func _fight() -> void:
	if not ResourceLoader.exists(SCENE):
		print("NOT CHECKED: a fight with and without signs, kit combo is not here")
		return
	var with_ := await _play(true)
	var without := await _play(false)
	var n := 0
	while n < with_.size() and n < without.size() and with_[n] == without[n]:
		n += 1
	check(with_.size() == without.size() and n == with_.size(), "a fight of %d steps goes exactly alike with and without signs (%d alike)" % [with_.size() * 5, n * 5])
	check(with_[-1] != with_[0], "and something happened in it: %s" % with_[-1])


func _play(signs: bool) -> Array[String]:
	seed(5)
	var p := WldPlace.open(root, MEADOW, {"hour": 12.0, "smaller": 4})
	var fight: RefCounted = load(SCENE).call("make", root, p.ground, {})
	var s: WldSigns = WldSigns.over(p) if signs else null    # before the foes come: nothing they do may hang on it
	fight.hero.place(Vector2(3700, p.ground.stands(3700, -100000)))
	for one: Array in [["grunt", 4000], ["slinger", 4300], ["plated", 4500]]:
		fight.foe(one[0], Vector2(one[1], p.ground.stands(one[1], -100000)))
	fight.play("mixed")
	var out: Array[String] = []
	for i in 420:
		await physics_frame
		if i % 5 == 4:
			var line := "%s %d %s" % [fight.hero.position.snappedf(0.01), fight.hero.hp, fight.hero.st]
			for f in ActWorld.actors:
				if f is ActFoe:
					line += " | %s %d" % [f.position.snappedf(0.01), f.hp]
			out.append(line)
	if s != null:
		s.free()
	fight.clear()
	p.free()
	await frames(2)
	return out


class Figure extends Node2D:
	var bars: bool = true


## Something with the signals of a counter.
class Bench extends Node:
	signal grew(count: int)
	signal ended(count: int, xp: int, by_hurt: bool)
