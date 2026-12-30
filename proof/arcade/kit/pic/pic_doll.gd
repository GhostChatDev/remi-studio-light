class_name PicDoll
extends Node2D
## A painted hero, live: his pieces are bent into the pose of every step, so he moves as smoothly as the game runs. Origin: between his feet.
##   var doll := PicDoll.make(PicPack.open("res://art/hero"), 300.0)        300 px tall
##   doll.show_state({"clip": "run", "phase": "loop", "t": 0.3, "facing": 1})      once in every step; an ActHero does it (PicSkin.wear)
##   doll.light(Color("#ffe9d0"), Color("#7fd0ff"), Vector2(0.8, -0.6))     the light of the room: its colour, the rim, where the rim comes from
##   doll.gaze(foe_head)                                                    his face looks there, Vector2.INF: ahead
## From one clip to the next he goes over in a few steps, never at the contact of a blow: that pose is there at once and stands still.
## On a screen faster than 60 pictures a second he also has the places between two steps.

const BLEND: int = 4                   # steps to go over into another clip
const QUICK: Dictionary = {"hurt": 0, "ko": 0, "jump": 1, "land": 2, "land_hard": 1, "sword_final": 4}
const SMEAR: float = 34.0              # degrees a step from which the weapon leaves its way behind it, for that step
const SHARP: float = 1.5               # px of a piece for each px on the screen; more for a camera that comes close
const FACE: float = 24.0               # degrees he turns his head for somebody

## What he is painted on. It knows its shape for after-images (FxGhosts).
class Paper extends Node2D:
	var doll: PicDoll

	func _draw() -> void:
		doll._paint(self)

	## The shape as it is now, feet at 0, 0.
	func look_ghost(on: CanvasItem, colour: Color) -> void:
		doll._shadow(on, colour)


var pack: PicPack
var shape: PicShape
var tall: float
var moves: Dictionary = DrwMoves.ALL
var poses: Dictionary = DrwMoves.POSES
var body := Paper.new()                # all of him
var over := Paper.new()               # near arm and weapon once more, when something hangs between the two
var strides: Dictionary = {}           # clip -> px in one round; clip -> {phase: steps}: what an ActBody asks its skin
var steps: Dictionary = {}
var shown: Dictionary = {}             # the last state
var now: Dictionary = {}               # the stance of this step
var _last: Dictionary = {}
var _moves: Dictionary = {}            # clip -> DrwMove
var _from: Dictionary = {}             # the pose he comes from
var _left: int = 0                     # steps until it is gone
var _of: int = 1
var _chains: Dictionary = {}
var _layers: Array[PicShape.Layer] = []
var _before: Dictionary = {}           # mesh -> its points one step before
var _streak: Array[PicShape.Layer] = []
var _textures: Dictionary = {}         # piece -> Texture2D in the size he is shown in
var _rim: Color = Color(1, 1, 1, 0)
var _rim_from: Vector2 = Vector2(-0.6, -0.8)
var _rim_px: float = 3.0
var _target: Vector2 = Vector2.INF
var _step: int = -1                    # the physics step of the last picture
var _paper := ShaderMaterial.new()


static func make(from: PicPack, how_tall: float) -> PicDoll:
	return PicDoll.new()._dress(from, how_tall)


func _dress(from: PicPack, how_tall: float) -> PicDoll:
	pack = from
	tall = how_tall
	shape = PicShape.make(pack, tall)
	var k := pack.scale_for(tall) * SHARP
	for piece: PicPack.Piece in shape.pictures:
		var image: Image = shape.pictures[piece].duplicate()
		if k < 0.9:
			image.resize(maxi(roundi(image.get_width() * k), 2), maxi(roundi(image.get_height() * k), 2), Image.INTERPOLATE_LANCZOS)
			image.fix_alpha_edges()
		_textures[piece] = ImageTexture.create_from_image(image)
	for id: String in shape.body.data.cloth:
		_chains[id] = PicChain.new(shape, id)
	for clip: String in moves:
		steps[clip] = moves[clip].phases
		if float(moves[clip].get("stride", 0.0)) > 0.0:
			strides[clip] = float(moves[clip].stride) * shape.body.leg_px()
	_paper.shader = preload("pic_light.gdshader")
	for n: Paper in [body, over]:
		n.doll = self
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		n.material = _paper
		add_child(n)
	return self


