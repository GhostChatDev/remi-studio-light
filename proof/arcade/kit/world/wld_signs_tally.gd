class_name WldTally
extends Node2D
## The counter of a chain: pencil on a scrap of warm paper, small with number and tally side by side, and from ten blows on a larger one. The number large, under it a tally: a stroke for each blow, every fifth across the four
## before it, twenty-five fill the row; each full row becomes one small lozenge beside the number. A line at the foot of the paper gets shorter until the
## chain is over. When it ends the number is underlined; when the hero was hurt it is crossed out in red chalk.
##   tally.follow(counter)      any node with the signals grew(count), reached(reward), ended(count, xp, by_hurt): the CmbCounter of kit combo
## WldSigns puts it on the picture and finds the counter itself. `at`: the upper left corner of the paper, px of 1920 x 1080.

const SHEET: Vector2 = Vector2(336, 206)
const SMALL: Vector2 = Vector2(232, 140)
const LARGE_FROM: int = 10             # blows from which on the paper is as large as SHEET
const GROWS: int = 14                  # steps
const ROW: int = 25
const FROM: int = 2                    # blows from which on it is shown
const DRAWN: int = 4                   # steps for one stroke of the tally
const COMES: int = 9
const DRIES: int = 3                   # steps until the tally is gone, 0.05 s; it comes again in as many
const STAYS: int = 62                  # steps it is still read when the chain is over
const GOES: int = 16
const RING: int = 60
const PAPER: Color = Color("f1e2c0")
const LEAD: Color = Color("35313a")
const CHALK: Color = Color("c03a24")
const WARM: Color = Color("d9762c")

var at: Vector2 = Vector2(1920.0 - SHEET.x - 40.0, 44.0)
var lit: Callable = func(paint: Color) -> Color: return paint
var counter: Node = null
var count: int = 0                     # what is written on it
var over: String = ""                  # how the chain ended: "", "well", "hurt"
var _large: float = 0.0                # 0 the small paper, 1 the large one
var _row: float = 1.0                  # how much of the tally is there: it dries before the paper changes its size, and comes again when the paper lies still
var _row_on: float = 0.0               # and for which paper it is laid out
var _there: float = 0.0                # 0 away, 1 lies there
var _since: int = 999                  # steps since the last blow
var _ended: int = 0
var _ring: int = 0
var _ink: WldInk = WldInk.new()
var _strokes: Array[Dictionary] = []
var _marks: Dictionary = {}


func _init() -> void:
	material = WldInk.material()
	for i in 5:                                              # five strokes as a hand makes them, the last one goes across
		var s := WldInk.shape()
		var way := PackedVector2Array([Vector2(0.03 * (i % 2), -1.0), Vector2(-0.03, -0.5), Vector2(0.02 * (i % 3), 0.0)]) if i < 4 else PackedVector2Array([Vector2(-1.18, -0.20), Vector2(-0.55, -0.48), Vector2(0.14, -0.86)])
		WldInk.stroke(s, WldInk.PENCIL, way, 0.058, Vector3(0.9, 1.0, 0.6), 1.0, i * 7 + 2)
		_strokes.append(s)
	for what: Array in [["ring", [Vector2(0.10, -1.22), Vector2(-1.02, -0.92), Vector2(-1.10, -0.10), Vector2(-0.1, 0.24), Vector2(1.0, -0.02), Vector2(1.06, -0.86), Vector2(0.25, -1.24), Vector2(-0.35, -1.16)]], ["cross", [Vector2(-1.1, -0.16), Vector2(0.0, -0.52), Vector2(1.15, -0.92)]], ["under", [Vector2(-1.0, 0.16), Vector2(0.0, 0.10), Vector2(1.05, 0.13)]]]:
		for part in 6:
			var s := WldInk.shape()
			WldInk.stroke(s, WldInk.PENCIL, PackedVector2Array(what[1]), 0.050, Vector3(0.7, 1.0, 0.5), (part + 1) / 6.0, 17)
			_marks["%s%d" % [what[0], part]] = s


