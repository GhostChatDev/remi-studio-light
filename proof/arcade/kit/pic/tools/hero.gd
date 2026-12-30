extends SceneTree
## From a pack of painted pieces to a hero that moves. Needs no screen. From the project folder:
##   godot --headless -s kit/pic/tools/hero.gd -- pack=res://art/hero                                    only looks: is the pack whole?
##   godot --headless -s kit/pic/tools/hero.gd -- pack=res://art/hero out=art/hero_px pixel=72           a pixel hero: art/hero_px.png and .json
##   godot --headless -s kit/pic/tools/hero.gd -- pack=res://art/hero out=art/hero_300 painted=300       painted pictures: slow, name only the clips you need
## clips=idle,run,sword_1: only these. In the game the painted hero needs no baking: PicSkin.wear(hero, "res://art/hero").


func _init() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.trim_prefix(a.get_slice("=", 0) + "=")
	if not o.has("pack"):
		_end("HERO: pack=<folder with pack.json>, then out=<sheet> pixel=72 or painted=300", 1)
		return
	var start := Time.get_ticks_msec()
	var pack := PicPack.open(o.pack)
	for said in pack.problems + pack.notes:
		printerr("HERO: " + said)
	if not pack.is_whole():
		_end("HERO: this pack can't be used yet", 1)
		return
	if not o.has("out"):
		_end("HERO: the pack is good: %s" % ", ".join(pack.pieces.keys()), 0)
		return
	var clips := (o.get("clips", ",".join(DrwMoves.ALL.keys())) as String).split(",", false)
	for clip in clips:
		if not DrwMoves.ALL.has(clip):
			_end("HERO: no move '%s', only: %s" % [clip, ", ".join(DrwMoves.ALL.keys())], 1)
			return
	var made := PicBake.bake(pack, {"clips": clips}.merged({"painted": float(o.painted)} if o.has("painted") else {"pixel": float(o.get("pixel", "72"))}))
	for said: String in made.problems + made.notes:
		printerr("HERO: " + said)
	var error := SprBake.save(made, o.out)
	var n := 0
	for clip: String in made.json.clips:
		for phase: String in made.json.clips[clip]:
			n += made.json.clips[clip][phase].size()
	_end("HERO: %s.png %s, %d pictures of %d moves, %d colours (%.1f s)" % [o.out, made.image.get_size(), n, clips.size(), made.json.get("palette", []).size(), (Time.get_ticks_msec() - start) / 1000.0], int(error != OK or not made.problems.is_empty()))


func _end(says: String, code: int) -> void:
	if code == 0:
		print(says)
	else:
		printerr(says)
	quit(code)