func has_clip(clip: String) -> bool:
	return moves.has(clip)


## The light of the room. `rim` with alpha 0: none. `from`: where the rim light comes from, in the world. `px`: how broad it is for 300 px of hero.
func light(tint: Color = Color.WHITE, rim: Color = Color(1, 1, 1, 0), from: Vector2 = Vector2(-0.6, -0.8), px: float = 3.0, air: Color = Color(0, 0, 0, 0)) -> void:
	_paper.set_shader_parameter("tint", tint)
	_paper.set_shader_parameter("air", air)
	_rim = rim
	_rim_from = from.normalized()
	_rim_px = px * tall / 300.0
	body.queue_redraw()
	over.queue_redraw()


## His face turns to this place in the world, as far as a neck can.
func gaze(at: Vector2 = Vector2.INF) -> void:
	_target = at


# --- the step ---------------------------------------------------------------------------------------------------------------------

## Called once in every step, by the actor.
func show_state(state: Dictionary) -> void:
	var clip: String = state.clip if moves.has(state.clip) else moves.keys()[0]
	var move := _move(clip)
	var step := step_of(move, state.phase, state.t)
	var hits := is_equal_approx(step, move.contact)
	var turned: bool = not shown.is_empty() and shown.facing != state.facing
	var again := Engine.get_physics_frames() == _step and not now.is_empty()
	if not shown.is_empty() and shown.clip != state.clip and not again:
		_of = QUICK.get(clip, mini(int(move.contact), 3) if move.contact > 0.0 else BLEND)
		_left = 0 if turned else _of
		_from = now.pose
	if move.contact >= 0.0 and step >= move.contact:
		_left = 0
	shown = state
	_look()
	shape.lamp = PicShape.LAMP * Vector2(state.facing, 1)
	if not again:
		_last = now if not turned else {}
		_before = {}
		for l in _layers if not turned and _step == Engine.get_physics_frames() - 1 else []:
			_before[l.mesh] = l.points
	var s := shape.stance(move, step, _last, [_from, smoothstep(0.0, 1.0, float(_left) / (_of + 1))] if _left > 0 else [])
	_left -= int(not again and _left > 0)
	var feet := _feet()
	for id: String in _chains:
		s.cloth[id] = _chains[id].step(s, feet, state.facing) if not again else now.cloth[id]
	now = s
	_step = Engine.get_physics_frames()
	_layers = shape.lay(s)
	_streak = []
	if not hits and not _last.is_empty():
		_streak = _smear(s)
	for n: Node2D in [body, over]:
		n.scale.x = state.facing
		n.queue_redraw()


## Which step of a move the rules mean with a phase and a place in it (DrwMove.place the other way round).
static func step_of(move: DrwMove, phase: String, t: float) -> float:
	var start := 0
	var last := 0
	for id: String in move.phases:
		var n: int = move.phases[id]
		if id == phase:
			if move.whole:
				return start + t * (n - 1)
			match phase:
				"loop": return t * n
				"startup": return start + maxf(t * n - 0.5, 0.0)
				"active": return start + (t * (n - 1) if move.contact >= 0.0 else maxf(t * n - 1.0, 0.0))
			return start + maxf(t * n - 1.0, 0.0)
		last = start
		start += n
	return last if phase != "recovery" else start - 1.0


func _move(clip: String) -> DrwMove:
	if not _moves.has(clip):
		_moves[clip] = DrwMove.make(moves[clip], poses, moves)
	return _moves[clip]


func _feet() -> Vector2:
	return global_position


func _look() -> void:
	var turn := 0.0
	if _target != Vector2.INF and not now.is_empty():
		var way: Vector2 = (_target - _feet()) * Vector2(shown.facing, 1) - now.head
		if way.x > tall * 0.2:
			turn = clampf(rad_to_deg(way.angle()), -FACE, FACE)
	shape.gaze = lerpf(shape.gaze, turn, 0.15)