func follow(who: Node) -> void:
	counter = who
	who.connect("grew", _grew)
	if who.has_signal("reached"):
		who.connect("reached", func(_reward: Dictionary) -> void: _ring = RING)
	if who.has_signal("ended"):
		who.connect("ended", func(many: int, _xp: int, by_hurt: bool) -> void:
			count = many
			over = "hurt" if by_hurt else "well"
			_ended = 0)


## A picture of another size: the paper is as large in it as in one of 1080 lines, and hangs in its right corner unless the game said where.
func fits(picture: Vector2, corner: Variant = null) -> void:
	scale = Vector2.ONE * picture.y / 1080.0
	at = corner if corner is Vector2 else Vector2(picture.x / scale.x - SHEET.x - 40.0, 44.0)


func _grew(many: int) -> void:
	count = many
	over = ""
	_since = 0


## Strokes in the row and full rows, for a number of blows.
static func tally(many: int) -> Vector2i:
	return Vector2i(0, 0) if many <= 0 else Vector2i((many - 1) % ROW + 1, (many - 1) / ROW)


## How large the paper is in this step. It keeps its upper right corner.
func sheet() -> Vector2:
	return SMALL.lerp(SHEET, smoothstep(0.0, 1.0, _large)).round()


## How much of the paper is there, 0 to 1.
func shown() -> float:
	return _there


func step() -> void:
	_since += 1
	_ring = maxi(_ring - 1, 0)
	if over != "":
		_ended += 1
	var wanted := count >= FROM and (over == "" or _ended < STAYS)
	var goal := 1.0 if count >= LARGE_FROM else 0.0 if over == "" else _large
	if _there <= 0.0:                                        # nobody sees it: it is as large as it has to be
		_large = goal
		_row = 1.0
		_row_on = goal
	elif _large != goal or _row_on != goal:
		_row = maxf(_row - 1.0 / DRIES, 0.0)
		if _row <= 0.0:
			_large = move_toward(_large, goal, 1.0 / GROWS)
			_row_on = _large
	else:
		_row = minf(_row + 1.0 / DRIES, 1.0)
	_there = move_toward(_there, 1.0 if wanted else 0.0, 1.0 / (COMES if wanted else GOES))
	if _there <= 0.0 and over != "":
		count = 0
		over = ""
	visible = _there > 0.0
	if visible:
		queue_redraw()


## Where the number stands on the paper in this step, px of the paper: {"middle" of its foot, "high" of a digit}.
func _number() -> Dictionary:
	var g := smoothstep(0.0, 1.0, _large)
	return {"middle": Vector2(62.0, 96.0).lerp(Vector2(SHEET.x * 0.5 - 14.0, 124.0), g), "high": lerpf(66.0, 98.0, g)}


func number_box() -> Rect2:
	var n := _number()
	var wide := WldHand.wide(str(count)) * float(n.high) * (1.0 if ActJuice.calm else 1.0 + 0.14 * pow(1.0 - clampf(_since / 6.0, 0.0, 1.0), 2.0))
	return Rect2(n.middle - Vector2(wide * 0.5, n.high), Vector2(wide, float(n.high) * 1.04))


## The box of the tally, empty while it is away.
func tally_box() -> Rect2:
	if _row <= 0.0 or tally(count).x == 0:
		return Rect2()
	var r := Rect2(_stroke_at(0) - Vector2(3, 32), Vector2(6, 33))
	return r.merge(Rect2(_stroke_at(tally(count).x - 1) - Vector2(3, 32), Vector2(6, 33)))


func _stroke_at(i: int) -> Vector2:
	var p := Vector2(116.0, 92.0).lerp(Vector2(37.0, SHEET.y - 34.0), _row_on) + Vector2((i / 5) * lerpf(50.0, 56.0, _row_on) + (i % 5) * lerpf(9.5, 10.5, _row_on), 0)
	return p - Vector2(4.0 if i % 5 == 4 else 0.0, 0)


