extends SceneTree
## What is wrong with a place, in plain sentences, without a screen. Ends with 1 when something is.
##   godot --headless -s res://kit/world/tools/check.gd -- place=res://art/meadow          more places: place=a,b
## Holes, walls nobody can climb, ledges out of reach, things that float, the same thing twice in one picture, memory, slips in the files.
## Do people stand out? That needs a screen:  walk.gd ... contrast

func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var folders := "res://kit/world/places/meadow,res://kit/world/places/village,res://kit/world/places/tower"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("place="):
			folders = a.substr(6)
	var bad := 0
	for folder in folders.split(",", false):
		if not "/" in folder:
			folder = "res://kit/world/places/" + folder
		var place := WldPlace.open(root, folder)
		var wrong: Array[String] = place.told.duplicate()
		wrong.append_array(WldSee.check(place.ground, place.book))
		wrong = WldPlace.once(wrong)
		print("%s: %.1f MB of pictures, %d px wide, %s" % [folder, place.book.bytes / 1048576.0, place.level.wide, "nothing wrong found" if wrong.is_empty() else "%d to mend" % wrong.size()])
		for sentence in wrong:
			print("  - " + sentence)
		bad += wrong.size()
		place.free()
	quit(1 if bad > 0 else 0)
