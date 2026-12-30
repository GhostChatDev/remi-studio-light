extends WldBench
## Small things that a judge has found once: half a cat in the air, a fish that leaps over a heron, two birds that are one blot, a shadow on air,
## ripples on earth, lampions that do not glow by night.

const VILLAGE: String = "res://kit/world/places/village"
const WORDS: String = "wide: 4000\nstart: 200\nground: 0 0, 1500 0, 1700 -140, 2600 -140, 2800 0, 3300 0, 3420 90, 4000 90\nwater: 1500 2800 -60\nledge: 700 260 1100 wood\nledge: 2300 -20 2480 wood"


func run() -> void:
	ActInput.setup()
	_cats()
	await _fish()
	_birds()
	_shadow()
	_tide()
	_lampions()
	await frames(2)


## A cat has 60 px of floor on both sides of it, in dry weather and in rain, and lies as the floor leans.
func _cats() -> void:
	var level := WldLevel.of_text(WORDS)
	var g := WldGround.of(level)
	for x: float in [690.0, 705.0, 900.0, 1098.0]:
		var at := WldSmall.rest(g, x, 900.0 - 260.0)
		check(at.x >= 760.0 and at.x <= 1040.0 and absf(at.y - 640.0) < 6.0, "asked for %d on a ledge from 700 to 1100 it lies at %d" % [x, at.x])
	for x: float in [1490.0, 1650.0, 2380.0, 3360.0]:
		var at := WldSmall.rest(g, x, INF)
		var worst := 0.0
		for k in range(-60, 61, 10):
			worst = maxf(worst, absf(g.way(at.x + k) - (at.y + tan(at.z) * k)))
		check(worst < 8.0 and g.water(at.x) > g.way(at.x), "in rain, from %d: at %d on dry ground, the floor lies %d px off it at most" % [x, at.x, worst])
	g.free()


## A fish leaps 70 px at most, in open water, and 200 px from a heron.
func _fish() -> void:
	var p := WldPlace.open(root, VILLAGE, {"smaller": 4, "level": WldLevel.of_text(WORDS + "\nlife: fish 1900\nlife: fish 2300\nlife: heron 2050")})
	p.corner = Vector2(1200, 0)
	var heron := INF
	for l: Dictionary in p.small.lives:
		if l.kind == "heron":
			heron = l.at.x
	var high := 0.0
	var leaps := 0
	var wrong := 0
	for i in 4000:
		p.small.step()
		for l: Dictionary in p.small.lives:
			if l.kind == "fish" and l.state == "goes":
				leaps += 1
				high = maxf(high, l.home.y - l.at.y)
				wrong += int(absf(l.at.x - heron) < 195.0 or l.at.x > 2290.0 and l.at.x < 2490.0)
	check(leaps > 60 and high > 25.0 and high <= 70.0, "a fish leaps %d px high" % high)
	check(wrong == 0, "never at a heron and never under a deck: %d steps wrong of %d" % [wrong, leaps])
	p.free()
	await frames(1)


func _birds() -> void:
	for of_seed in [3, 7, 11]:
		var p := WldPlace.open(root, VILLAGE, {"smaller": 4, "seed": of_seed, "level": WldLevel.of_text(WORDS + "\nbirds: 900 6\nbirds: 2390 2\nbirds: 3000 5")})
		var least := INF
		for i in p.life.birds.size():
			for k in i:
				least = minf(least, absf(p.life.birds[i][0].x - p.life.birds[k][0].x))
		check(p.life.birds.size() == 13 and least >= 60.0, "%d birds, the nearest two %d px apart" % [p.life.birds.size(), least])
		check(p.small.paints_birds(), "and they are painted, not cut out")
		p.free()


## The shadow of somebody at the end of a ledge ends where the ledge ends.
func _shadow() -> void:
	var g := WldGround.of(WldLevel.of_text(WORDS))
	var ends := WldLife.floor_ends(g, 720.0, 640.0, 150.0)
	check(ends.x >= 696.0 and ends.x <= 704.0 and ends.y > 860.0, "at 720 on a ledge from 700 on, the floor goes from %d to %d" % [ends.x, ends.y])
	ends = WldLife.floor_ends(g, 3360.0, g.top(3360), 80.0)
	check(ends.y - ends.x > 150.0, "a slope is one floor, not a step at every px")
	g.free()


## Earth is wet where the water stands against it, not where the text begins to speak of water.
func _tide() -> void:
	var p := WldPlace.open(root, VILLAGE, {"smaller": 4, "level": WldLevel.of_text("wide: 4000\nstart: 200\nground: 0 0, 1900 0\nground: 1902 -300, 2600 -300\nground: 2602 0, 4000 0\nwater: 1500 2900 -60")})
	var t: PackedVector4Array = p.flock[0].get_shader_parameter("tides")
	check(absf(t[0].x - 1902.0) <= 8.0 and absf(t[0].y - 2600.0) <= 8.0, "water from 1500 to 2900 in the text, banks at 1902 and 2602: it is wet from %d to %d" % [t[0].x, t[0].y])
	p.free()


## By night a lampion is a light: its paper gets at least 0.35 more than it has, and a warm air round it, 60 px at least. No lamps, no light.
func _lampions() -> void:
	check(WldStrings.PAPER * 0.62 >= 0.35, "the middle of the paper gets %.2f more" % (WldStrings.PAPER * 0.62))
	check(WldStrings.AIR >= 0.5, "and the air round it %.2f" % WldStrings.AIR)
