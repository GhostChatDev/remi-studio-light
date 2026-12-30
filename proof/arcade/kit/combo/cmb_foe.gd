class_name CmbFoe
extends ActFoe
## A foe for combos: it can be thrown up, kept there, slammed down, bounced off a wall and knocked into others, and it carries the marks of sparks.
##   var foe := CmbFoe.called("grunt", 240.0); world.add_child(foe); foe.place(at)         its numbers: data/foes.json, in body heights of the hero
##   foe.data.juggle = 9     so many blows in the air, then it falls and nobody reaches it until it stands: every juggle ends
##   foe.data.patience = 9  so many on the ground, then it pushes itself free: no row of blows holds it for ever
## With a CmbCrowd it waits for its turn, circles, and never strikes from outside the picture (ActFoe).

signal guard_broke(foe: CmbFoe)
signal struck(foe: CmbFoe, hit: Dictionary, guarded: bool)    # everything that touches it, once each
signal pushed_free(foe: CmbFoe)
signal spent(foe: CmbFoe)                                     # the juggle is over, it falls
signal slammed(foe: CmbFoe, hard: float)                      # it hit the floor or a wall

const KINDS_FILE: String = "res://kit/combo/data/foes.json"
const SHRINK: float = 0.92             # each blow in the air throws it so much less high than the one before
const DOWN_STEPS: int = 26             # lies there
const RISE_STEPS: int = 16             # gets up, still untouchable
const FREE_STEPS: int = 30             # pushes itself free
const HOP_STEPS: int = 34              # over the hero to the other side
const GUARDED: float = 0.35            # part of the damage that goes through a guard
const RUNS: float = 2.0                # times its speed while it is far from her: nobody waits for a foe that was thrown away
const WALL_PART: float = 0.45          # of its speed that is left after a wall
const OVER_HER: float = 0.12           # body heights above the hero that a blow in the air may throw it: it stays in reach
const PX_BODIES: Array[String] = ["gap", "away", "shock", "high"]

static var all: Array[CmbFoe] = []
static var _files: Dictionary = {}

var hero_px: float = 240.0             # the measure of all its numbers
var kind_name: String = ""
var aired: float = 0.0                 # how much of the juggle is used up
var held: float = 0.0                  # how much it took on the ground since it was free
var plates: float = 0.0                # what is left of its guard
var marks: Array[Dictionary] = []      # {kind, left, age}: sparks that stick
var turn: bool = false                 # it may strike (CmbCrowd)
var turn_t: int = 0
var waited: int = 0                    # steps since its last turn
var slot: float = 1.5                  # body heights it keeps while it waits
var last_hit: Dictionary = {}
var _down_speed: float = 0.0           # thrown down with a quake
var _quake: float = 0.0
var _bowls: bool = false
var _bowled: Dictionary = {}
var _walls: int = 0                    # walls it met in this flight
var _bounced: bool = false
var _whole_t: int = 0                  # steps without being hit
var _hop: Vector2 = Vector2.ZERO


## All kinds of a file. What was wrong in it: told().
static func kinds(file: String = KINDS_FILE) -> Dictionary:
	if not _files.has(file):
		_files[file] = CmbReader.foes(file)
	return _files[file].kinds


static func told(file: String = KINDS_FILE) -> Array[String]:
	kinds(file)
	return _files[file].told


## A foe by its name, for a hero so many px tall. `over` changes numbers, in the words of the file. A name nobody knows gives the first kind.
static func called(which: String, hero_tall: float = 240.0, over: Dictionary = {}, file: String = KINDS_FILE) -> CmbFoe:
	var foe := CmbFoe.new()
	if not kinds(file).has(which):
		push_warning("CmbFoe: there is no foe \"%s\", only %s" % [which, ", ".join(kinds(file).keys())])
		which = kinds(file).keys()[0]
	foe.kind_name = which
	foe.hero_px = hero_tall
	foe.setup("walker", in_px((kinds(file)[which] as Dictionary).merged(over, true), hero_tall))
	foe.tall = hero_tall / 26.0
	foe.slot = foe.data.keeps
	return foe


