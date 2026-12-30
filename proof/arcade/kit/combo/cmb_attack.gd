class_name CmbAttack
extends ActAttack
## A blow of a combo list: an ActAttack that also says how it treats who is in the air. Made by CmbList.feel(), never by hand:
##   var blow := CmbAttack.build("rise", list.moves.rise, 240.0)          `m` in body heights, the blow in px of a hero 240 px tall
##   foe.take(blow.hit(hero, 1))                                          CmbFoe reads pop, lifts, down, cost, cracks, quake, bowls

const FOE_PULL: float = 0.22 / 26.0            # body heights a step and step: how foes fall (ActFoe)
const STEP_IN_MOST: int = 4                    # she steps forward in so many steps before the contact, then her foot stands

@export var pop: float = 0.0                   # px high, for one who is in the air already
@export var lifts: float = 0.0                 # px high, for one who stands
@export var down: float = 0.0                  # px a step, thrown down
@export var cost: float = 1.0                  # part of a juggle it uses up
@export var cracks: float = 1.0                # counts so often against a guard
@export var quake: float = 0.0                 # px round the place where it lands
@export var bowls: bool = false
@export var climbs: float = 0.0                # px she goes up with it, so who is hit goes with her


static func build(id: String, m: Dictionary, tall: float) -> CmbAttack:
	var a := CmbAttack.new()
	a.name = id
	a.clip = m.clip
	a.weight = ActWeight.of(m.weight)
	for word: String in ["startup", "active", "recovery", "damage", "hits", "stun"]:
		if m.has(word):
			a.set(word, int(m[word]))
	a.box = box_of(m.reach, m.high, tall)
	a.knock = float(m.get("knock", 1.0)) * tall / 60.0
	for word: String in ["pop", "lifts", "quake"]:
		a.set(word, float(m.get(word, 0.0)) * tall)
	a.down = float(m.get("down", 0.0)) * tall / 60.0
	a.cost = m.get("cost", 1.0)
	a.cracks = m.get("cracks", 1.0)
	a.bowls = m.get("bowls", false)
	a.follow = float(m.get("follow", 0.0)) * tall
	a.climbs = float(m.get("hop", 0.0)) * tall
	a.hop = speed_for(float(m.get("hop", 0.0)) * tall, FOE_PULL * tall)
	a.slam = float(m.get("dive", 0.0)) * tall / 60.0
	if a.slam > 0.0:
		a.lunge = 0.045 * tall                  # slides over the foe before her while she winds up
	elif m.has("steps_in"):
		a.lunge_in = mini(STEP_IN_MOST, a.startup)
		a.lunge = float(m.steps_in) * tall / a.lunge_in
	a.launch = -a.down if a.down > 0.0 else speed_for(a.lifts, FOE_PULL * tall)      # for the picture: which way it throws
	a.cuts_shots = true
	_let_in(a, m)
	return a


## Which step lets the next one in. A blow that says nothing for a miss is over before anything else comes, but the roll always saves.
static func _let_in(a: CmbAttack, m: Dictionary) -> void:
	if m.has("go_on"):
		a.cancel_hit["next"] = int(m.go_on)
	if m.has("go_on_miss"):
		a.cancel["next"] = int(m.go_on_miss)
	if m.has("jump"):
		a.cancel_hit["jump"] = int(m.jump)
	if m.has("roll"):
		a.cancel_hit["dash"] = int(m.roll)
		a.cancel["dash"] = mini(int(m.roll) + 4, a.length())


## reach [behind, before] and high [low, high] in body heights -> the box of ActAttack: from the feet, facing right, y down.
static func box_of(reach: Array, high: Array, tall: float) -> Rect2i:
	var from := Vector2i(roundi(reach[0] * tall), roundi(-high[1] * tall))
	return Rect2i(from, Vector2i(roundi(reach[1] * tall), roundi(-high[0] * tall)) - from)


## The speed that rises just so high under this pull, when the pull counts before the first step.
static func speed_for(high: float, pull: float) -> float:
	return pull * (1.0 + sqrt(1.0 + 8.0 * high / pull)) / 2.0 if high > 0.0 else 0.0


func hit(attacker: Node, facing: int) -> Dictionary:
	var h := super(attacker, facing)
	h.merge({"pop": pop, "lifts": lifts, "down": down, "cost": cost, "cracks": cracks, "quake": quake, "bowls": bowls, "climbs": climbs}, true)
	return h
