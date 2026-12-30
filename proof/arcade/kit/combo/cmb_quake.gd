class_name CmbQuake
extends RefCounted
## What a body does that comes down hard or flies through others. The numbers stand in the list of the hero: "quake" and "bowl".
##   CmbQuake.learn(list)                         the numbers of this list count from now on (CmbHero.takes does it)
##   CmbQuake.at(place, 1.2 * 240, 240.0, foe)    everybody who stands so near is thrown up a little; `foe` itself is left out

## Usual numbers, body heights and body heights a second. `from`: the speed from which a thrown one knocks others over.
static var NUMBERS: Dictionary = {"from": 4.5, "wall_damage": 6}
static var quake: Dictionary = {"damage": 5, "lifts": 0.45, "knock": 1.6, "stun": 30, "cost": 1.0}
static var bowls: Dictionary = {"damage": 8, "lifts": 0.45, "knock": 4.0, "stun": 34, "cost": 1.0}
static var last: Dictionary = {}               # {at, far, step}: the picture draws it


static func learn(list: CmbList) -> void:
	quake = list.data.quake
	bowls = list.data.bowl
	NUMBERS.from = bowls.get("from", 4.5)
	NUMBERS.wall_damage = int(bowls.get("wall_damage", 6))


static func at(place: Vector2, far: float, tall: float, without: ActBody = null) -> int:
	last = {"at": place, "far": far, "step": Engine.get_physics_frames()}
	ActJuice.shake(0.3)
	for side: float in [-2.0, -1.0, 1.0, 2.0]:
		ActJuice.dust(place + Vector2(side * far * 0.3, 0), signf(side) * 1.5)
	var done := {}
	if without is ActFoe:
		done[(without as ActFoe).hurt.get_instance_id()] = true
	var n := 0
	for side: int in [-1, 1]:
		var half := Rect2i(int(place.x - (far if side < 0 else 0.0)), int(place.y - tall * 0.25), int(far), int(tall * 0.3))
		n += ActBox.strike(ActBox.HERO, half, _hit(quake, "quake", tall, side), done).size()
	return n


static func bowl(tall: float, dir: int, from: ActBody) -> Dictionary:
	return _hit(bowls, "bowl", tall, dir).merged({"from": from}, true)


static func _hit(n: Dictionary, id: String, tall: float, dir: int) -> Dictionary:
	return {"name": id, "damage": int(n.damage), "knock": float(n.knock) * tall / 60.0 * dir, "lifts": float(n.lifts) * tall, "pop": float(n.lifts) * tall * 0.5, "launch": 0.0, "stun": int(n.stun),
		"freeze": 2, "weight": ActWeight.MID, "cost": float(n.cost), "from": ActWorld.hero, "dir": dir, "kind": "blow"}
