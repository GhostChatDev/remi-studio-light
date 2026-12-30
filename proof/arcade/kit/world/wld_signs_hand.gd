class_name WldHand
extends RefCounted
## Our own lettering: digits and a few signs as strokes of a hand, a little different each time. No font.
##   var s := WldHand.write("128", {"part": 0.6})        -> {"line", "fill", "light": shapes for WldInk.stamp, "wide": in heights}
##   for name in ["line", "fill"]: WldInk.stamp(self, s[name], place, colour)          1 unit is the height of a digit, its feet stand at y 0
## Words: part 0..1 how much is written already; own 0..3 which hand; pencil: true for graphite instead of paint; bold 1 usual; under: a stroke below it

const LETTERS: Dictionary = {          # breadth, then strokes: x to the right, y from the top (0) to the foot (1)
	"0": [0.62, [[0.34, 0.03, 0.13, 0.17, 0.05, 0.52, 0.15, 0.87, 0.33, 0.98, 0.51, 0.82, 0.57, 0.46, 0.47, 0.13, 0.28, 0.05]]],
	"1": [0.40, [[0.05, 0.26, 0.18, 0.15, 0.28, 0.02], [0.28, 0.02, 0.27, 0.50, 0.24, 0.98]]],
	"2": [0.62, [[0.07, 0.24, 0.18, 0.05, 0.39, 0.03, 0.52, 0.19, 0.45, 0.43, 0.24, 0.72, 0.05, 0.95], [0.05, 0.95, 0.30, 0.90, 0.59, 0.94]]],
	"3": [0.60, [[0.08, 0.13, 0.27, 0.02, 0.48, 0.12, 0.44, 0.35, 0.22, 0.46], [0.22, 0.46, 0.49, 0.53, 0.54, 0.79, 0.33, 0.97, 0.05, 0.88]]],
	"4": [0.66, [[0.35, 0.02, 0.19, 0.36, 0.04, 0.65], [0.04, 0.65, 0.33, 0.63, 0.63, 0.61], [0.45, 0.33, 0.43, 0.66, 0.40, 0.99]]],
	"5": [0.60, [[0.53, 0.04, 0.33, 0.05, 0.14, 0.06], [0.14, 0.06, 0.11, 0.24, 0.09, 0.42], [0.09, 0.42, 0.33, 0.37, 0.53, 0.55, 0.48, 0.84, 0.27, 0.97, 0.04, 0.88]]],
	"6": [0.60, [[0.46, 0.03, 0.22, 0.22, 0.07, 0.56, 0.13, 0.87, 0.33, 0.98, 0.52, 0.80, 0.45, 0.56, 0.25, 0.52, 0.10, 0.68]]],
	"7": [0.60, [[0.05, 0.07, 0.30, 0.05, 0.57, 0.05], [0.57, 0.05, 0.38, 0.44, 0.23, 0.98], [0.20, 0.52, 0.48, 0.49]]],
	"8": [0.60, [[0.50, 0.15, 0.29, 0.02, 0.10, 0.17, 0.25, 0.42, 0.48, 0.63, 0.47, 0.88, 0.27, 0.98, 0.07, 0.84, 0.14, 0.61, 0.40, 0.38, 0.51, 0.18]]],
	"9": [0.60, [[0.52, 0.23, 0.33, 0.03, 0.10, 0.18, 0.12, 0.42, 0.33, 0.50, 0.52, 0.28], [0.54, 0.20, 0.51, 0.60, 0.36, 0.98]]],
	"+": [0.60, [[0.05, 0.58, 0.29, 0.56, 0.54, 0.55], [0.31, 0.32, 0.29, 0.56, 0.28, 0.81]]],
	"-": [0.50, [[0.05, 0.60, 0.24, 0.56, 0.44, 0.58]]],
	"x": [0.56, [[0.07, 0.40, 0.28, 0.65, 0.49, 0.93], [0.47, 0.38, 0.28, 0.66, 0.06, 0.95]]],
	"/": [0.50, [[0.45, 0.00, 0.26, 0.50, 0.04, 1.00]]],
	"%": [0.80, [[0.64, 0.02, 0.40, 0.50, 0.14, 0.99], [0.20, 0.08, 0.06, 0.20, 0.18, 0.34, 0.30, 0.20, 0.20, 0.08], [0.60, 0.66, 0.46, 0.79, 0.58, 0.93, 0.71, 0.79, 0.60, 0.66]]],
	"!": [0.34, [[0.20, 0.00, 0.18, 0.34, 0.14, 0.68], [0.11, 0.91, 0.14, 0.96]]],
	" ": [0.34, []],
}
const GAP: float = 0.07                # heights between two letters
const HALF: float = 0.076              # heights, half the breadth of the brush
const LINE: float = 0.050              # heights that the dark line stands out round it
const HANDS: int = 4
const KEPT: int = 500                  # shapes that are remembered

