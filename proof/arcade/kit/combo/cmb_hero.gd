class_name CmbHero
extends ActHero
## An ActHero who fights by a combo list: rows with other endings, air rows that hang, a roll, a dive, the spin and a companion's sparks.
##   var hero := CmbHero.new(); hero.takes(CmbList.open(), 240.0); world.add_child(hero); hero.place(at)
##   CmbHero.easy = true                    hold instead of mash: the button held makes the whole row (a setting for the player)
## Buttons (ActInput): attack = the blade, shoot = a spark, special held = the spin, aim = the next kind of spark, dash = the roll.

signal glint                           # now a pause would bring another blow: a small light, a small sound
signal spark_wanted(kind: String)      # the companion answers (CmbMote)
signal spark_changed(kind: String)
signal slipped(from: Node)             # rolled through a blow

const HOVER_CATCH: float = 0.16        # body heights a foe must be higher before she rises after it
const CATCH_STEPS: float = 12.0
const SPUN_STEPS: int = 18             # so long she still stands in the end of a spin; only a picture, she can do everything

static var easy: bool = false

var list: CmbList = null
var spin := CmbSpin.new()
var path: String = ""                  # the row so far, in the words of the list
var move_name: String = ""
var floated: int = 0                   # steps hung in the air since she left the floor
var float_left: int = 0
var spark_kind: String = "ember"
var sparks_known: Array[String] = ["ember"]
var _book: String = "ground"
var _open: int = 0                     # steps since the next blow could have come
var _spark_wait: int = 0
var _spun: int = 0
var _aim_before: bool = false
var _used: Dictionary = {}             # blows with "once" that she did in this jump


## The list and the size of the hero, before or after she is in the world.
func takes(from: CmbList, tall_px: float = 240.0) -> void:
	list = from
	feel = from.feel(tall_px)
	hp = feel.max_hp
	spin.learn(from)
	sparks_known.assign(from.data.sparks.kinds.keys())
	spark_kind = sparks_known[0]
	CmbQuake.learn(from)


func _step() -> void:
	if st == "attack":
		_open = _open + 1 if attack.allows("next", t + 1, connected) else 0
	elif chain_left > 0:
		_open += 1
	elif path != "":
		_forget()
	if on_floor:
		floated = 0
		float_left = 0
		_used.clear()
	if _open == int(list.time("pause")) and path != "" and list.waits(_book, path):
		glint.emit()
		tell("glint")
	if st != "spin":
		spin.rest()
	_spun = maxi(_spun - 1, 0)
	_sparks()
	super()


func _init() -> void:
	super()
	z_index = 5                        # before the crowd: she is always seen


func _forget() -> void:
	path = ""
	_open = 0


func revive(at: Vector2) -> void:
	super(at)
	spin.meter = spin.numbers.meter
	_forget()


func can(action: String) -> bool:
	if st == "roll":
		return action in ["jump", "attack", "spin"] and t >= int(list.time("roll_out")) and can_stand()
	if action == "spin":
		return (st in ["stand", "air", "crouch"] or st == "attack" and attack.allows("next", t, connected)) and spin.ready() and feel.has("spin")
	return super(action)


func go(to: String) -> void:
	if st == "spin" and to != "spin":
		_spun = SPUN_STEPS if spin.t > SPUN_STEPS else 0
		spin.end(self, to in ["hurt", "dead"])
	super(to)


func jump(height: float, kind: String) -> void:
	super(height, kind)
	_forget()


func _try_actions() -> void:
	if st == "dead":
		return
	if held & ActInput.SPECIAL and can("spin"):
		press(ActInput.SPECIAL)
		_forget()
		go("spin")
		spin.begin()
	super()


func _do_state() -> void:
	if st == "spin":
		return _spin()
	super()


# --- blows -----------------------------------------------------------------------------------------------------------------------------------------

func _try_attack() -> void:
	if easy and held & ActInput.ATTACK:
		buf[ActInput.ATTACK] = maxi(buf[ActInput.ATTACK], 1)
	if buf[ActInput.ATTACK] <= 0:
		return
	if st == "attack":
		if not attack.allows("next", t, connected):
			return
	elif not can("attack"):
		return
	var now := "ground" if on_floor else "air"
	if now != _book or chain_left <= 0 and st != "attack":
		_forget()
	_book = now
	var late := path != "" and _open >= int(list.time("pause"))
	var found := list.next(now, path, _way(), late)
	if not found.is_empty() and _used.has(found.move):
		found = list.next(now, path, "", late)
	if found.is_empty():
		if st == "attack":
			return                     # the row is over: wait for its end
		found = list.next(now, "", _way(), false)
	if found.is_empty() or not feel.has(found.move):
		return
	start_attack(found.move)
	if list.moves[found.move].get("once", false):
		_used[found.move] = true
	path = found.path


func _way() -> String:
	if stick.y != 0:
		return "up" if stick.y < 0 else "down"
	return "forward" if stick.x != 0 and stick.x == facing else ""


func start_attack(attack_name: String) -> void:
	_open = 0
	move_name = attack_name
	if stick.x == 0:
		_help_turn()
	super(attack_name)


