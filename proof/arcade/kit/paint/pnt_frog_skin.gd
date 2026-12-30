class_name PntFrogSkin
extends PntSkin
## Remi over a hero or anybody else:  PntSkin.wear(hero, "res://art/remi")  gives this skin by itself when the figure is a frog. All words of PntSkin are true here too.
##   skin.mood = "frightened"          his faces: PntFrogBody.MOODS

signal slapped(side: String, at: Vector2)       # a foot comes down in his run: "l" or "r", px of the world. For a painted puff

const HIS_NEAR: float = 2.6                    # body heights: a foe so near makes him take his guard
const HIS_WATCH: int = 45                      # steps he keeps it when the foe is gone
const HIS_CIRCLE: Vector2 = Vector2(0.98, 0.095)           # the circle that his compass draws on the ground, half its width and height, body heights
const HIS_BEGINS: float = 0.30                 # the part of a swing after which its line is drawn
const HIS_FINE: int = 8                        # places of the point from one step to the next
const HIS_CLEAN: int = 12                      # how often the way of the point is evened out
const HIS_BROAD: Array[float] = [0.20, 0.30, 0.34, 0.46]           # the width of the line of a blow, for each weight, body heights
const HIS_LOW: Array[String] = ["undertow"]    # a blow whose line goes along the floor
const HIS_FLOOR: Vector3 = Vector3(0.075, 0.030, 1.10)         # how high over it, how much lower for each body height nearer to us, and how broad against the other lines
const HIS_FAR_SIDE: float = -0.35              # what lies further away from us goes behind him
const HIS_THRUST: float = 0.075                # half the width of the lines of a thrust
const HIS_SHORT: float = 0.07                  # so far before the eraser they end
const HIS_LAST: float = 0.25                   # of his health: below it he is weary
const HIS_FLASH: float = 0.22
const HIS_WHEEL: int = 13                      # steps of the wheel that are drawn
const HIS_ROTOR: Vector3 = Vector3(300.0, 0.86, 0.150)          # degrees, half the width and the breadth of the ring over his head
const HIS_TRAIL: float = 165.0                 # degrees of the circle that are fresh


## His compass draws its own circle; the bands of wind of the others are not his.
class NoStorm extends PntStorm:
	func step(_spins: bool, _high: float, _way: float) -> void:
		pass


func _dress() -> void:
	storm = NoStorm.new()
	add_child(storm)
	under = PntFrogStroke.new()
	add_child(under)
	body = PntFrogBody.new()
	body.fine = true
	body.dress(fig, tall)
	add_child(body)
	over = PntFrogStroke.new()
	add_child(over)
	moves = PntFrogMoves.new(fig)
	take = Take.new()
	_feet_hold = Feet.new()
	(_feet_hold as Feet).m = moves as PntFrogMoves
	(moves as PntFrogMoves).solve = body.solve as PntFrogSolve
	_second = PntFrogSolve.new(fig)
	pictures = PntPictures.of(fig.folder, tall)
	if pictures != null:
		add_child(pictures)
	for item: CanvasItem in [self] + find_children("*", "CanvasItem", true, false):
		_paints.append([item, item.material])
	strides = {"run": moves.stride() * tall, "walk": PntMoves.WALK_STRIDE * tall, "walk_f": PntMoves.WALK_STRIDE * tall}
	var c: Array = fig.marks.blade.colours
	for s: PntSmear in [under, over]:
		s.colours = [Color(c[0]), Color(c[1]), Color(c[2])]


var _left_at: float = 0.0


