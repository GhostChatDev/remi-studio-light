class_name WldLevel
extends RefCounted
## The level of a place, read from level.txt: one thing in a line,  word: values.   # begins a remark. All numbers are px; the hero is about 240.
## x counts to the right from the left end. Heights count UP from the base line, so 0 is the usual ground, 90 a rise, -60 a hollow.
##   wide: 5760
##   ground: 0 0 grass, 1400 0, 1700 110, 2300 110 path, 2800 40       a line of points; a word after a point: what the ground wears from there on
##   ground: 3300 40 grass, 5760 0                                     the next line begins after a gap
##   ledge: 1500 330 1900 wood                                         from x 1500 to 1900 at height 330; one can jump up through it and drop through it
##   ledge: 6580 30 6770 unseen to=-105                               unseen: a painted thing is there already (a cart, a bough, a roof, steps), this only carries; to= the height at its right end
##   water: 2700 3400 -60                                              from, to, height of its surface
##   thing: willow 640 back size=1.1 down=10 flip                      a thing of place.txt; back (usual), front, far
##   lamp: 1200 230      birds: 2400 5      smoke: 1800 420             a light, a flock on the ground, smoke
##   string: 900 620 1700 560 lampions sag=90                           from x and height to x and height: lampions, flags, flowers, feast, washing, nets; far: in the plane behind, smaller and paler
##   life: cat 1200 430      life: dragonfly 2700 180 3                 small lives: x, height (none: on the ground), how many. KINDS in wld_small.gd
##   hour: 18.6      weather: pollen      lamps: out                    for this level other than place.txt says
##   layers: hills shore reeds                                          only these layers of the place are seen here
##   dark: 3640 200                                                      nobody is at home there: things within 200 px of x have no light
##   shade: 2930 420 0.2                                                 behind the play it is so much darker around x, so many px to each side; -0.2: a lighter mist
##   along: 5000                                                        a room that lies so many px farther along the way: sky and layers are not the same spot again
##   start: 300          at: chest 2100     at: foe_a 1500 200          a name for a spot: ground.spawn("chest"); with a height, or on the ground
##   at: carrier 2300 200                                               something of the game carries her over this hole: the check lets it be so wide
## Slips of the pen never stop a game: `told` has them as plain sentences with their line.

const WORDS: Array[String] = ["wide", "ground", "ledge", "water", "thing", "lamp", "birds", "smoke", "start", "at", "base", "deep", "high", "string", "life", "hour", "weather", "lamps", "layers", "along", "shade", "dark"]
const WEARS: Array[String] = ["grass", "lush", "dry", "blue", "path", "wood", "stone"]

var wide: int = 5760
var base: int = 900                # y of the base line in the world: so far under the upper edge of the first picture
var deep: int = 1080               # y of the lowest edge that is seen
var high: int = 700                # px above the first picture into which one may climb
var grounds: Array = []            # [{"points": PackedVector2Array in world px, "wears": [word for each point]}]
var ledges: Array = []             # [{"from", "to", "y", "y2": at its right end, "wears"}]
var shades: Array = []             # [{"x", "half", "much"}]
var darks: Array[Vector2] = []     # x, px to each side: the things that stand there have no light
var waters: Array = []             # [{"from", "to", "y"}]
var things: Array = []             # [{"id", "x", "lane", "size", "down", "flip", "line"}]
var lamps: Array = []              # [Vector2]
var birds: Array = []              # [{"x", "count"}]
var smokes: Array = []             # [Vector2]
var spots: Dictionary = {}         # name -> [[x, y or INF: on the ground]]
var strings: Array = []            # [{"a", "b", "sag", "kind", "line"}]
var lives: Array = []              # [{"kind", "x", "y" or INF, "count", "line"}]
var hour: float = -1.0             # -1: as place.txt says
var weather: String = ""
var lit: bool = true
var along: int = 0
var layers: Array = []             # empty: all
var told: Array[String] = []


static func open(file: String) -> WldLevel:
	var l := WldLevel.new()
	if not FileAccess.file_exists(file):
		l.told.append("%s is not there, so there is only a flat ground" % file)
	else:
		l.read(FileAccess.get_file_as_string(file))
	l._mend()
	return l


static func of_text(text: String) -> WldLevel:
	var l := WldLevel.new()
	l.read(text)
	l._mend()
	return l


func read(text: String) -> void:
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.get_slice("#", 0).strip_edges()
		if line == "":
			continue
		var word := line.get_slice(":", 0).strip_edges()
		if not ":" in line or not word in WORDS:
			told.append("line %d: nobody knows \"%s\".%s Words: %s" % [n, word.left(30), _near(word, WORDS), ", ".join(WORDS)])
			continue
		_line(word, line.substr(line.find(":") + 1).strip_edges(), n)


