class_name GameGunner
extends GameHero
## The hero of the starter with a gun: he has a gun in his hand and a blade on his back, points eight ways, and light leaves the barrel. The big button shoots; held it
## gathers a big one, that leaves when he lets go. Whoever stands right before him gets the blade. Numbers: HERO.gun in data.gd, GUN in kitchen.gd.

const EDGE: float = 16.0               # and nothing else brings them higher than this: off the outer wall again and again he would stand on it and walk on outside
const SKY: float = 72.0                # his feet never go higher than this when his own shot throws him: all of him stays in the picture
signal gathered                        # the big one is ready

var shoots: bool = false              # the big button is the gun: while somebody plays
var did: Dictionary = {}              # shoot, shoot_up, big ... -> how often, for hints and tests
var _thrown: bool = false             # by his own big shot, until he stands again
var _held_for: String = ""            # what the big button is until it comes up: "gun" or "blade"


func _init() -> void:
	super()
	_draws(GameKitchen.ARM)
	shot.connect(_kick)


func set_feel(f: ActFeel) -> void:
	f.gun = GameKitchen.gun(f.gun)
	super(f)


func _physics_process(delta: float) -> void:
	if not shoots:
		super(delta)
		return
	var was := position.y
	var asked := control
	control = func() -> int: return _buttons(int(asked.call()))
	super(delta)
	control = asked
	if on_floor:
		_thrown = false
	elif position.y < minf(SKY if _thrown else EDGE, was):       # who stands higher than that already stays there: he is never set down into the blocks below him
		position.y = minf(SKY if _thrown else EDGE, was)
		vel.y = maxf(vel.y, 0.0)
	if charge == int(feel.gun.get("charge", 0)) and ActStep.running():
		gathered.emit()


func _buttons(held_: int) -> int:
	if held_ & ActInput.ATTACK == 0:
		_held_for = ""
	elif _held_for == "":
		_held_for = "blade" if held_ & (ActInput.UP | ActInput.DOWN) == 0 and _face_to_face() else "gun"
	return (held_ & ~ActInput.ATTACK) | ActInput.SHOOT if _held_for == "gun" else held_


## Gun or blade: the other one is on his back.
func _draws(what: String) -> void:
	arm.id = what
	arm.back = GameData.WEAPON if what == GameKitchen.ARM else GameKitchen.ARM


## While nothing can hurt him he shines, on and off, and is never half gone: on a small picture at night that is just when one looks for him.
func show_picture() -> void:
	_draws(GameData.WEAPON if st in ["attack", "parry"] and shoot_t == 0 else GameKitchen.ARM)
	super()
	var shines := modulate.a < 1.0
	modulate = Color(2.6, 2.5, 2.3) if shines and not ActJuice.calm else (Color(1.5, 1.5, 1.45) if shines else Color.WHITE)


## Somebody so near before him that a shot would have no way; or somebody who stands open, for the last word.
func _face_to_face() -> bool:
	if on_floor and may("end") and _beside(GameArts.BALANCE.reach, false, "open") != null:
		return true
	var b := box()
	var near: int = GameKitchen.GUN.near
	var r := Rect2i(b.position.x if facing > 0 else b.position.x - near, b.position.y, b.size.x + near, b.size.y)
	return ActBox.all.any(func(o: ActBox) -> bool: return o.team == ActBox.FOE and o.on and o.rect().intersects(r))


## A shot pushes him back; downwards in the air it holds him up, and the big one throws him.
func _kick(charged: bool) -> void:
	var gun := GameKitchen.GUN
	did["big" if charged else "shoot"] = did.get("big" if charged else "shoot", 0) + 1
	if aim.y < -0.1:
		did["shoot_up"] = did.get("shoot_up", 0) + 1
	var kind: Dictionary = GameKitchen.GUNS[GameKitchen.ARM]
	if not charged:
		_more(kind)
	vel.x -= aim.x * float(gun.big if charged else gun.kick * float(kind.get("kick", 1.0))) * GameKitchen.TIMES.kick
	if aim.y > 0.1 and not on_floor:
		vel.y = minf(vel.y, -float(gun.lift) * aim.y * GameKitchen.TIMES.kick if charged else float(gun.brake))
		_thrown = _thrown or charged
		_fresh = true
		_cut = false


## A scattergun sends more than one, a rapid gun sways.
func _more(kind: Dictionary) -> void:
	var first: Variant = ActShots.current.list.back() if not ActShots.current.list.is_empty() else null
	if first == null or first.owner != self:
		return
	if kind.has("sway"):
		first.v = (first.v as Vector2).rotated(deg_to_rad(sin(steps * 1.7) * float(kind.sway)))
	var many: int = kind.get("more", 1)
	for i in many - 1:                                    # the first one flies straight, the others to both sides of it
		var off := (i / 2 + 1) * (1.0 if i % 2 == 0 else -1.0) / float(many / 2)
		var next: Dictionary = first.duplicate(true)
		next.owner = self
		next.done = {}
		next.v = (first.v as Vector2).rotated(deg_to_rad(float(kind.fan) * 0.5 * off))
		ActShots.current.list.append(next)


## Where the light leaves him: the tip of what he holds, in the picture that is shown. The shot itself begins at his hand, so nobody is too near for it.
func tip() -> Vector2:
	return look_points().get("tip", muzzle())


## The shot flies in the line of the barrel, and begins beside his hand.
func muzzle() -> Vector2:
	var from := super()
	if arm == null or arm.id != GameKitchen.ARM or aim == Vector2.ZERO:
		return from
	var way := aim.normalized()
	var mouth := arm.tip()
	if absf(angle_difference(arm.points().angle(), way.angle())) > 0.35:       # he just turned, the barrel is still on its way
		return from
	return (mouth - way * way.dot(mouth - from)).round()


func gathers() -> float:
	return clampf(float(charge) / int(feel.gun.get("charge", 1000000)), 0.0, 1.0) if charge > 8 else 0.0


## His picture while he shoots or gathers: aims.gd. The legs run on.
func state() -> Dictionary:
	var s := super()
	if (shoot_t == 0 and gathers() == 0.0) or not st in ["stand", "crouch", "air"]:
		return s
	var way := aim_way() if gathers() > 0.0 else aim
	var clip := "f" if absf(way.y) < 0.1 else (("up" if way.y < 0.0 else "down") + ("f" if absf(way.x) > 0.1 else ""))
	var since := float(SHOOT_POSE - shoot_t) if shoot_t > 0 else 99.0
	var phase := {"phase": "active", "t": clampf(since / 9.0, 0.0, 1.0)}
	if st == "stand" and absf(vel.x) > 0.3 and _pushed_on:
		clip = "run_aim_up" if way.y < -0.1 else "run_aim"
		phase = {"phase": "loop", "t": fmod(walked / stride(), 1.0)}
	elif st == "air":
		clip = "air_" + clip
		phase.t = clampf(since / 5.0, 0.0, 1.0)
	elif st == "crouch":
		clip = "crouch_aim"
	else:
		clip = "aim_" + clip.replace("down", "")
	if has_clip.is_valid() and not has_clip.call(clip):
		return s
	s.merge({"clip": clip}.merged(phase), true)
	return s
