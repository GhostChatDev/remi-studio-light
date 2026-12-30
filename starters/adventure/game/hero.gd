class_name GameHero
extends GameActor
## The hero: runs where the stick points as the camera sees it, jumps, dashes, cuts three times. Every number: GameData.HERO and BLOWS.

signal struck(foe: Node3D)

var coins: int = 0
var state: String = "free"               # free, blow, dash, hurt, dead, won
var control: Callable = Callable()       # a test plays with it: func() -> {"way": Vector2, "jump": bool, "cut": bool, "dash": bool}; the way as the stick, up is away from the camera
var did: Dictionary = {}                 # what he has done, for tests
var _t: float = 0.0
var _blow: int = -1
var _hit: Array = []
var _ground: float = 0.0                 # seconds since he stood
var _jump: float = 9.0                   # seconds since jump was pressed
var _cut_wish: float = 9.0
var _rest: float = 0.0
var _safe: float = 0.0
var _rising: bool = false
var _step: float = 0.0
var _held: bool = false
var _stood: Vector3


func _ready() -> void:
	wear(GameData.BODY, 0.34, 1.6, GameData.PAINT)
	hp = GameData.HERO.hp
	_stood = position


func buttons() -> Dictionary:
	if control.is_valid():
		return control.call()
	return {"way": Input.get_vector("act_left", "act_right", "act_up", "act_down"), "jump": Input.is_action_pressed("act_jump"), "cut": Input.is_action_pressed("act_attack"), "dash": Input.is_action_pressed("act_dash")}


var _before: Dictionary = {}

func _physics_process(delta: float) -> void:
	var h := GameData.HERO
	var b := buttons() if state != "won" and GameMain.playing else {"way": Vector2.ZERO, "jump": false, "cut": false, "dash": false}
	var pressed := func(what: String) -> bool: return b[what] and not _before.get(what, true)
	_t += delta
	_rest -= delta
	_safe -= delta
	_jump = 0.0 if pressed.call("jump") else _jump + delta
	_cut_wish = 0.0 if pressed.call("cut") else _cut_wish + delta
	var dash: bool = pressed.call("dash")
	_before = b
	_held = b.jump
	var stick: Vector2 = b.way
	var way := Basis(Vector3.UP, GameCamera.yaw) * Vector3(stick.x, 0, stick.y)
	var pull: float = 2.0 * h.jump / (h.rise * h.rise)
	_ground = 0.0 if is_on_floor() else _ground + delta
	if is_on_floor() and state != "dead":
		var behind := position - look * 0.9                 # not the very edge: a step before it
		if GameLand.height(floori(behind.x / GameData.TILE), floori(behind.z / GameData.TILE)) > position.y - 0.3:
			_stood = Vector3(behind.x, position.y, behind.z)
	var falling := velocity.y < 0.0
	velocity.y -= pull * (h.fall if falling else 1.0) * delta
	if _rising and not _held and velocity.y > 0.0:
		velocity.y *= h.cut
		_rising = false
	if falling:
		_rising = false
	match state:
		"free": _free(way, dash, delta)
		"blow": _strike(way, dash, delta)
		"dash":
			velocity = Vector3(look.x * h.dash, maxf(velocity.y, -2.0), look.z * h.dash)
			if _t > h.dash_time:
				state = "free"
				_rest = h.dash_rest
		"hurt":
			_slow(delta, 0.4)
			if _t > 0.32:
				state = "free"
		"dead", "won":
			_slow(delta, 0.6)
	var was_falling := velocity.y
	var stood := is_on_floor()
	move_and_slide()
	if is_on_floor() and not stood and was_falling < -5.0:
		SndLayers.play("land", {"weight": 2, "ground": "grass"}, global_position)
		GameBits.burst(self, global_position, GameData.COLOURS.low, 6, 2.0, 0.07)
		if state == "free":
			show_move("land", 0.03, 1.0, true)
			_t = 0.0
	if position.y < -1.0 and state != "dead":           # into the water: it costs a heart, and he stands again where he stood
		hurt(1, position, 0.0)
		if hp > 0:
			position = _stood + Vector3(0, 0.3, 0)
			velocity = Vector3.ZERO
			state = "free"
	flash(delta)


