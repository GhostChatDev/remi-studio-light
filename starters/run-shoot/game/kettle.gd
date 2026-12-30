class_name GameKettle
extends GameFoe
## Everything small that boils: the kettle (f), the one that flies (y), the stove that charges (r). Numbers: FOE in data.gd, FOES in kitchen.gd.

static func make_sort(letter: String, place_: Vector2) -> GameKettle:
	var own: Dictionary = GameKitchen.FOES.get(letter, {})
	var data_: Dictionary = GameData.FOE.merged(own, true)
	for part: String in ["hp", "damage"]:
		if own.has(part):
			data_[part] = maxi(roundi(own[part] * GameData.FOE[part]), 1)
	data_.pattern = GameKitchen.pattern(data_.pattern)
	var f := GameKettle.new()
	f.setup(data_.kind, (KINDS[data_.kind] as Dictionary).duplicate(true))
	f.scaled(GameData.feel().tall())                       # the kinds are written for small heroes: now for ours
	f.setup(f.kind, f.data.merged(data_, true))            # and our own numbers in px of this picture
	SprSkin.wear(f, SprSheet.open(art(own.get("look", "foe"))))
	SndLayers.listen(f, {"as": "foe", "material": "metal"})
	f.position = place_
	f.died.connect(func(_foe: ActFoe) -> void:
		ActStep.freeze(8)
		ActJuice.shake(0.45))
	return f


## The sheets lie beside the pictures of the place.
static func art(look: String) -> String:
	return GameData.PLACE.get_base_dir().path_join(look)


static func _static_init() -> void:
	ActPattern.extra["spit"] = _spit


## Sparks in a flat line, one after the other, always at the same height: so one can learn to jump over them or to duck.
static func _spit(a: ActFoe, p: Dictionary, step: int) -> bool:
	a.vel.x = 0.0
	a.fall_and_move()
	var every: int = p.get("every", 13)
	if step % every == 0 and ActShots.current != null:
		var shot: Dictionary = {"damage": a.data.damage, "owner": a}.merged(p.get("shot", {}), true)
		ActShots.current.fire(a.hurt.team, spout(a), Vector2(a.facing * float(shot.get("speed", 4.0)), 0), shot)
		a.fired.emit(p.type)
	return step >= (int(p.get("shots", 3)) - 1) * every


static func spout(a: ActFoe) -> Vector2:
	return a.position + Vector2(a.facing * (a.size.x / 2 + 10), -int(a.data.pattern.get("high", 50)))


func muzzle() -> Vector2:
	return spout(self) if data.pattern.type == "spit" else super()


## While the stove runs its legs go round.
func state() -> Dictionary:
	var s := super()
	if st == "attack" and pattern.get("type") == "charge":
		s.merge({"clip": "rush", "phase": "loop", "t": fmod(t / 16.0, 1.0)}, true)
	return s