func show_state(state: Dictionary) -> void:
	if _on_floor():
		_left_at = _who.position.y
	var m := moves as PntFrogMoves
	_steady()
	m.risen = maxf(_left_at - _who.position.y, 0.0) / tall
	if ActStep.running():
		var here := _who.position / tall
		m.went = (here.x - _was_at.x) * float(state.get("facing", 1)) if absf(here.x - _was_at.x) < 0.5 else 0.0
		m.high = -here.y
		_was_at = here
		if _who is ActBody and m.run.brake < 0:       # where he runs on over his place there has to be floor and no wall
			var reach := int(PntFrogRun.RUNS_ON * tall + 0.12 * tall)
			m.run.room = 0.0 if (_who as ActBody).wall_near((_who as ActBody).facing, reach) or not (_who as ActBody).ground_ahead((_who as ActBody).facing, reach) else 1.0
		if _on_floor() and _foe_near():
			m.wary = maxi(m.wary, HIS_WATCH)
	if _who is ActHero and ActStep.running():      # low on health he hangs on his pencil
		var h := _who as ActHero
		m.weary = move_toward(m.weary, 1.0 if h.hp > 0 and float(h.hp) < HIS_LAST * h.feel.max_hp and m.wary == 0 else 0.0, 0.03)
	if ActStep.running() and m.solve != null:
		m.solve.rises = lerpf(m.solve.rises, _slope() * float(state.get("facing", 1)), 0.4)
	m.talks = _talks
	super(state)
	body.blinks = m.awake == 0
	body.gaze = Vector2(cos(TAU * m.giddy / 26.0), sin(TAU * m.giddy / 26.0)) * 0.9 * smoothstep(0.0, 14.0, m.giddy) if m.giddy > 0 else Vector2.ZERO
	if ActStep.running() and m.clip in ["run", "idle"] and m.run.landed != "":
		slapped.emit(m.run.landed, look_points().get("foot_" + m.run.landed, _feet()))
	elif ActStep.running() and m.run.skids and m.run.brake % 3 == 0:
		slapped.emit("l", look_points().get("foot_l", _feet()))


var _was_at: Vector2 = Vector2.INF


## How the ground rises to the right here, px for one px; nothing in the air, at an edge or on steps.
func _slope() -> float:
	if not _on_floor():
		return 0.0
	var y: Array[float] = []
	for side in [-1, 1]:
		var x := int(_who.position.x + side * HIS_FEELS * tall)
		var from := int(_who.position.y - HIS_FEELS * tall)
		var n := 0
		while n < int(HIS_FEELS * 2.0 * tall) and not ActWorld.solid(Rect2i(x, from + n, 1, 3)):
			n += 3
		if n == 0 or n >= int(HIS_FEELS * 2.0 * tall):
			return 0.0
		y.append(float(from + n))
	var up := (y[0] - y[1]) / (2.0 * HIS_FEELS * tall)
	return up if absf(y[0] + y[1] - 2.0 * _who.position.y) < 0.10 * tall else 0.0


const HIS_FEELS: float = 0.25               # body heights to each side


## A body that stands with exactly half a pixel left over is rounded up in one step and down in the next (ActBody.move), and the camera goes with it. A hair less, and it stands.
func _steady() -> void:
	if _who is ActBody and (_who as ActBody).vel.x == 0.0:
		(_who as ActBody).rest.x = clampf((_who as ActBody).rest.x, -0.49, 0.49)


## A foe who lives is near enough that he takes his guard.
func _foe_near() -> bool:
	for b in ActBox.all:
		if b.team != ActBox.HERO and b.team != ActBox.NEUTRAL and is_instance_valid(b.body) and b.body != _who and b.body.position.distance_to(_who.position) < tall * HIS_NEAR:
			return true
	return false


## His run and his brake keep his feet where they stand by themselves (PntFrogRun).
class Feet extends PntFeet:
	var m: PntFrogMoves = null

	## Where a foot really stands is where his next move begins.
	func hold(p: PackedFloat32Array, feet: Vector2, facing: float, stands: bool, running: bool) -> void:
		super(p, feet, facing, stands, running)
		if m != null and stands:
			for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
				for k in 4:
					m.now[i + k] = p[i + k]

	func start(_p: PackedFloat32Array, _feet: Vector2, _facing: float, _running: bool) -> void:
		_at.fill(Vector2.INF)
		_t.fill(0)


