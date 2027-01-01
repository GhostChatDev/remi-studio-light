extends TestKit
## Words that two kits share without knowing each other. No kit names a class of another, so only here can one see that they agree.


class Doll extends Node2D:
	signal moved(what: String, how: Dictionary)


func run() -> void:
	await _picture()
	_words()


## The picture of the action kit and the ear of the sound kit.
func _picture() -> void:
	var view := ActPixelView.new(Vector2i(480, 270))
	root.add_child(view)
	var cam := Camera2D.new()
	view.world.add_child(cam)
	cam.position = Vector2(5000, 300)
	cam.force_update_scroll()
	await frames(2)
	var middle := root.get_visible_rect().size * 0.5
	check(view.small.is_in_group(SndBox.PICTURE), "ActPixelView is in the group '%s'" % SndBox.PICTURE)
	check((SndBox.heard_at(cam.position) as Vector2).distance_to(middle) < 4.0, "what stands in the middle of its picture is heard in the middle of the window, far into the room too: %s" % SndBox.heard_at(cam.position))
	view.free()


## The feel kit has colours for grounds and materials, the sound kit has sounds. Whoever writes a word gets both.
func _words() -> void:
	var foe := ActFoe.make("walker", {"hp": 9, "material": "wood"})
	check(SndLayers.made_of(foe) == "wood", "a foe says once what it is made of: `material` in its data")
	foe.free()
	if not ResourceLoader.exists("res://kit/feel/fx_style.gd"):
		print("NOT CHECKED: the words of the feel kit, it is not here")
		return
	var style: Resource = load("res://kit/feel/fx_style.gd").new()
	for pair: Array in [["ground", style.dust, SndLayers.GROUNDS], ["material", style.debris, SndLayers.MATERIALS]]:
		check(_sorted(pair[1].keys()) == _sorted(pair[2]), "every %s has both, colours and a sound: %s" % [pair[0], pair[2]])
	check(style.get_script().get_script_constant_map().get("SAME") == SndLayers.SAME, "and other words mean the same in both")


func _sorted(words: Array) -> Array:
	var out := words.duplicate()
	out.sort()
	return out