func _free(way: Vector3, dash: bool, delta: float) -> void:
	var h := GameData.HERO
	var flat := Vector3(velocity.x, 0, velocity.z)
	var goal: Vector3 = way.limit_length(1.0) * h.speed
	flat = flat.move_toward(goal, (h.quick if goal.length() > 0.1 else h.stop) * (1.0 if is_on_floor() else 0.55) * delta)
	velocity.x = flat.x
	velocity.z = flat.z
	turn_to(way, delta, h.turn)
	if _jump < h.buffer and _ground < h.coyote:
		velocity.y = 2.0 * h.jump / h.rise
		_jump = 9.0
		_ground = 9.0
		_rising = true
		did["jump"] = did.get("jump", 0) + 1
		SndLayers.play("jump", {"ground": "grass"}, global_position)
		show_move("jump", 0.04, 1.0, true)
	elif dash and _rest <= 0.0:
		state = "dash"
		_t = 0.0
		if way.length() > 0.1:
			look = way.normalized()
		did["dash"] = did.get("dash", 0) + 1
		SndLayers.play("dash", {"ground": "grass"}, global_position)
		GameBits.burst(self, global_position, GameData.COLOURS.low, 10, 3.0, 0.08)
		show_move("dash", 0.03, 1.0, true)
	elif _cut_wish < h.buffer:
		_begin(0)
	elif not is_on_floor():
		if velocity.y > 0.0:
			show_move("jump", 0.08)
		else:
			show_move("fall", 0.15)
	elif flat.length() > 0.6:
		show_move("run", 0.10, clampf(flat.length() / h.speed, 0.6, 1.3) * 1.0)
		_step += flat.length() * delta
		if _step > 1.35:
			_step = 0.0
			SndLayers.play("step", {"weight": 1, "ground": "grass"}, global_position)
	elif now != "land" or _t > 0.16:
		show_move("idle", 0.14)


func _begin(n: int) -> void:
	_blow = n
	_t = 0.0
	_hit = []
	_cut_wish = 9.0
	state = "blow"
	did["cut_%d" % (n + 1)] = did.get("cut_%d" % (n + 1), 0) + 1
	var foe := _nearest(4.0)                              # he turns to whoever is there: nobody can aim in three directions with a thumb
	if foe != null:
		look = ((foe.global_position - global_position) * Vector3(1, 0, 1)).normalized()
	show_move(GameData.BLOWS[n].clip, 0.03, 1.0, true)
	SndLayers.play("swing", {"weight": n + 1 if n < 2 else 3}, global_position)


func _strike(way: Vector3, dash: bool, delta: float) -> void:
	var blow: Dictionary = GameData.BLOWS[_blow]
	var part := _t / long(blow.clip)
	_slow(delta, 1.0)
	if part < blow.hit[1] and part > blow.hit[0] * 0.5:
		var near := _nearest(1.3)
		var fast: float = 0.0 if near != null else float(blow.step)
		velocity.x = look.x * fast
		velocity.z = look.z * fast
	turn_to(look, delta, 30.0)
	if part >= blow.hit[0] and part <= blow.hit[1]:
		for foe: Node3D in get_tree().get_nodes_in_group("foes") + get_tree().get_nodes_in_group("things"):
			if not foe in _hit and reaches(foe.global_position, blow.far + (0.4 if foe is GameThing else 0.0), blow.wide):
				_hit.append(foe)
				if foe is GameFoe:
					(foe as GameFoe).hurt(blow.damage, global_position, blow.push)
					SndLayers.play("hit", {"weight": 2 if _blow < 2 else 3, "material": "wood"}, foe.global_position)
					GameMain.stop(blow.stop)
					GameCamera.shake(0.06 + 0.05 * _blow)
					struck.emit(foe)
				elif foe is GameThing:
					(foe as GameThing).struck(global_position)
	if part > blow.next and _cut_wish < 0.25 and _blow < GameData.BLOWS.size() - 1:
		if way.length() > 0.3:
			look = way.normalized()
		_begin(_blow + 1)
	elif part > blow.next and dash or part >= 1.0:
		state = "free"


func _nearest(far: float) -> Node3D:
	var best: Node3D = null
	for foe: Node3D in get_tree().get_nodes_in_group("foes"):
		var d := foe.global_position.distance_to(global_position)
		if d < far and (best == null or d < best.global_position.distance_to(global_position)) and look.dot((foe.global_position - global_position).normalized()) > -0.4:
			best = foe
	return best


func _slow(delta: float, how: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, GameData.HERO.stop * how * delta)
	velocity.z = move_toward(velocity.z, 0.0, GameData.HERO.stop * how * delta)


func hurt(damage: int, from: Vector3, push: float) -> void:
	if _safe > 0.0 or state in ["dead", "won"] or state == "dash" and push > 0.0:
		return
	hp -= GameComfort.soft(damage)
	_safe = GameData.HERO.safe
	_white = 0.3
	did["hurt"] = did.get("hurt", 0) + 1
	SndBox.play("hurt", global_position)
	GameCamera.shake(0.16)
	GameMain.stop(0.07)
	var way := ((global_position - from) * Vector3(1, 0, 1)).normalized()
	velocity = way * push + Vector3(0, 3.0 if push > 0.0 else 0.0, 0)
	_t = 0.0
	state = "hurt" if hp > 0 else "dead"
	show_move("hurt" if hp > 0 else "flung_down", 0.03, 1.0, true)