## The words of the file in the words of ActFoe, px and steps.
static func in_px(k: Dictionary, h: float) -> Dictionary:
	var speed := h / 60.0
	return {"brain": "crowd" if not k.get("stands", false) else "stand", "size": Vector2i(roundi(k.wide * h), roundi(k.tall * h)), "hp": int(k.health), "damage": int(k.damage), "touch": false,
		"speed": k.speed * speed, "pull": CmbAttack.FOE_PULL * h, "fall_max": 0.19 * h, "sight": k.strikes_from * h, "sight_y": 1.3 * h, "rest": int(k.rest), "weight": k.weight, "juggle": int(k.juggle),
		"patience": int(k.patience), "armour": k.get("armour", 0.0), "mends": int(k.get("mends", 420)), "bounce": 0.0, "poise": 0, "flies": k.get("flies", false), "over": k.get("over", 0.0), "keeps": float(k.keeps), "xp": int(k.get("xp", 0)),
		"looks": k.get("looks", "grunt"), "colour": Color(k.get("colour", "#8d93a6")), "dead_steps": 34, "turn": 4, "dizzy": 90, "material": k.get("material", "cloth"), "pattern": _pattern_px(k.attack, h)}


static func _pattern_px(p: Dictionary, h: float) -> Dictionary:
	var out := p.duplicate(true)
	for word: String in ["warn", "active", "recover", "steps", "shots", "every", "count", "dizzy", "damage", "columns"]:
		if out.has(word):
			out[word] = int(out[word])
	if out.has("box"):                             # [from, low, to, high] in body heights
		out.box = CmbAttack.box_of([p.box[0], p.box[2]], [p.box[1], p.box[3]], h)
	for word: String in ["lunge", "speed"]:
		if out.has(word):
			out[word] = float(out[word]) * h / 60.0
	for word in PX_BODIES:
		if out.has(word):
			out[word] = float(out[word]) * h
	if out.has("shot"):
		out.shot.speed = float(p.shot.get("speed", 4.0)) * h / 60.0
		out.shot.size = roundi(float(p.shot.get("size", 0.1)) * h)
		out.shot.weight = ActWeight.MID
	return out


func setup(which: String, with: Dictionary) -> void:
	super(which, with)
	plates = data.get("armour", 0.0)


func _enter_tree() -> void:
	super()
	all.append(self)


func _exit_tree() -> void:
	super()
	all.erase(self)


func bodies(n: float) -> float:
	return n * hero_px


# --- what it does by itself ------------------------------------------------------------------------------------------------------------------------

func _think() -> void:
	waited += 1
	_whole_t += 1
	turn_t = turn_t + 1 if turn else 0
	_wear_marks()
	if data.armour > 0.0 and plates <= 0.0 and _whole_t > int(data.mends):
		plates = data.armour
	match st:
		"down": _lie()
		"rise": _get_up()
		"free": _push_free()
		"hop": _hop_over()
		"dead":
			super()
			if _bowls:
				_knock_others()
		_: super()
	if st == "move" and t > 20:
		held = 0.0


func _ready_to_attack() -> bool:
	return (turn or CmbCrowd.current == null) and super()


func _brain() -> void:
	if data.brain != "crowd":
		super()
	elif flies():
		_hover()
	else:
		_circle()


## Waits at its distance, a little nearer and farther; with its turn it goes in. Never over an edge.
func _circle() -> void:
	var way := target_feet().x - position.x
	_turn_to(signi(roundi(way)))
	var side := -signf(way) if way != 0.0 else -float(facing)
	var stand := bodies(slot) + sin((steps + get_index() * 37) / 46.0) * bodies(0.12)
	var goal := target_feet().x + side * (float(data.sight) * 0.82 if turn else stand)
	var wish := clampf((goal - position.x) * 0.08, -1.0, 1.0) * float(data.speed) * (RUNS if absf(way) > bodies(2.6) else 1.25 if turn else 0.8)
	wish = 0.0 if absf(goal - position.x) < bodies(0.05) else wish
	if target() == null:
		wish = 0.0
	if CmbCrowd.current != null:
		wish += CmbCrowd.current.room_for(self)
	vel.x = move_toward(vel.x, wish, float(data.speed) * 0.14)
	if vel.x != 0.0 and (wall_near(signi(roundi(signf(vel.x))), 2) or not ground_ahead(signi(roundi(signf(vel.x))), px(3))):
		vel.x = 0.0
	fall_and_move()