## A blow gives his soft body speed, not another place: he is bent as far three pictures later, and nothing of him jumps in the picture of the blow.
class Take extends PntTake:
	const GIVES: float = 0.46              # of the whole way in the first step

	func hit(way: float, high_: float, up: float, weight: int) -> void:
		var k := HARD[clampi(weight, 0, 4)]
		high = clampf(high_, 0.0, 1.0)
		way = signf(way) if absf(way) > 0.05 else -1.0
		_speed = way * k * GIVES / KEEP
		_sink_speed = 0.030 * k * up
		_head_speed -= way * k * 0.10


## The end that strikes, bent as it is: [inner end, end] in px of this node, and how near it is.
func _blade_of(s: PntSolve) -> Array:
	var m: Dictionary = fig.marks.blade
	var w: int = fig.id.weapon
	var from: float = m.from
	var to := (s as PntFrogSolve).point()
	if moves.blow in PntFrogBlow.ERASER:
		from = fig.weapon_ends().x + 0.30
		to = s.spot[w] + s.turn[w] * Vector3(0, fig.weapon_ends().x * s.size[w], 0)
	var base := s.spot[w] + s.turn[w] * Vector3(0, from * s.size[w], 0)
	var k := Vector2(tall * body.facing, tall)
	return [PntSolve.seen(base) * k, PntSolve.seen(to) * k, (base.z + to.z) * 0.5]


## A blow that meets him lights him up only a little: he answers with his body, he never goes white.
func _flash_now(lit: bool) -> float:
	return super(lit) * HIS_FLASH


const HIS_QUICK: Array[String] = ["round", "pencil_wheel", "wing_1", "wing_2", "wing_3", "stone"]        # in the air he is away at once: what he drew goes twice as fast


func _smears(_how: Dictionary) -> void:
	var m := moves as PntFrogMoves
	if ActStep.running():
		var by := _stood - _who.position - position
		_stood = _who.position + position
		for on: PntSmear in [over, under]:
			for one in on.strokes:
				if _mine.has(on) and is_same(_mine[on], one):
					continue
				if one.get("quick", false):
					one.age += 1
				if m.blow == "cross" and m._phase == "active":            # both lines stand until the X is whole
					one.age = 0
				if by != Vector2.ZERO and by.length() < tall:              # a line that is drawn stays where it is, and he goes on
					one["off"] = (one.get("off", Vector2.ZERO) as Vector2) + by
	if m.blow == "whirligig":
		_rotor(m)
		return
	if m.blow == "stone" and m._phase == "active":
		if _trail_of != "stone":
			_trail.clear()
			_mine.clear()
			_trail_of = "stone"
		_drops(m)
		return
	if m.ring < 0.0:
		if m.smear <= 0.0 or m.blow != _trail_of or _trail.size() > 1 and m.smear < _trail_at:
			_trail.clear()
			_mine.clear()
		_trail_of = m.blow
		_trail_at = m.smear
		if m.smear > 0.0:
			if m.blow == "round" and m._phase == "recovery":
				_mine.clear()                             # the circle is closed: from here on the pencil only goes home
			elif m.blow in PntFrogBlow.ERASER:
				if m.smear > HIS_BEGINS:                  # the first bit of a line would stand there alone
					_thrust(m)
			elif PntFrogBlow.has(m.blow) or m.blow in ["round", "pencil_wheel"]:
				_line(m)
		return
	_trail.clear()
	# the compass draws: a circle on the ground, and a ribbon of colour after his feet
	var ground := []
	var air := []
	var feet := (body.solve.place("toes_l") + body.solve.place("toes_r")) * 0.5
	var far := Vector2(feet.x, feet.z).length()
	var round_ := rad_to_deg(atan2(-feet.z, feet.x))
	var long := minf(HIS_TRAIL, m.ring + 20.0)
	for i in 25:
		var a := deg_to_rad(round_ - long * (1.0 - i / 24.0))
		var z := -sin(a) * 0.6
		var on := Vector2(cos(a) * HIS_CIRCLE.x * body.facing, -sin(a) * HIS_CIRCLE.y - 0.012) * tall
		ground.append([on, on, z])
		air.append([Vector2.ZERO, PntSolve.seen(Vector3(cos(a) * far, feet.y - 0.03, -sin(a) * far)) * Vector2(tall * body.facing, tall), -sin(a) * far])
	_line_round(ground, 0.13 * tall, false)
	_line_round(air, 0.150 * tall, true)


