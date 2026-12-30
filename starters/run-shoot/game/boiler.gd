class_name GameBoiler
extends ActBoss
## The big one at the end. It sleeps until he comes near; then nobody leaves until one of them lies there. What it does: GameKitchen.BOSS.

signal rang(at: Vector2)               # a shot met it while nothing can hurt it

var shown: float = 0.0                 # 0..1, the bar of its health comes in
var yard: Vector2 = Vector2(-INF, INF)      # from where to where its feet may stand, x: flat ground, all of it in the picture (roof.gd)
var ground: float = INF                # how high that ground lies: no plank above it bears something so heavy
var _comes: bool = false               # nobody saw it: it walks nearer until it has attacked


static func make_at(place_: Vector2) -> GameBoiler:
	var b := GameBoiler.new()
	var with: Dictionary = GameKitchen.BOSS.duplicate(true)
	with.hp = maxi(roundi(with.hp * GameData.FOE.hp * GameKitchen.TIMES.boss), 1)
	for name_: String in with.patterns:
		with.patterns[name_] = GameKitchen.pattern(with.patterns[name_])
	b.setup("boss", REST_BOSS.merged(with, true))
	b.tall = GameData.feel().tall()                         # its numbers are written for this picture; this is for the marks it draws
	b.dice.seed = 1
	SprSkin.wear(b, SprSheet.open(GameKettle.art(with.look)))
	SndLayers.listen(b, {"as": "foe", "material": "metal", "size": 2.2})
	b.position = place_
	b.attacked.connect(func(_type: String) -> void: b._comes = false)
	return b


func awake() -> bool:
	return st != "sleep"


func part_left() -> float:
	return clampf(float(hp) / int(data.hp), 0.0, 1.0)


## Out of the door in its belly; a coal out of its raised hand.
func muzzle() -> Vector2:
	return position + (Vector2(facing * 34, -118) if pattern.get("type") == "lob" else Vector2(facing * 40, -56))


func _physics_process(delta: float) -> void:
	shown = move_toward(shown, 1.0 if awake() and st != "dead" else 0.0, 0.03)
	if ground != INF and position.y < ground - 24.0:
		drop = 2
	super(delta)
	position.x = clampf(position.x, yard.x, yard.y)


## Its distance to him, but never one from which he can not see it: then it hurries back into the picture.
func _brain() -> void:
	var hidden := not on_picture()
	_comes = _comes or hidden
	var was := [data.stay, data.speed]
	if _comes:
		data.stay = was[0] * 0.5
		data.speed = was[1] * (2.0 if hidden else 1.0)
	super()
	data.stay = was[0]
	data.speed = was[1]


## It leaps to where he stands, but comes down on its own ground: beside a chimney, not on it.
func _warn(p: Dictionary) -> void:
	super(p)
	if p.type == "leap":
		mem.goal = Vector2(clampf(mem.goal.x, yard.x, yard.y), position.y)


## While it becomes another nothing hurts it. One sees and hears that: shots ring off.
func take(hit: Dictionary) -> String:
	if st == "change" and hit.get("kind") == "shot":
		rang.emit(hit.get("at", middle()))
		return "block"
	var result := super(hit)
	if st == "change":
		hurt.safe = 0                      # the kit would let them fly through
	return result
