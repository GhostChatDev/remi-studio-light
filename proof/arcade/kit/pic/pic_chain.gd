class_name PicChain
extends RefCounted
## Hair, a scarf or a coat of a painted hero: one chain of points in the world, by the rules of DrwCloth. His run, a turn, a jump and a blow
## pull it along by themselves, because its root really goes there. It never swings over his face, and what is broad does not fold like a rope.
##   var chain := PicChain.new(shape, "scarf")
##   s.cloth.scarf = chain.step(s, feet, facing)         once in every step: px from the feet, looking right
##   PicChain.hang(shape, stances, move)                 the same for all steps of a move, for a baked sheet

const AIR: float = 0.6                 # of the wind of a pose: a part of the air he makes himself, by really moving
const ROUNDS: int = 5                  # of a loop, before it is written down

var body: DrwBody
var data: Dictionary
var wave: float = TAU / 13.0
var _broad: float                      # how broad it is for its length, 0 to 1
var _at := PackedVector2Array()        # in the world, x times facing
var _old := PackedVector2Array()
var _light := PackedFloat32Array()     # how easily each point is moved
var _root: Vector2
var _facing: int = 1
var _clock: int = 0


func _init(shape: PicShape, name: String) -> void:
	body = shape.body
	data = body.data.cloth[name]
	var p: PicPack.Piece = shape.pack.pieces[name]
	_broad = clampf(minf(p.image.get_width(), p.image.get_height()) / p.from.distance_to(p.to), 0.0, 1.0)
	for i in int(data.pieces) + 1:
		_light.append(0.0 if i == 0 else (1.0 / float(data.get("weight", 1.0)) if i == int(data.pieces) else 1.0))


func step(s: Dictionary, feet: Vector2, facing: int) -> PackedVector2Array:
	var size := body.tall() / 72.0
	var piece: float = float(data.long) / int(data.pieces)
	var here := Vector2(feet.x * facing, feet.y)
	var to := here + DrwCloth.root(body, data, s)
	var out := DrwCloth._out(body, data, s)
	if not _at.is_empty() and facing != _facing:               # he turned: it stays where it is, and he looks the other way
		_at = Transform2D(PI, Vector2(1, -1), 0.0, Vector2.ZERO) * _at
		_old = Transform2D(PI, Vector2(1, -1), 0.0, Vector2.ZERO) * _old
		_root.x *= -1.0
	if _at.is_empty() or to.distance_to(_root) > body.tall() * 0.7:
		_hang(to, out, piece)                                  # new, or he was put somewhere else
	_facing = facing
	_clock += 1
	var wind: Vector2 = s.wind * size * AIR
	for half in 2:
		_at[0] = _root.lerp(to, 0.5 + 0.5 * half)
		_old[0] = _at[0]
		for i in range(1, _at.size()):
			var speed := _at[i] - _old[i]
			var pull := (Vector2(0, DrwCloth.GRAVITY * size) + (wind * 0.5 - speed) * DrwCloth.DRAG * _light[i] * 2.0) * 0.5
			pull += (wind - speed * 2.0).orthogonal() * DrwCloth.RIPPLE * sin(wave * (_clock + half * 0.5) - i * 1.5) * _light[i]
			_old[i] = _at[i]
			_at[i] += (speed * DrwCloth.KEEP + pull * 0.5).limit_length(piece * 1.5)
		DrwCloth._hold(_at, piece, _light, out, data.get("stiff", 0.12))
		_tame(piece, PI * 0.5 + deg_to_rad(s.lean * 0.5))
		if not s.air:
			for i in range(1, _at.size()):
				_at[i].y = minf(_at[i].y, here.y - 1.5)
	_root = to
	return DrwCloth._laid(Transform2D(0.0, -here) * _at, piece, not s.air)


## Every link stays in its range, from a little in front of him over hanging down to up behind him, and bends only so far from the one before.
func _tame(piece: float, down: float) -> void:
	var front := lerpf(0.55, 0.12, _broad)
	var back: float = data.get("back", lerpf(2.35, 1.35, _broad))
	var most := lerpf(0.75, 0.15, _broad)
	var before := 0.0
	for i in range(1, _at.size()):
		var turn := wrapf((_at[i] - _at[i - 1]).angle() - down, -PI + 0.9, PI + 0.9)
		var held := clampf(turn, -front - 0.12 * i, back)
		held = clampf(held, before - most, before + most) if i > 1 else held
		before = held
		if held != turn:
			var place := _at[i - 1] + Vector2.from_angle(down + held) * piece
			_old[i] += (place - _at[i]) * 0.8
			_at[i] = place


func _hang(root: Vector2, out: Vector2, piece: float) -> void:
	_at.resize(_light.size())
	for i in _at.size():
		_at[i] = root + (out + Vector2(0, 1)).normalized() * piece * i
	_old = _at.duplicate()
	_root = root


## Hangs all his cloth into the stances of a move, one for each step.
static func hang(shape: PicShape, stances: Array[Dictionary], move: DrwMove) -> void:
	var n := stances.size()
	var leg := shape.body.leg_px()
	for id: String in shape.body.data.cloth:
		var chain := PicChain.new(shape, id)
		if move.round_:
			chain.wave = TAU * maxi(roundi(n / 13.0), 1) / n
		var x := 0.0
		for k in range(-n * (ROUNDS - 1) if move.round_ else -40, n):
			var s := stances[posmod(k, n)] if move.round_ else stances[maxi(k, 0)]
			x += move.stride * leg / n if move.round_ else (move.gone(k) - move.gone(k - 1)) * leg
			if k < 0 and not move.round_:
				s = s.merged({"wind": move.blown / AIR}, true)          # the air before it begins
			var line := chain.step(s, Vector2(x, 0), 1)
			if k >= 0:
				s.cloth[id] = line