var _trail: Array[Dictionary] = []            # of this blow, step by step: near hand and point of the pencil, as they really were, px of the world
var _trail_of: String = ""
var _stood: Vector2 = Vector2.ZERO            # where he was a step ago
var _trail_at: float = 0.0
var _mine: Dictionary = {}                     # the band that is being drawn: before him and behind him


## The line of a blow: one single band after the point of the pencil. Where it was between two steps comes out of its angle, not out of a straight line; the band is thin at its old
## end, broad in the middle and ends at the point itself.
func _line(m: PntFrogMoves) -> void:
	var s := body.solve as PntFrogSolve
	var tip := s.point()
	var k := Vector2(tall * body.facing, tall)
	_trail.append({"hand": PntSolve.seen(s.held) * k + _who.position + position, "tip": PntSolve.seen(tip) * k + _who.position + position, "z": tip.z})
	if _trail.size() < 2:
		return
	if m.blow in PntFrogAir.MINE and _trail.size() > HIS_WHEEL:          # a whole circle, never more: its old end goes as the new one comes
		_trail.pop_front()
	var way: Array[Vector3] = []                  # x, y, how near
	for i in _trail.size() - 1:
		var a := _trail[i]
		var b := _trail[i + 1]
		var from: Vector2 = a.tip - a.hand
		var to: Vector2 = b.tip - b.hand
		var turns := angle_difference(from.angle(), to.angle())
		var flat := minf(from.length(), to.length()) < 0.45 * maxf(from.length(), to.length()) or absf(turns) > 1.9        # it goes past us: there it is no turn in the picture
		for j in HIS_FINE + (1 if i == _trail.size() - 2 else 0):
			var u := j / float(HIS_FINE)
			var hand := (a.hand as Vector2).lerp(b.hand, u)
			var at := (a.tip as Vector2).lerp(b.tip, u) if flat else hand + Vector2.from_angle(from.angle() + turns * u) * lerpf(from.length(), to.length(), u)
			at -= _who.position + position
			way.append(Vector3(at.x, at.y, lerpf(a.z, b.z, u)))
	var low := m.blow in HIS_LOW
	if low:                                       # along the floor, and only its new end comes up to the point
		for i in way.size():
			var floor_ := (-HIS_FLOOR.x + way[i].z * HIS_FLOOR.y) * tall
			way[i].y = lerpf(floor_, way[i].y, 0.6 * smoothstep(0.75, 1.0, i / (way.size() - 1.0)))
		if ActStep.running() and m.smear >= 1.0 and _trail.size() % 2 == 0:       # dust flies up where it ends
			slapped.emit("r", Vector2(lerpf(_trail[-1].hand.x, _trail[-1].tip.x, 0.75), _feet().y))
	for pass_ in HIS_CLEAN:                       # a hand that draws makes no corners; both ends stay where they are
		var was := way.duplicate()
		for i in range(1, way.size() - 1):
			way[i] = (was[i - 1] + was[i] * 2.0 + was[i + 1]) * 0.25
	if not low:                                   # a pencil draws on the earth, not in it
		for i in way.size():
			way[i].y -= _in_earth(Vector2(way[i].x, way[i].y))
	var weight := maxi((_who.get("attack") as ActAttack).weight, 1) if _who.get("attack") is ActAttack else 2
	var wide: float = HIS_BROAD[clampi(weight, 1, 4) - 1] * tall
	if low:
		wide *= HIS_FLOOR.z
	var mid: Vector2 = _trail[-1].hand - _who.position - position
	var n := way.size()
	var side := 0.0                               # on which side of the way his hands are
	var outs: Array[Vector2] = []
	for i in n:
		var d := way[mini(i + 1, n - 1)] - way[maxi(i - 1, 0)]
		var out := Vector2(d.x, d.y).orthogonal().normalized()
		if out == Vector2.ZERO and i > 0:
			out = outs[i - 1]
		outs.append(out)
		side += out.dot(mid - Vector2(way[i].x, way[i].y))
	for on: PntSmear in [over, under]:
		var part: Array = []
		var first := n
		var last := 0
		for i in n:
			if way[i].z > HIS_FAR_SIDE - 0.05 if on == over else way[i].z <= HIS_FAR_SIDE:
				var u := i / float(n - 1)
				var b := wide * smoothstep(-0.02, 0.55, u) * lerpf(1.0, 0.72, smoothstep(0.7, 1.0, u))
				var edge := Vector2(way[i].x, way[i].y)
				var inner := edge + outs[i] * signf(side) * b
				part.append([inner if low else inner - Vector2(0, _in_earth(inner)), edge])
				first = mini(first, i)
				last = i
		if _mine.has(on):                           # one band that grows, also when the world stood still for a moment
			on.strokes.erase(_mine[on])
			_mine.erase(on)
		if part.size() < 2:
			on._show()
			continue
		on.stroke(part, wide, 0.25 if on == under else 0.0, 0, false, maxi(weight, 2), INF, Vector2(first, last) / float(n - 1))
		if on.strokes.is_empty():
			continue
		_mine[on] = on.strokes[0]
		on.strokes[0]["quick"] = m.blow in HIS_QUICK