func _hover() -> void:
	var way := target_feet().x - position.x
	_turn_to(signi(roundi(way)))
	home = target_feet() + Vector2(-signf(way) * bodies(slot), -bodies(data.over))
	var goal := home + Vector2(sin(steps / 40.0) * 0.2, sin(steps / 17.0) * 0.06) * hero_px
	vel = vel.lerp(((goal - position) * 0.05).limit_length(data.speed), 0.12)
	move(vel)


## Called by the crowd: over the hero, to stand on her other side.
func hop_over() -> bool:
	if st != "move" or not on_floor or flies():
		return false
	var way := (target_feet().x - position.x) * 2.0
	var goal := position.x + way
	if absf(way) < bodies(0.6) or absf(way) > bodies(5.0) or ActWorld.solid(Rect2i(int(goal) - size.x, int(position.y) - size.y - 4, size.x * 2, size.y)):
		return false
	_hop = Vector2(way / HOP_STEPS, -0.5 * float(data.pull) * HOP_STEPS)
	go("hop")
	return true


func _hop_over() -> void:
	vel = Vector2(_hop.x, _hop.y + float(data.pull) * t)
	if t == 1:
		on_floor = false
	move(vel)
	if on_floor and t > 4 or t > HOP_STEPS * 3:
		vel = Vector2.ZERO
		go("move")


func _lie() -> void:
	vel.x = move_toward(vel.x, 0.0, 0.3 * tall)
	var flew := flies()
	if flew:
		vel.y = minf(vel.y + pull(), data.fall_max)
		move(vel)
	else:
		fall_and_move()
	if t >= DOWN_STEPS:
		go("rise")


func _get_up() -> void:
	vel.x = 0.0
	hurt.safe = maxi(hurt.safe, 2)
	if t >= RISE_STEPS:
		_whole_again()
		go("move")


func _whole_again() -> void:
	aired = 0.0
	juggled = 0
	held = 0.0
	hurt.safe = 0
	_walls = 0
	_bounced = false


## Held too long: it throws the hero's blows off, jumps back and comes at once.
func _push_free() -> void:
	vel.x = -facing * bodies(0.05) if t < 10 and ground_ahead(-facing, px(4)) else move_toward(vel.x, 0.0, 0.3 * tall)
	fall_and_move()
	if t >= FREE_STEPS:
		held = 0.0
		rest_left = 0
		if CmbCrowd.current != null:
			CmbCrowd.current.ask_first(self)
		go("move")


# --- in the air ------------------------------------------------------------------------------------------------------------------------------------

func _fly_pull() -> float:
	return pull() * (1.0 + 0.03 * aired)


func _fly() -> void:
	var before := vel
	vel.y = maxf(vel.y, minf(vel.y + _fly_pull(), data.fall_max))
	move(vel)
	if wall != 0:
		_meet_wall(before)
	if on_floor and before.y >= 0.0:
		return _meet_floor(before.y)
	if _bowls:
		_knock_others()


## Off a wall, once in a flight: it comes back to her, in reach.
func _meet_wall(before: Vector2) -> void:
	if absf(before.x) < bodies(CmbQuake.NUMBERS.from) / 60.0 or _walls > 0:
		return
	_walls += 1
	_bowls = false
	vel = Vector2(-before.x * WALL_PART, -CmbAttack.speed_for(bodies(0.5), _fly_pull()))
	facing = signi(roundi(signf(vel.x)))
	_shaken(absf(before.x), int(CmbQuake.NUMBERS.wall_damage))
	tell("bounce", {"speed": absf(before.x)})