func _draw() -> void:
	var calm := ActJuice.calm
	var soft := smoothstep(0.0, 1.0, _there)
	var away := Vector2.ZERO if calm else Vector2((1.0 - soft) * (SHEET.x + 90.0), (1.0 - soft) * (60.0 if over != "" else -14.0))
	var lean := 0.022 if calm else 0.022 + (1.0 - soft) * 0.16
	var left := soft if calm else 1.0
	var size_ := sheet()
	(material as ShaderMaterial).set_shader_parameter("paper", size_)
	var place := Transform2D(lean, at + away + Vector2(SHEET.x - size_.x, 0))
	var paper: Color = lit.call(PAPER)
	var lead: Color = lit.call(LEAD)
	draw_set_transform_matrix(place)
	_ink.thing(WldInk.PAPER, size_ * 0.5 + Vector2(7, 9), Vector2(size_.x * 0.5, 0), Vector2(0, size_.y * 0.5), Color(paper.r * 0.10, paper.g * 0.10, paper.b * 0.16, 0.34 * left), 4)
	_ink.thing(WldInk.PAPER, size_ * 0.5, Vector2(size_.x * 0.5, 0), Vector2(0, size_.y * 0.5), Color(paper, left), 4)
	var time := float(counter.get("left")) / maxf(float((counter.get("numbers") as Dictionary).get("lasts", 120)), 1.0) if is_instance_valid(counter) and counter.get("numbers") is Dictionary and over == "" else 0.0
	if time > 0.0:
		var long := (size_.x - 60.0) * clampf(time, 0.0, 1.0)
		_ink.thing(WldInk.PENCIL, Vector2(30.0 + long * 0.5, size_.y - 20.0), Vector2(long * 0.5, 0), Vector2(0, 3.6), Color(lit.call(WARM), left), 9)
	var t := tally(count)
	for i in t.y:                                            # each full row: a small lozenge
		var p := Vector2(size_.x - 34.0 - (i / 4) * 22.0, 34.0 + (i % 4) * 22.0)
		_ink.thing(WldInk.LEAF, p, Vector2(0.5, -11.0), Vector2(7.0, 0.5), Color(lit.call(WARM), left), i + 2)
	_ink.flush(self)
	var high: float = _number().high
	var size := high * (1.0 if calm else 1.0 + 0.14 * pow(1.0 - clampf(_since / 6.0, 0.0, 1.0), 2.0))
	var word := WldHand.write(str(count), {"pencil": true, "own": count % WldHand.HANDS, "bold": 1.15})
	var middle: Vector2 = _number().middle
	WldInk.stamp(self, word.fill, place * Transform2D(-0.03, Vector2.ONE * size, 0.0, middle), Color(lead, left))
	var half := maxf(float(word.wide) * 0.5 * high, 50.0 * high / 98.0)
	if _ring > 0:
		_stamp_mark("ring", RING - _ring, place * Transform2D(-0.05, Vector2(half + 24.0, high * 0.94), 0.0, middle + Vector2(0, 2)), Color(lit.call(WARM), clampf(_ring / 12.0, 0.0, 1.0) * left))
	if over != "":
		_stamp_mark("cross" if over == "hurt" else "under", _ended, place * Transform2D(0.0, Vector2(half + 14.0, high * 0.94), 0.0, middle), Color(lit.call(CHALK if over == "hurt" else WARM), left))
	for i in t.x if _row > 0.0 else 0:
		var p := _stroke_at(i)
		var part := clampf((_since + 1.0) / DRAWN, 0.0, 1.0) if i == t.x - 1 else 1.0
		WldInk.stamp(self, _strokes[i % 5], place * Transform2D(0.0, Vector2(31.0, 31.0 * part) if i % 5 < 4 else Vector2.ONE * 31.0, 0.0, p - Vector2(0, 31.0 * (1.0 - part) if i % 5 < 4 else 0.0)), WldInk.veiled(lead, left * _row) if _row < 1.0 else Color(lead, left))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _stamp_mark(what: String, age: int, place: Transform2D, c: Color) -> void:
	WldInk.stamp(self, _marks["%s%d" % [what, clampi(age, 0, 5)]], place, c)
