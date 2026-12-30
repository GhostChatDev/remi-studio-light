class_name GameGuard
extends GameFoe
## Everyone who lives in the castle: the walker (f) and the one that flies (y). Numbers: FOE in data.gd, FOES in halls.gd.


static func make_sort(letter: String, place_: Vector2) -> GameGuard:
	var own: Dictionary = GameHalls.FOES.get(letter, {})
	var data_: Dictionary = GameData.FOE.merged(own, true).duplicate(true)
	data_.hp = GameHalls.times("foes", GameData.FOE.hp * float(own.get("hp", 1.0)))
	data_.damage = GameHalls.times("harm", GameData.FOE.damage * float(own.get("damage", 1.0)))
	if data_.get("flies", false):
		data_.pattern.speed *= GameHalls.TIMES.flyers
	var f := GameGuard.new()
	f.setup(data_.kind, (KINDS[data_.kind] as Dictionary).duplicate(true))
	f.scaled(GameData.feel().tall())                       # the kinds are written for small heroes: now for ours
	f.setup(f.kind, f.data.merged(data_, true))            # and our own numbers in px of this picture
	SprSkin.wear(f, SprSheet.open(art(own.get("look", "foe"))))
	SndLayers.listen(f, {"as": "foe"})
	f.position = place_
	f.rest_left = GameHalls.CALM
	f.died.connect(func(_foe: ActFoe) -> void:
		ActStep.freeze(10)
		ActJuice.shake(0.5))
	return f


## The sheets lie beside the pictures of the place.
static func art(look: String) -> String:
	return GameData.PLACE.get_base_dir().path_join(look)