func _meet_floor(down: float) -> void:
	ActJuice.dust(position, 0.0)
	_bowls = false
	if _down_speed > 0.0 and not _bounced:
		_bounced = true
		var hard := _down_speed
		_down_speed = 0.0
		_shaken(hard, 0)
		if _quake > 0.0:
			CmbQuake.at(position, _quake, hero_px, self)
			_quake = 0.0
		if st == "fly":
			vel.y = -CmbAttack.speed_for(bodies(0.32), _fly_pull())
			on_floor = false
			tell("bounce", {"speed": down})
		return
	hurt.safe = DOWN_STEPS + RISE_STEPS
	go("down")


func _shaken(speed: float, damage: int) -> void:
	ActStep.freeze(3)
	ActJuice.shake(0.35)
	slammed.emit(self, speed / hero_px * 60.0)
	if damage > 0 and st != "dead":
		hp -= damage
		_flash = 5
		if hp <= 0:
			_die(-facing)
			tell("die", {"at": middle(), "push": Vector2(-facing, -0.3)})


## Who is thrown knocks over whom it meets. The blow is still the hero's.
func _knock_others() -> void:
	if vel.length() < bodies(CmbQuake.NUMBERS.from) / 60.0:
		_bowls = false
		return
	var dir := signi(roundi(signf(vel.x)))
	ActBox.strike(ActBox.HERO, box(), CmbQuake.bowl(hero_px, dir if dir != 0 else facing, ActWorld.hero), _bowled)


# --- being hit -------------------------------------------------------------------------------------------------------------------------------------

func take(hit: Dictionary) -> String:
	if st == "dead":
		return "miss"
	last_hit = hit
	_whole_t = 0
	if plates > 0.0:
		return _on_guard(hit)
	_lose(hit, int(hit.get("damage", 1)))
	struck.emit(self, hit, false)
	if hp <= 0:
		_last_blow(hit)
	elif st == "fly" or float(hit.get("lifts", 0.0)) > 0.0 or (float(hit.get("down", 0.0)) > 0.0 and not on_floor):
		_thrown(hit)
	elif not (hit.get("soft", false) and st in ["warn", "attack", "hop", "free"]):
		_staggers(hit)
	return "hit"


func _lose(hit: Dictionary, damage: int) -> void:
	hit_weight = ActWeight.of(hit.get("weight", ActWeight.LIGHT))
	hp -= damage
	_flash = 2 if hit.get("quiet", false) else 5       # the many small ones of a spin would only flicker
	was_hit.emit(damage, "hit")
	tell("hurt", {"at": hit.get("at", middle()), "push": hit.get("push", ActBox.push_of(hit)), "weight": hit_weight})


## Plates: it goes on with what it does, until enough blows have cracked them. Then it stands open for a long time.
func _on_guard(hit: Dictionary) -> String:
	plates -= float(hit.get("cracks", 1.0)) * minf(float(hit.get("cost", 1.0)), 1.0)
	hp = maxi(hp - floori(float(hit.get("damage", 1)) * GUARDED), 1)
	_flash = 3
	was_hit.emit(0, "block")
	struck.emit(self, hit, true)
	if plates <= 0.0:
		plates = 0.0
		stagger()
		guard_broke.emit(self)
		ActStep.freeze(8)
		ActJuice.shake(0.6)
		ActJuice.burst(middle(), 14, Color("#dfe6f2"))
		tell("break", {"at": hit.get("at", middle()), "push": hit.get("push", ActBox.push_of(hit))})
	return "block"


func _staggers(hit: Dictionary) -> void:
	if hit.get("soft", false) and st in ["stun", "dizzy"]:
		return
	held += float(hit.get("cost", 1.0))
	vel.x = float(hit.get("knock", 0.0)) * float(data.weight)
	hurt.on = true
	if data.patience > 0 and held >= float(data.patience):
		face_target()
		hurt.safe = FREE_STEPS + 6
		vel = Vector2.ZERO
		go("free")
		pushed_free.emit(self)
	elif st != "dizzy":
		stun_len = int(hit.get("stun", 12))
		go("stun")