## Full stop: one straight broad line from where the end of the pencil was when he let himself fall, down to the point, behind him and the shaft.
func _drops(m: PntFrogMoves) -> void:
	var at := PntSolve.seen((body.solve as PntFrogSolve).point()) * Vector2(tall * body.facing, tall)
	_trail.append({"tip": at + _who.position + position})
	var from: Vector2 = _trail[0].tip - _who.position - position
	from.y -= 0.95 * tall
	if _trail.size() < 2:
		return
	var side := (at - from).orthogonal().normalized() * tall
	var part: Array = []
	for i in 13:
		var u := i / 12.0
		var mid := from.lerp(at, u) + side * 0.012 * sin(u * 9.0)
		var b := 0.13 * smoothstep(-0.02, 0.6, u)
		part.append([mid + side * b, mid - side * b])
	if _mine.has(under):
		under.strokes.erase(_mine[under])
	under.stroke(part, 0.26 * tall, 0.0, 0, false, 3)
	if not under.strokes.is_empty():
		_mine[under] = under.strokes[0]
		under.strokes[0]["quick"] = true


const HIS_BLINK: float = 1.0               # he never gets thin while he cannot be hurt
## The flat ring that the rotor draws over his head: half of it before him, half behind.
func _rotor(m: PntFrogMoves) -> void:
	_trail.clear()
	var s := body.solve as PntFrogSolve
	if m.smear <= 0.0 or s.hub == Vector3.INF:
		return
	var long := minf(HIS_ROTOR.x, m.air.speed * 6.0)
	var ring_ := []
	for i in 29:
		var a := deg_to_rad(m.air.turned - long * (1.0 - i / 28.0))
		var at := s.hub + Vector3(cos(a), 0.0, -sin(a)) * HIS_ROTOR.y
		ring_.append([Vector2.ZERO, PntSolve.seen(at) * Vector2(tall * body.facing, tall), at.z])
	_line_round(ring_, HIS_ROTOR.z * tall, false)


