extends SceneTree
## Shows a place in every art: the same moment of a fight, again and again. It needs a screen (or xvfb-run).
##   godot --rendering-driver opengl3 --fixed-fps 60 -s res://kit/art/tools/arts.gd -- place=meadow out=/tmp/arts            one sheet: the usual look and all arts
##   ... place=res://art/village at=2600 hero=res://art/remi list=res://data/hero.json feel=res://game/remi_feel.gd hour=20 out=/tmp/arts
##   ... arts=ink,mine full             one whole picture for each art instead of the sheet
##   ... arts=ink face                  the face of the hero, near
##   ... contrast                       does everybody stand out as well as in the usual look? (WldSee.stands_out)
##   ... film until=21                  the art changes every four seconds while he runs and fights: jpg pictures, 30 for a second of play, and the line for ffmpeg
##   ... speed                          how long a picture takes in each art, compared with the usual look on this computer, and what the art needs of memory
## More: weather=rain   foes=nibbler,lancer   nth=2 (the second blow that lands)   steps=0 (no fight: they stand there)   wide=960 (px of one picture of the sheet)

const ORDER: Array = ["ink", "paper", "lantern", "block", "water", "gouache", "chalk"]
const ZOOM: float = 2.0                         # how much nearer the face is
const Stage: Script = preload("art_stage.gd")

var opt: Dictionary = {"place": "meadow", "out": "user://arts", "at": "1500", "hour": "12", "nth": "1", "wide": "960", "foes": "nibbler,lancer,hulk", "arts": "", "name": ""}
var stage: RefCounted
var way: int = 1                                # where he runs to in the film


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.substr(a.find("=") + 1) if "=" in a else "1"
	_go.call_deferred()


func _go() -> void:
	var arts: Array[String] = []
	arts.assign(Array(String(opt.arts).split(",")) if opt.arts != "" else [""] + ORDER + Array(ArtLook.names()).filter(func(n: String) -> bool: return not n in ORDER))
	DirAccess.make_dir_recursive_absolute(opt.out)
	stage = Stage.new()
	var how := opt.duplicate()
	how["at"] = float(opt.at)
	await stage.build(self, how)
	if opt.has("face"):
		await _faces(arts)
		quit()
		return
	if opt.has("film"):
		await _film(arts)
		quit()
		return
	var x := float(opt.at) + 330.0
	for who in String(opt.foes).split(",", false):
		stage.foe(who, x)
		x += 230.0
	if opt.has("speed"):
		await _speed(arts)
		quit()
		return
	if opt.has("steps"):
		await stage.steps(maxi(int(opt.steps), 30))
	else:
		await stage.steps(20)
		stage.fight.play("mixed")
		if not await stage.moment(1200, int(opt.nth)):
			print("ART: no blow landed in that time, this is just how they stand")
	paused = true
	var pictures: Array[Image] = []
	for hour in String(opt.hour).split(","):
		stage.place.hour = float(hour)
		for word in arts:
			await show_in(word)
			var img: Image = await stage.picture()
			pictures.append(img)
			if opt.has("full"):
				_save(img, "%s%s_%s" % [opt.name, title(word), hour])
			if opt.has("contrast"):
				await _contrast(word, hour, img)
	if not opt.has("full"):
		await _sheet(pictures, arts)
	quit()


static func title(word: String) -> String:
	return word if word != "" else "usual"


## Another art while everything stands still.
func show_in(word: String) -> void:
	var look := ArtLook.put(stage.view.world, word)
	stage.place._follow()
	stage.same_bits(look)
	if look != null:
		look._follow()
		for sentence in look.told:
			print("ART: %s: %s" % [word, sentence])
	for i in 2:
		await process_frame


func _save(img: Image, name_: String) -> void:
	var file := String(opt.out).path_join(name_ + ".png")
	img.save_png(file)
	print("ART: " + file)


## All pictures on one page, with their names.
func _sheet(pictures: Array[Image], arts: Array[String]) -> void:
	var wide := int(opt.wide)
	var high := wide * 9 / 16
	var cols := 1 if pictures.size() == 1 else (2 if pictures.size() <= 4 else (4 if pictures.size() in [7, 8] else 3))
	var rows := ceili(pictures.size() / float(cols))
	var v := SubViewport.new()
	v.size = Vector2i(cols * (wide + 16) + 16, rows * (high + 58) + 16)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var back := ColorRect.new()
	back.color = Color("f2ede2")
	back.size = v.size
	v.add_child(back)
	for i in pictures.size():
		var at := Vector2(16 + (i % cols) * (wide + 16), 16 + (i / cols) * (high + 58))
		var small := pictures[i].duplicate() as Image
		small.resize(wide, high, Image.INTERPOLATE_LANCZOS)
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(small)
		t.position = at
		v.add_child(t)
		var word := arts[i % arts.size()]
		var l := Label.new()
		l.text = "the usual look" if word == "" else "%s:  %s" % [word, ArtBook.open(ArtLook.file_of(word)).name]
		l.position = at + Vector2(2, high + 6)
		l.add_theme_font_size_override("font_size", 24)
		l.add_theme_color_override("font_color", Color("2a2622"))
		v.add_child(l)
	for i in 3:
		await RenderingServer.frame_post_draw
	_save(v.get_texture().get_image(), opt.name + "arts")