## Nobody before her and somebody close behind: she turns to him by herself.
func _help_turn() -> void:
	var far := list.time("helps_turn") * feel.size.y
	if far <= 0.0:
		return
	var ahead := INF
	var behind := INF
	for b: ActBox in ActBox.all:
		if b.team == ActBox.HERO or not b.on or absf(b.body.position.y - position.y) > feel.size.y * 1.2:
			continue
		var way := (b.body.position.x - position.x) * facing
		if way >= 0.0:
			ahead = minf(ahead, way)
		else:
			behind = minf(behind, -way)
	if ahead > far and behind <= far:
		facing = -facing


## In a long chain the world stops shorter, or it would stick.
func _hit_with(r: Rect2i) -> void:
	var before := attack.freeze
	if CmbCounter.current != null and CmbCounter.current.count >= int(list.time("long_row")):
		attack.freeze = mini(ActWeight.freeze(attack.felt()), int(list.time("long_row_freeze")) + (3 if attack.felt() == ActWeight.FINISHER else 0))
	var now := attack
	super(r)
	now.freeze = before


## A blow that hits in the air lets her hang there, so long as she has not hung for `float_most` steps in this jump.
func _answer(results: Array[Dictionary]) -> void:
	super(results)
	if results.is_empty() or on_floor or attack == null or attack.slam > 0.0:
		return
	if attack.hop > 0.0:               # it carries her up itself
		return
	if floated < int(list.time("float_most")):
		float_left = int(list.time("float"))
		var over := position.y - (results[0].box as ActBox).body.position.y
		vel.y = -minf(over, 0.5 * feel.size.y) / CATCH_STEPS if over > HOVER_CATCH * feel.size.y else 0.0
	var room := _room((results[0].box as ActBox).rect())
	vel.x = facing * sqrt(2.0 * maxf(room, 0.0) * feel.run_speed / feel.air_stop)


func _fall(part: float = 1.0) -> void:
	if float_left > 0 and floated < int(list.time("float_most")) and (st == "attack" or st == "spin" or st == "air" and vel.y >= 0.0):
		float_left -= 1
		floated += 1
		vel.y = minf(vel.y + feel.gravity() * feel.fall_ratio * list.time("float_pull"), feel.fall_max)
		_fresh = false
		return
	super(part)


## Down from the dive: she shakes the ground.
func _slam_down() -> void:
	landed.emit(attack.slam)
	ActJuice.shake(0.4)
	var blow := attack as CmbAttack
	if blow == null or blow.quake <= 0.0:
		return
	connected = CmbQuake.at(position, blow.quake, feel.size.y) > 0 or connected
	tell("quake", {"far": blow.quake})


# --- spin, sparks, being hit -----------------------------------------------------------------------------------------------------------------------

func _spin() -> void:
	if held & ActInput.SPECIAL == 0 and t > 8:
		return go("stand" if on_floor else "air")
	vel.x = _speed(vel.x, stick.x * feel.run_speed * float(spin.numbers.walks), feel.run_steps, feel.stop_steps, feel.run_speed)
	if on_floor:
		vel.y = 0.0
	else:
		float_left = maxi(float_left, 2)       # hangs, out of the same time as in an air row
		vel.y = minf(vel.y, feel.gravity() * 4.0)
		_fall()
	move(vel)
	if not spin.step(self):
		go("stand" if on_floor else "air")


func _sparks() -> void:
	_spark_wait = maxi(_spark_wait - 1, 0)
	var aim_now := held & ActInput.AIM != 0
	if aim_now and not _aim_before and sparks_known.size() > 1:
		spark_kind = sparks_known[(sparks_known.find(spark_kind) + 1) % sparks_known.size()]
		spark_changed.emit(spark_kind)
	_aim_before = aim_now
	if _spark_wait > 0 or st in ["hurt", "dead"] or not feel.has("spark") or not (buf[ActInput.SHOOT] > 0 or held & ActInput.SHOOT):
		return
	press(ActInput.SHOOT)
	_spark_wait = int(list.data.sparks.every)
	spark_wanted.emit(spark_kind)


func take(hit: Dictionary) -> String:
	var rolled := st == "roll"
	var got := super(hit)
	if got == "miss" and rolled and hit.get("kind", "") == "blow":
		slipped.emit(hit.get("from"))
		spin.fill(4.0)
	elif got == "hit":
		_forget()
		float_left = 0
	return got


# --- picture ---------------------------------------------------------------------------------------------------------------------------------------

## In the spin she shows her low cut to both sides in turn: that reads as turning, with any picture that has a cut.
func state() -> Dictionary:
	var s := super()
	if st == "spin":
		var clip := "spin" if has_clip.is_valid() and has_clip.call("spin") else "sword_2"
		s.merge({"clip": clip, "phase": "active", "t": fmod(spin.t / 7.0, 1.0), "facing": facing if spin.t / 7 % 2 == 0 else -facing}, true)
	elif _spun > 0 and st == "stand" and vel.x == 0.0:
		s.merge({"clip": picture_of("sword_final"), "phase": "recovery", "t": 1.0 - float(_spun) / SPUN_STEPS}, true)
	return s


func look_points() -> Dictionary:
	if skin != null or painter.is_valid():
		return super()
	return CmbDoll.points(self)


func look_smear() -> CanvasItem:
	return CmbDoll.smear_of(self) if skin == null else super()


func draw_shape() -> void:
	CmbDoll.hero(self)