## The eraser goes straight ahead: a few lines behind the pencil, broader than it, and they end before the eraser, so they never lie on it.
func _thrust(m: PntFrogMoves) -> void:
	var way := _path(maxf(m.smear - 0.72, 0.0), 5)
	var from: Vector2 = way[0][0]
	var to: Vector2 = way[-1][1]
	var d := (to - from).normalized()
	to -= d * HIS_SHORT * tall
	if (to - from).dot(d) > 0.2 * tall:
		var wide := HIS_THRUST * tall
		var o := d.orthogonal() * wide
		var part := []
		for i in 9:
			var at := from.lerp(to, i / 8.0)
			part.append([at - o, at + o])
		under.stroke(part, wide, 0.0, 0, true, 2, -1.0)


## A stroke that goes round him: what lies behind is drawn under him.
## So many px a point of his line lies in the ground; nothing where a wall goes on above it.
func _in_earth(at: Vector2) -> int:
	if at.y < _feet().y - _who.position.y - position.y - 0.3 * tall:
		return 0
	var there := Vector2i(_who.position + position + at)
	var high := roundi(tall * 0.6)
	var up := high
	while up >= 0 and not ActWorld.fixed(Rect2i(there - Vector2i(0, up), Vector2i(1, 8))):      # down from above, so a thin floor counts too
		up -= 8
	if up < 0 or up == high:
		return 0
	up += 8
	while up > 0 and not ActWorld.fixed(Rect2i(there - Vector2i(0, up), Vector2i.ONE)):
		up -= 1
	return up + 2


func _line_round(way: Array, wide: float, second: bool) -> void:
	var n := way.size()
	for on: PntSmear in [over, under]:
		var part: Array = []
		var first := n
		var last := 0
		for i in n:
			var near: float = way[i][2]
			if near >= -0.03 and not second if on == over else near <= 0.03 or second:       # the ribbon goes behind him all the way, else it would cross his face
				var b: float = wide * (0.25 + 0.75 * smoothstep(0.0, 0.6, i / float(n - 1))) * (1.0 + 0.4 * clampf(near, -0.7, 1.0))
				part.append([way[i][1] - Vector2(0, b * 0.8), way[i][1] + Vector2(0, b * 0.2)])
				first = mini(first, i)
				last = i
		on.stroke(part, wide, 0.4 if on == under else 0.0, 0, false, 3 if second else 2, INF, Vector2(first, last) / float(n - 1))


func look_points() -> Dictionary:
	var out := super()
	var there := {"hand": "hand_r", "hand_far": "hand_l", "foot_l": "toes_l", "foot_r": "toes_r", "knee_l": "shin_l", "knee_r": "shin_r"}
	for word: String in there:
		out[word] = out.feet + PntSolve.seen(body.solve.place(there[word])) * tall * Vector2(body.facing, 1)
	return out


## While he can't be hurt a soft edge of light swells and sinks round him, and he stays all there: the kit's blinking would tear holes into his moves.
func _beside() -> void:
	super._beside()
	for on: PntSmear in [over, under]:
		for i in on.strokes.size():
			(on._nodes[i] as Node2D).position = on.strokes[i].get("off", Vector2.ZERO)
	var safe: int = (_who as ActHero).hurt.safe if _who is ActHero else 0
	_edge_lit = move_toward(_edge_lit, float(safe > 0) * (0.62 + 0.38 * cos(safe * 0.36)), 0.12)
	if body._show != null:
		body._show.set_shader_parameter("rim_power", 0.6 + 0.4 * _edge_lit)
		body._show.set_shader_parameter("rim_wide", 3.0 + 4.0 * _edge_lit)
		body._show.set_shader_parameter("key_edge", 0.32 + 0.45 * _edge_lit)
	if safe > 0 and _who.modulate.a > 0.0 and _who.modulate.a < HIS_BLINK:
		modulate.a = HIS_BLINK / _who.modulate.a


var _edge_lit: float = 0.0