static var _made: Dictionary = {}


## What it can write, all else is left out. Empty: it can write all of it.
static func unknown(text: String) -> String:
	var out := ""
	for letter in text:
		if not LETTERS.has(letter):
			out += letter
	return out


static func wide(text: String) -> float:
	var x := 0.0
	for letter in text:
		if LETTERS.has(letter):
			x += LETTERS[letter][0] + GAP
	return maxf(x - GAP, 0.0)


## A text as shapes, its middle at x 0. The same text in the same words is made once.
static func write(text: String, words: Dictionary = {}) -> Dictionary:
	var own: int = int(words.get("own", 0)) % HANDS
	var part: float = snappedf(clampf(words.get("part", 1.0), 0.0, 1.0), 0.05)
	var pencil: bool = words.get("pencil", false)
	var bold: float = snappedf(words.get("bold", 1.0), 0.05)
	var key := "%s|%d|%.2f|%s|%.2f|%s" % [text, own, part, pencil, bold, words.get("under", false)]
	if _made.has(key):
		return _made[key]
	if _made.size() > KEPT:
		_made.clear()
	var ways: Array[PackedVector2Array] = []
	var x := -wide(text) * 0.5
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(text) + own * 101
	for letter in text:
		if not LETTERS.has(letter):
			continue
		var up := dice.randf_range(-0.035, 0.035)
		var lean := dice.randf_range(-0.05, 0.03)
		for one: Array in LETTERS[letter][1]:
			var way := PackedVector2Array()
			for i in one.size() / 2:
				var y: float = one[i * 2 + 1] - 1.0
				way.append(Vector2(x + one[i * 2] - y * lean, y + up) + Vector2(dice.randf_range(-0.012, 0.012), dice.randf_range(-0.012, 0.012)))
			ways.append(way)
		x += LETTERS[letter][0] + GAP
	if words.get("under", false):
		var w := wide(text) * 0.5
		ways.append(PackedVector2Array([Vector2(-w - 0.10, 0.20), Vector2(-w * 0.2, 0.13), Vector2(w + 0.16, 0.17)]))
	var out := {"line": WldInk.shape(), "fill": WldInk.shape(), "light": WldInk.shape(), "wide": wide(text)}
	var done := part * ways.size()
	for i in ways.size():
		var p := clampf(done - i, 0.0, 1.0)
		var half := HALF * bold
		var press := Vector3(0.80, 1.10, 0.58)
		var under_it := PackedVector2Array()                 # the dark lies a little lower, as under wet paint
		var lifted := PackedVector2Array()                   # and lighter paint on the side of the light, only where the brush was full
		for q in ways[i]:
			under_it.append(q + Vector2(0.014, 0.018))
			lifted.append(q + Vector2(-0.016, -0.022))
		WldInk.stroke(out.line, WldInk.WASH, under_it, (half + LINE) * 1.12, Vector3(0.92, 1.0, 0.80), p, own * 7 + i)
		WldInk.stroke(out.fill, WldInk.PENCIL if pencil else WldInk.BRUSH, ways[i], half, press, p, own * 11 + i + 3)
		if not pencil:
			WldInk.stroke(out.light, WldInk.BRUSH, lifted, half * 0.36, Vector3(0.7, 1.0, 0.0), minf(p, 0.55), own * 5 + i + 9)
	_made[key] = out
	return out