func _line(word: String, rest: String, n: int) -> void:
	var bits := rest.replace(",", " ").split(" ", false)
	match word:
		"wide", "base", "deep", "high", "along":
			var v := _numbers(bits, 1, n, word + ": one number")
			if not v.is_empty():
				set(word, int(v[0]))
		"ground": _ground(rest, n)
		"ledge":
			var v := _numbers(bits, 3, n, "ledge: from, height, to, for example  ledge: 1500 330 1900 wood")
			if not v.is_empty():
				var one := {"from": minf(v[0], v[2]), "to": maxf(v[0], v[2]), "y": -v[1], "y2": -v[1], "wears": "wood"}
				for b in bits.slice(3):
					if b.begins_with("to=") and b.substr(3).is_valid_float():
						one.y2 = -float(b.substr(3))
					else:
						one.wears = b if b == "unseen" else _wears(b, n)
				ledges.append(one)
		"shade":
			var v := _numbers(bits, 3, n, "shade: x, px to each side, how much, for example  shade: 2930 420 0.2")
			if not v.is_empty():
				shades.append({"x": v[0], "half": maxf(v[1], 60.0), "much": clampf(v[2], -0.6, 0.6)})
		"dark":
			var v := _numbers(bits, 2, n, "dark: x, px to each side, for example  dark: 3640 200")
			if not v.is_empty():
				darks.append(Vector2(v[0], absf(v[1])))
		"water":
			var v := _numbers(bits, 3, n, "water: from, to, height, for example  water: 2700 3400 -60")
			if not v.is_empty():
				waters.append({"from": minf(v[0], v[1]), "to": maxf(v[0], v[1]), "y": -v[2]})
		"thing": _thing(bits, n)
		"lamp", "smoke":
			var v := _numbers(bits, 2, n, word + ": x and height")
			if not v.is_empty():
				(lamps if word == "lamp" else smokes).append(Vector2(v[0], -v[1]))
		"birds":
			var v := _numbers(bits, 1, n, "birds: x, and how many")
			if not v.is_empty():
				birds.append({"x": v[0], "count": clampi(int(bits[1]), 1, 12) if bits.size() > 1 and bits[1].is_valid_int() else 5})
		"string": _string(bits, n)
		"life": _life(bits, n)
		"hour":
			var v := _numbers(bits, 1, n, "hour: 0 to 24, for example  hour: 18.6")
			if not v.is_empty():
				hour = fposmod(v[0], 24.0)
		"weather":
			if WldPlace.WEATHERS.has(rest):
				weather = rest
			else:
				told.append("line %d: there is no weather \"%s\".%s There is: %s" % [n, rest, _near(rest, Array(WldPlace.WEATHERS.keys(), TYPE_STRING, "", null)), ", ".join(WldPlace.WEATHERS.keys())])
		"lamps":
			if rest in ["on", "out"]:
				lit = rest == "on"
			else:
				told.append("line %d: lamps: on, or out" % n)
		"layers": layers = Array(bits)
		"start":
			var v := _numbers(bits, 1, n, "start: x")
			if not v.is_empty():
				spots["P"] = [[v[0], INF]]
		"at":
			if bits.size() < 2 or not bits[1].is_valid_float():
				told.append("line %d: at: a name and x, for example  at: chest 2100" % n)
				return
			if not spots.has(bits[0]):
				spots[bits[0]] = []
			spots[bits[0]].append([float(bits[1]), -float(bits[2]) if bits.size() > 2 and bits[2].is_valid_float() else INF])


func is_dark(x: float) -> bool:
	return darks.any(func(d: Vector2) -> bool: return absf(d.x - x) <= d.y)


func _string(bits: PackedStringArray, n: int) -> void:
	var v := _numbers(bits, 4, n, "string: x and height, x and height, and what hangs on it, for example  string: 900 620 1700 560 lampions")
	if v.is_empty():
		return
	var kinds := Array(WldStrings.KINDS.keys(), TYPE_STRING, "", null)
	var s := {"a": Vector2(v[0], -v[1]), "b": Vector2(v[2], -v[3]), "sag": absf(v[2] - v[0]) * 0.10 + 14.0, "kind": "lampions", "far": false, "line": n}
	for b in bits.slice(4):
		if b in kinds:
			s.kind = b
		elif b == "far":
			s.far = true
		elif b.begins_with("sag=") and b.substr(4).is_valid_float():
			s.sag = float(b.substr(4))
		else:
			told.append("line %d: nothing called \"%s\" hangs on a string.%s There is: %s, and sag=90, and far for one in the plane behind" % [n, b, _near(b, kinds), ", ".join(kinds)])
	if s.a.x > s.b.x:
		var a: Vector2 = s.a
		s.a = s.b
		s.b = a
	strings.append(s)


func _life(bits: PackedStringArray, n: int) -> void:
	var kind := bits[0] if not bits.is_empty() else ""
	if not kind in WldSmall.KINDS:
		told.append("line %d: there is no small life \"%s\".%s There is: %s" % [n, kind, _near(kind, WldSmall.KINDS), ", ".join(WldSmall.KINDS)])
		return
	var v := _numbers(bits.slice(1), 1, n, "life: which, x, its height, how many, for example  life: dragonfly 2700 180 3")
	if v.is_empty():
		return
	var y := -float(bits[2]) if bits.size() > 2 and bits[2].is_valid_float() else INF
	lives.append({"kind": kind, "x": v[0], "y": y, "count": clampi(int(bits[3]), 1, 12) if bits.size() > 3 and bits[3].is_valid_int() else 1, "line": n})