## In a fast swing the weapon is seen twice more behind itself, ever fainter: near enough to hang together with it.
func _smear(s: Dictionary) -> Array[PicShape.Layer]:
	var out: Array[PicShape.Layer] = []
	var turned: float = s.blade - _last.blade
	if absf(turned) < SMEAR or absf(turned) > 200.0:
		return out
	for m in shape.meshes:
		if m.kind == "weapon":
			for i in [2, 3]:
				var was := s.merged({"hand_n": (_last.hand_n as Vector2).lerp(s.hand_n, i * 0.25), "blade": s.blade - turned * (1.0 - i * 0.25)}, true)
				var l := shape.bend(m, was)
				for c in l.colours.size():
					l.colours[c].a = 0.08 + 0.07 * i
				if not s.floor or shape.ground.lowest(was) < 0.0:             # none in the floor
					out.append(l)
	return out


# --- drawing ----------------------------------------------------------------------------------------------------------------------

func _process(_delta: float) -> void:
	if not _before.is_empty() and _fast_screen():
		body.queue_redraw()
		over.queue_redraw()


static func _fast_screen() -> bool:
	return DisplayServer.screen_get_refresh_rate() > Engine.physics_ticks_per_second * 1.15


func _paint(n: Node2D) -> void:
	if shown.is_empty() or n == over and over.get_index() == body.get_index() + 1:
		return                                                        # nothing to show yet; or nothing hangs between the two: once is enough
	var part := 1.0
	if _fast_screen() and _step == Engine.get_physics_frames():
		part = Engine.get_physics_interpolation_fraction()
	var all: Array[PicShape.Layer] = []
	var places: Array[PackedVector2Array] = []
	var head := PicShape.head_of(_layers)
	for i in _layers.size():
		if n == body or i > head and _layers[i].mesh.part in PicShape.OVER:
			all.append(_layers[i])
			places.append(between(_before.get(_layers[i].mesh, _layers[i].points), _layers[i].points, part) if part < 1.0 else _layers[i].points)
	var item := n.get_canvas_item()
	if _rim.a > 0.0 and n == body:
		RenderingServer.canvas_item_add_set_transform(item, Transform2D(0.0, _rim_from * Vector2(shown.facing, 1) * _rim_px))
		for i in all.size():
			_mesh(item, all[i].mesh, places[i], _flat(all[i], _rim), all[i].mesh.rim)
		RenderingServer.canvas_item_add_set_transform(item, Transform2D.IDENTITY)
	for i in all.size():
		if all[i].mesh.kind == "weapon":
			for l in _streak:
				_mesh(item, l.mesh, l.points, l.colours, l.mesh.uv)
		_mesh(item, all[i].mesh, places[i], all[i].colours, all[i].mesh.uv)


func _mesh(item: RID, m: PicShape.Bent, points: PackedVector2Array, colours: PackedColorArray, uv: PackedVector2Array) -> void:
	RenderingServer.canvas_item_add_triangle_array(item, m.indices, points, colours, uv, PackedInt32Array(), PackedFloat32Array(), (_textures[m.piece] as Texture2D).get_rid())


static func between(a: PackedVector2Array, b: PackedVector2Array, part: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(b.size())
	for i in b.size():
		out[i] = a[i].lerp(b[i], part)
	return out


func _shadow(on: CanvasItem, colour: Color) -> void:
	RenderingServer.canvas_item_add_set_transform(on.get_canvas_item(), Transform2D(0.0, Vector2(shown.facing, 1), 0.0, Vector2.ZERO))
	for l in _layers:
		_mesh(on.get_canvas_item(), l.mesh, l.points, _flat(l, colour), l.mesh.uv)


static func _flat(l: PicShape.Layer, colour: Color) -> PackedColorArray:
	var out := PackedColorArray()
	out.resize(l.points.size())
	out.fill(colour)
	return out