func _thrown(hit: Dictionary) -> void:
	if hit.get("soft", false) and st != "fly":
		return
	var flew := st == "fly"
	var before := aired
	aired += float(hit.get("cost", 1.0))
	juggled = ceili(aired)
	hurt.on = true
	visible = true
	held = 0.0
	vel.x = float(hit.get("knock", 0.0)) * float(data.weight)
	vel.y = -CmbAttack.speed_for(_height_of(hit, flew, before), _fly_pull())
	_down_speed = float(hit.get("down", 0.0)) if not on_floor else 0.0
	if _down_speed > 0.0:
		vel.y = _down_speed
		_quake = hit.get("quake", 0.0)
		_bounced = false
	_bowls = hit.get("bowls", false) or _down_speed > 0.0
	_bowled = {hurt.get_instance_id(): true}
	on_floor = false
	go("fly")
	if data.juggle > 0 and aired >= float(data.juggle):
		hurt.safe = 600                            # until it lies: nobody reaches it any more
		spent.emit(self)


## How high this blow throws it. In the air each one throws less high, and never far above her who strikes.
func _height_of(hit: Dictionary, flew: bool, before: float) -> float:
	var lift: float = hit.get("lifts", 0.0)
	var high: float = maxf(hit.get("pop", 0.0), lift * 0.5) if flew else lift
	high *= pow(SHRINK, before) * float(data.weight)
	var by: Variant = hit.get("from")
	if flew and by is ActBody and not (by as ActBody).on_floor:
		high = minf(high, maxf(position.y - by.position.y + bodies(OVER_HER) + float(hit.get("climbs", 0.0)), bodies(0.05)))
	return high


## The blow that beats it throws it once more.
func _last_blow(hit: Dictionary) -> void:
	_die(int(hit.get("dir", 1)))
	var knock: float = hit.get("knock", 0.0)
	vel = Vector2(signf(knock) * maxf(absf(knock), bodies(0.02)), -maxf(CmbAttack.speed_for(float(hit.get("lifts", 0.0)) * 0.6, pull()), bodies(0.045)))
	_bowls = hit.get("bowls", false)
	_bowled = {hurt.get_instance_id(): true}
	marks.clear()
	tell("die", {"at": hit.get("at", middle()), "push": hit.get("push", ActBox.push_of(hit))})


# --- marks and the pull ----------------------------------------------------------------------------------------------------------------------------

func mark(kind_: String, last: int, most: int) -> void:
	if CmbSparks.current != null and not CmbSparks.current.kinds.has(kind_):
		push_warning("CmbFoe: there is no kind of spark \"%s\"" % kind_)
		return
	if marks.size() >= most:                       # the one that is worth least makes room, of equal ones the oldest
		var least := 0
		for i in marks.size() if CmbSparks.current != null else 0:
			if CmbSparks.current.burst_of(marks[i]) < CmbSparks.current.burst_of(marks[least]):
				least = i
		marks.remove_at(least)
	marks.append({"kind": kind_, "left": last, "age": 0})


func _wear_marks() -> void:
	for m in marks:
		m.left -= 1
		m.age += 1
	marks = marks.filter(func(m: Dictionary) -> bool: return m.left > 0)


## Drawn to a place, so many px in this step; a guard holds it back.
func drawn_in(to: Vector2, speed: float) -> void:
	if st in ["dead", "down", "rise", "free", "hop"]:
		return
	var way := to - position
	if st != "fly" and not flies():
		way.y = 0.0
	var part := 0.4 if plates > 0.0 else 1.0
	pushed(Vector2i((way.limit_length(speed * part)).round()))
	if plates <= 0.0 and st in ["move", "recover", "sleep", "warn"]:
		stun_len = 10
		vel.x = 0.0
		go("stun")


func state() -> Dictionary:
	var s := super()
	match st:
		"rise": s.merge({"clip": "land", "phase": "recovery", "t": clampf(float(t) / RISE_STEPS, 0.0, 1.0)}, true)
		"hop": s.merge({"clip": "jump", "phase": "active", "t": clampf(float(t) / HOP_STEPS, 0.0, 1.0)}, true)
		"free": s.merge({"clip": "block_high", "phase": "active", "t": clampf(float(t) / FREE_STEPS, 0.0, 1.0)}, true)
	return s


func draw_shape() -> void:
	CmbDoll.foe(self)
	draw_set_transform(Vector2.ZERO)