func _ground(rest: String, n: int) -> void:
	var points := PackedVector2Array()
	var wears := []
	var now := "grass" if grounds.is_empty() else String(grounds[-1].wears[-1])
	for part in rest.split(",", false):
		var bits := part.split(" ", false)
		if bits.size() < 2 or not bits[0].is_valid_float() or not bits[1].is_valid_float():
			told.append("line %d: \"%s\" is no point. Write x and height, for example  1400 0" % [n, part.strip_edges()])
			continue
		if bits.size() > 2:
			now = _wears(bits[2], n)
		var p := Vector2(float(bits[0]), -float(bits[1]))
		if not points.is_empty() and p.x < points[-1].x:
			told.append("line %d: the point %s %s stands left of the one before it. The ground goes from left to right; it is left out" % [n, bits[0], bits[1]])
			continue
		points.append(p)
		wears.append(now)
	if points.size() < 2:
		told.append("line %d: a ground needs two points at least" % n)
		return
	if not grounds.is_empty() and grounds[-1].points[-1] == points[0]:      # it goes on where the line before ended: one ground
		var one: Dictionary = grounds[-1]
		one.points = one.points + points.slice(1)
		one.wears = one.wears.slice(0, -1) + wears
		return
	grounds.append({"points": points, "wears": wears, "line": n})


func _thing(bits: PackedStringArray, n: int) -> void:
	if bits.size() < 2 or not bits[1].is_valid_float():
		told.append("line %d: thing: its name and x, for example  thing: willow 640" % n)
		return
	var t := {"id": bits[0], "x": float(bits[1]), "lane": "back", "size": 1.0, "down": 0.0, "up": 0.0, "flip": false, "line": n}
	for b in bits.slice(2):
		if b in ["back", "front", "far"]:
			t.lane = b
		elif b == "flip":
			t.flip = true
		elif b.get_slice("=", 0) in ["size", "down", "up"] and b.get_slice("=", 1).is_valid_float():
			t[b.get_slice("=", 0)] = float(b.get_slice("=", 1))
		else:
			told.append("line %d: a thing knows no \"%s\". It knows back, front, far, flip, size=1.2, down=10, up=40" % [n, b])
	things.append(t)


func _numbers(bits: PackedStringArray, count: int, n: int, how: String) -> Array:
	var out := []
	for i in count:
		if i >= bits.size() or not bits[i].is_valid_float():
			told.append("line %d: %s" % [n, how])
			return []
		out.append(float(bits[i]))
	return out


func _wears(word: String, n: int) -> String:
	if word in WEARS:
		return word
	told.append("line %d: the ground can't wear \"%s\".%s It can: %s" % [n, word, _near(word, WEARS), ", ".join(WEARS)])
	return "grass"


## Heights become places in the world; what is missing gets its usual form.
func _mend() -> void:
	if grounds.is_empty():
		grounds.append({"points": PackedVector2Array([Vector2(0, 0), Vector2(wide, 0)]), "wears": ["grass", "grass"], "line": 0})
	grounds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.points[0].x < b.points[0].x)
	for g: Dictionary in grounds:
		for i in g.points.size():
			g.points[i].y += base
		wide = maxi(wide, int(g.points[-1].x))
	for list: Array in [ledges, waters]:
		for one: Dictionary in list:
			one.y += base
			if one.has("y2"):
				one.y2 += base
	for s: Dictionary in strings:
		s.a.y += base
		s.b.y += base
	for l: Dictionary in lives:
		if l.y != INF:
			l.y += base
	_wet()
	for list: Array in [lamps, smokes]:
		for i in list.size():
			list[i].y += base
	for name: String in spots:
		for one: Array in spots[name]:
			if one[1] != INF:
				one[1] += base
	if not spots.has("P"):
		told.append("there is no start, so the hero stands at 300. Write  start: 300")
		spots["P"] = [[300.0, INF]]


## Where the ground has a gap one would look under the world. There is water now, and a sentence that says so.
func _wet() -> void:
	for i in grounds.size() - 1:
		var a: Vector2 = grounds[i].points[-1]
		var b: Vector2 = grounds[i + 1].points[0]
		if b.x - a.x < 40.0:
			continue
		if waters.any(func(w: Dictionary) -> bool: return w.from <= a.x + 4.0 and w.to >= b.x - 4.0):
			continue
		var y := minf(maxf(a.y, b.y) + 60.0, deep - 40.0)
		waters.append({"from": a.x - 20.0, "to": b.x + 20.0, "y": y})
		told.append("from %d to %d one sees under the world, so there is water now. Write it yourself to choose its height: water: %d %d %d" % [int(a.x), int(b.x), int(a.x - 20), int(b.x + 20), int(base - y)])


static func _near(word: String, words: Array[String]) -> String:
	var best := ""
	var much := 0.55
	for w in words:
		if w.similarity(word) > much:
			much = w.similarity(word)
			best = w
	return " Did you mean \"%s\"?" % best if best != "" else ""
