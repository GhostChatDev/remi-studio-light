class_name GameRunner
extends GameHero
## The hero of the starter, who goes to the right by himself while `runs` is on, a little faster after every post. The player only jumps and cuts.

var runs: bool = false
var stumbles: int = 0                 # steps he still is slower: he ran through a box


func _init() -> void:
	super()
	spike_damage = 2                   # one heart
	fall_damage = 2


## A jump always cuts off a blow: a hole does not wait.
func set_feel(f: ActFeel) -> void:
	super(f)
	for a: ActAttack in f.attacks.values():
		a.cancel["jump"] = 1


func metres() -> int:
	return maxi(int(position.x) / GameData.TILE - 4, 0)


## px a step now.
func pace() -> float:
	return GameTrack.pace(metres()) * (0.55 if stumbles > 0 else 1.0)


func _physics_process(delta: float) -> void:
	if not runs or st == "dead":
		super(delta)
		return
	stumbles = maxi(stumbles - 1, 0)
	feel.run_speed = pace()
	var asked := control
	control = func() -> int: return ActInput.RIGHT | (int(asked.call()) & ~(ActInput.LEFT | ActInput.RIGHT))
	super(delta)
	control = asked
	if st != "attack" and ActWorld.strike_walls(Rect2i(box().end.x, box().position.y, ceili(pace()) + 1, size.y), 9) > 0:       # a box costs speed, not a heart
		stumbles = GameRoad.RUN.stumbles
		ActJuice.shake(0.3)
		SndBox.play("block", position)


## Fallen: he goes on behind the hole, not before it, where there is plain ground to look around and to jump again.
func _safe_place() -> Vector2:
	if not runs:
		return super()
	var tile := GameData.TILE
	var at := Vector2i((int(position.x) / tile) * tile + tile / 2, (GameRoad.HIGH - 2) * tile)
	while not range(-1, 7).all(func(i: int) -> bool: return _plain(Vector2i(at.x + i * tile, at.y))):
		at.x += tile
	return at


## Ground, and nothing on it.
func _plain(at: Vector2i) -> bool:
	var over := Rect2i(at.x - 2, at.y - size.y, 4, size.y)
	return ActWorld.solid(Rect2i(at.x - 2, at.y + 2, 4, 4)) and not ActWorld.solid(over) and not ActWorld.spikes(over)


func _low_pace() -> float:
	return pace() if runs else super()


## A blow does not stop him.
func _lunge(busy: bool) -> float:
	return pace() if runs else super(busy)