func _faces(arts: Array[String]) -> void:
	var hero: ActBody = stage.hero
	hero.skin.body.sharp = 3.0
	hero.skin.body.fit()
	await stage.steps(60)
	paused = true
	var head: Vector2 = hero.position - stage.place.corner - Vector2(0, hero.skin.tall * 0.70)
	stage.view.small.canvas_transform = Transform2D(0.0, Vector2.ONE * ZOOM, 0.0, Vector2(960, 540) - head * ZOOM) * stage.view.small.canvas_transform
	for word in arts:
		await show_in(word)
		_save((await stage.picture()).get_region(Rect2i(480, 270, 960, 540)), "%s%s_face" % [opt.name, title(word)])


## seconds=4 for each art, the first one half as long. New foes wait ahead; at the end of the land he turns round. until=21: the day goes on to that hour. only=ink,chalk: paints only their part of it again. dry: nothing is drawn, it only tells where he goes.
func _film(arts: Array[String]) -> void:
	var each := int(float(opt.get("seconds", "4")) * 60.0)
	var kinds: PackedStringArray = String(opt.foes).split(",", false)
	var land: float = stage.place.level.wide
	var all := each * arts.size() - each / 2
	var step := 0
	var n := 0
	var many := 0
	var bot: RefCounted = stage.fight.play("mixed", int(opt.get("seed", "3")))
	stage.hero.control = func() -> int: return _runs_on(bot)
	for i in arts.size():
		var look := ArtLook.put(stage.view.world, arts[i])
		for one in stage.usual:
			one.visible = look == null
		var seen: bool = not opt.has("dry") and (not opt.has("only") or title(arts[i]) in String(opt.only).split(","))
		for t in (each / 2 if i == 0 else each):
			RenderingServer.render_loop_enabled = t % 2 == 0 and seen                # every second step is seen
			await physics_frame
			step += 1
			if opt.has("until"):
				stage.place.hour = lerpf(float(opt.hour), float(opt.until), step / float(all))
			var x: float = stage.hero.position.x
			way = -1 if x > land - 700.0 else (1 if x < 700.0 else way)
			var there := x + way * 760.0
			if _ahead(1500.0).is_empty() and there > 200.0 and there < land - 200.0:
				for k in 1 + many % 2:
					var f: Node2D = stage.foe(kinds[many % kinds.size()], there - way * 130.0 * k)
					f.hp = ceili(f.hp * float(opt.get("tough", "0.5")))
					many += 1
			if t % 2 == 0:
				if seen:
					await RenderingServer.frame_post_draw
					(stage.view.small.get_texture().get_image() as Image).save_jpg("%s/film_%04d.jpg" % [opt.out, n], 0.93)
				n += 1
			if opt.has("dry") and t % 30 == 0:
				print("ART: %s %4.1f s: he is at %d, %s, foe %d" % [title(arts[i]), t / 60.0, stage.hero.position.x, stage.hero.st, many])
	RenderingServer.render_loop_enabled = true
	print("ART: %d pictures. ffmpeg -framerate 30 -i %s/film_%%04d.jpg -c:v libx264 -crf 19 -pix_fmt yuv420p arts.mp4" % [n, opt.out])


func _ahead(far: float) -> Array:
	return stage.foes.filter(func(f: Variant) -> bool: return is_instance_valid(f) and f.hp > 0 and (f.position.x - stage.hero.position.x) * way > -260.0 and (f.position.x - stage.hero.position.x) * way < far)


## He runs to the right until somebody stands before him; then he fights.
func _runs_on(bot: RefCounted) -> int:
	if not _ahead(330.0).is_empty():
		return bot.call("bits")
	var stuck: bool = stage.hero.on_floor and stage.hero.wall_near(way) and stage.hero.vel.x == 0.0
	return (ActInput.RIGHT if way > 0 else ActInput.LEFT) | (ActInput.JUMP if stuck and Engine.get_physics_frames() % 40 < 20 else 0)


## Turn by turn, so that a computer that is busy with something else is unfair to all of them alike. The middle time counts.
func _speed(arts: Array[String]) -> void:
	var times := {}
	var bytes := {}
	await stage.steps(30)
	for turn in 3:
		print("ART: turn %d of 3" % (turn + 1))
		for word in arts:
			var look := ArtLook.put(stage.view.world, word)
			bytes[word] = look.bytes() if look != null else 0
			for i in 3:
				await RenderingServer.frame_post_draw
			for i in 7:
				var from := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				times.get_or_add(word, []).append((Time.get_ticks_usec() - from) / 1000.0)
	var usual := 0.0
	for word in arts:
		var all: Array = times[word]
		all.sort()
		var mid: float = all[all.size() / 2]
		usual = mid if usual == 0.0 else usual
		print("ART: %-8s %6.1f ms a picture, %.2f times the first, %.1f MB more" % [title(word), mid, mid / usual, bytes[word] / 1048576.0])


## How much each of them stands out from what is behind him, in this art.
func _contrast(word: String, hour: String, with: Image) -> void:
	var people: Array = [["hero", stage.hero]]
	for i in stage.foes.size():
		if is_instance_valid(stage.foes[i]):
			people.append([String(opt.foes).get_slice(",", i), stage.foes[i]])
	for one: Array in people:
		var who: Node2D = one[1]
		who.visible = false
		var bare: Image = await stage.picture()
		who.visible = true
		var at: Vector2 = who.position - stage.place.corner
		var got := WldSee.stands_out(with, bare, Rect2i(Vector2i(at) - Vector2i(170, 270), Vector2i(340, 290)))
		print("ART: %s %s h: %s %.3f" % [title(word), hour, one[0], got.by])
