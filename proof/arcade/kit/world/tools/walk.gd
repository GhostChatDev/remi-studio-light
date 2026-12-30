extends SceneTree
## Shows a place with people in it: pictures at some spots, a walk from one end to the other, or a fight. It needs a screen (or xvfb-run).
##   godot --rendering-driver opengl3 --fixed-fps 60 -s res://kit/world/tools/walk.gd -- place=meadow at=600,2700,4900 out=/tmp/shots
##   ... place=meadow walk out=<folder>        the hero runs through; with --write-movie walk.avi before the -s it becomes a film
##   ... place=meadow look at=400,1700,2900     she walks slowly to each of these spots, stops there and looks; for a film that shows the place (stops=2.5 seconds each)
##   ... place=<folder> dark=8 at=1500          she goes slowly along while all lamps go out, one after the other, in so many seconds; from= x where it begins
##   ... place=meadow fight=20                 so many seconds of a fight (needs kit combo)
## Word `sound`: steps and blows are heard in the film (with kit sound).
## More: hour=20 weather=rain wind=0.8 calm smaller=2 contrast (do figures stand out?) six (six foes at each spot) hours=19.5,20.4,21 (each spot at each of these hours) signs (the painted ones, wld_signs.gd) nobody (no figures) alone (no foes) lamps=out day=24 (a whole day in so many seconds) seconds=20 name=dusk wear=res://art/hero (another painted figure for her)
## A room is the folder in the folder: place=res://places/meadow/ditch
## place= takes a name in kit/world/places or a whole res:// folder.

const LAYERS: String = "res://kit/sound/snd_layers.gd"
const COMBO: String = "res://kit/combo/cmb_scene.gd"
const PAINT: String = "res://kit/paint/pnt_skin.gd"
const CAST: String = "res://kit/paint/cast/"
const SIX: Array = [["nibbler", 300], ["lancer", 470], ["hulk", 660], ["nibbler", -300], ["lancer", -470], ["flitter", -160]]      # px from her
const FOES: Dictionary = {"nibbler": "grunt", "lancer": "slinger", "hulk": "plated", "flitter": "flitter"}      # painted figure -> kind of foe

var opt: Dictionary = {"place": "meadow", "out": "user://world", "seconds": "24", "name": ""}
var view: ActPixelView
var place: WldPlace
var fight: RefCounted = null
var hero: ActBody
var bits: int = 0
var foes: Array = []                   # may be freed at any time: a foe can fall into a hole
var stood: Array[float] = []           # x of each, while it was there


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.substr(a.find("=") + 1) if "=" in a else "1"
	_go.call_deferred()


func _go() -> void:
	ActInput.setup()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1920, 1080)
	view = ActPixelView.new(Vector2i(1920, 1080))
	root.add_child(view)
	await process_frame
	var folder: String = opt.place if opt.place.is_absolute_path() else "res://kit/world/places/" + opt.place
	var options := {}
	for word: String in ["hour", "wind"]:
		if opt.has(word):
			options[word] = float(opt[word])
	if opt.has("weather"):
		options.weather = opt.weather
	if opt.has("lamps"):
		options.lamps = opt.lamps != "out"
	options.calm = opt.has("calm")
	options.smaller = int(opt.get("smaller", "1"))
	var t := Time.get_ticks_msec()
	place = WldPlace.open(view.world, folder, options)
	print("WORLD: %s ready in %d ms, %.1f MB of pictures" % [opt.place, Time.get_ticks_msec() - t, place.book.bytes / 1048576.0])
	for sentence in place.told:
		print("WORLD: " + sentence)
	if opt.has("day"):
		place.pass_time(float(opt.day))
	_people()
	if opt.has("signs"):
		WldSigns.over(place)
	DirAccess.make_dir_recursive_absolute(opt.out)
	if opt.has("fight"):
		await _fight(float(opt.fight))
	elif opt.has("look"):
		await _look_round()
	elif opt.has("dark"):
		await _dark(float(opt.dark))
	elif opt.has("walk"):
		await _walk(float(opt.seconds))
	elif opt.has("day"):
		await _stay(float(opt.day))
	else:
		await _shots()
	quit()


## One spot for a while, for a film of the day.
func _stay(seconds: float) -> void:
	var x := float(String(opt.get("at", "2700")).get_slice(",", 0))
	hero.place(Vector2(x, place.ground.stands(x, -100000)))
	ActWorld.camera.follow(hero)
	for i in int(seconds * 60):
		await physics_frame


func _people() -> void:
	if ResourceLoader.exists(COMBO):
		fight = load(COMBO).call("make", view.world, place.ground, {})
		hero = fight.hero
		hero.control = func() -> int: return bits
	else:
		var h := ActHero.new()
		view.world.add_child(h)
		h.place(place.ground.spawn("P"))
		hero = h
		var cam := ActCamera.new()
		view.world.add_child(cam)
		cam.follow(h)
	if opt.has("nobody"):
		hero.visible = false
		for word: String in ["mote", "show", "counter"]:
			if fight != null and fight.get(word) is CanvasItem:
				fight.get(word).visible = false
	else:
		_dress(hero, opt.get("wear", "kesra"))
		if fight != null and fight.mote != null:
			_dress(fight.mote, "mote")
	_hear(hero, {})


func _hear(who: Node2D, style: Dictionary) -> void:
	if opt.has("sound") and ResourceLoader.exists(LAYERS):
		load(LAYERS).call("listen", who, style)


func _dress(who: Node2D, name_: String) -> void:
	var folder := name_ if name_.is_absolute_path() else CAST + name_
	if ResourceLoader.exists(PAINT) and DirAccess.dir_exists_absolute(folder):
		load(PAINT).call("wear", who, folder)


func _foe(which: String, x: float) -> void:
	if fight == null or opt.has("nobody") or opt.has("alone"):
		return
	var f: Node2D = fight.foe(FOES[which], Vector2(x, place.ground.stands(x, -WldGround.NOTHING)))
	foes.append(f)
	stood.append(x)
	_dress(f, which)
	_hear(f, {"as": "foe"})


func _shots() -> void:
	var n := 0
	var spots: Array = []                                       # [x, hour]
	for part in String(opt.get("at", "600,2700,4900")).split(","):
		for h in String(opt.get("hours", "-1")).split(","):
			spots.append([float(part), float(h)])
	for spot: Array in spots:
		n += 1
		var x: float = spot[0]
		if spot[1] >= 0.0:
			place.hour = spot[1]
		hero.place(Vector2(x, place.ground.stands(x, float(opt.get("from", -100000)))))
		hero.facing = 1
		for f in foes:
			if is_instance_valid(f):
				f.queue_free()
		foes.clear()
		stood.clear()
		for one: Array in SIX if opt.has("six") else [["nibbler", 420], ["lancer", 640]]:
			_foe(one[0], x + one[1])
		ActWorld.camera.follow(hero)
		RenderingServer.render_loop_enabled = false           # nobody looks while they settle
		for i in 70:
			await physics_frame
		RenderingServer.render_loop_enabled = true
		await physics_frame
		await physics_frame
		await RenderingServer.frame_post_draw
		_save("%s_%s%d" % [opt.place.get_file(), opt.name + "_" if opt.name != "" else "", n])
		if opt.has("contrast"):
			var when := "x %d" % int(x) + (" at %s h" % spot[1] if spot[1] >= 0.0 else "")
			if opt.has("six"):
				await _contrast_of_all(when, x)
				continue
			await _contrast(hero, when + ", the hero", x)
			for i in foes.size():
				await _contrast(foes[i], when + ", a foe", stood[i])


## How much a figure stands out from what is behind it: brightness of its px against a ring around it; and is it hidden by what stands before the play? The words are for people.
func _contrast(who: Variant, name_: String, x: float) -> void:
	if opt.has("nobody"):
		return
	var fell := WldSee.gone(who, place.ground, x)
	if fell != "":
		print("WORLD: %s: %s" % [name_, fell])
		return
	paused = true
	var with := await _look()
	who.visible = false
	var bare := await _look()
	for n in _before():
		n.visible = false
	var free_bare := await _look()
	who.visible = true
	var free := await _look()
	for n in _before():
		n.visible = true
	paused = false
	var box := Rect2i(Vector2i(who.position - place.corner) - Vector2i(170, 270), Vector2i(340, 290))
	var part := WldSee.seen(with, bare, free, free_bare, box)
	if part < WldSee.HIDDEN:
		var by := ""
		for f in place.fronts:
			if f.box.grow(60).has_point(who.position - Vector2(0, 40)):
				by = "hidden by %s at %d, move it or put it back" % [f.id, f.x]
		print("WORLD: %s: %s: only %d %% is seen" % [name_, by if by != "" else "hidden by the layer before the eye", int(part * 100)])
		return
	print("WORLD: %s: %s, %d %% is seen" % [name_, WldSee.stands_out(with, bare, box).words, int(part * 100)])


## The same for a whole fight, quicker: only how much each stands out, not how much of it is hidden.
func _contrast_of_all(when: String, x: float) -> void:
	paused = true
	var all := await _look()
	for i in foes.size() + 1:
		var who: Variant = hero if i == 0 else foes[i - 1]
		var name_ := when + (", the hero" if i == 0 else ", a foe")
		var fell := WldSee.gone(who, place.ground, x if i == 0 else stood[i - 1])
		if fell != "":
			print("WORLD: %s: %s" % [name_, fell])
			continue
		who.visible = false
		var bare := await _look()
		who.visible = true
		print("WORLD: %s: %s" % [name_, WldSee.stands_out(all, bare, Rect2i(Vector2i(who.position - place.corner) - Vector2i(170, 270), Vector2i(340, 290))).words])
	paused = false


func _look() -> Image:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return view.small.get_texture().get_image()


## What stands before the play: the front things and the layer before the eye.
func _before() -> Array:
	var out: Array = place.fronts.map(func(f: Dictionary) -> CanvasItem: return f.node)
	for s: Array in place.sheets:
		if s[2] > 1.0:
			out.append(s[0])
	return out


func _save(name_: String) -> void:
	var img := view.small.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var file := String(opt.out).path_join(name_ + ".png")
	img.save_png(file)
	print("WORLD: " + file)


## Slowly to each spot, then a rest there. It takes as long as it takes.
func _look_round() -> void:
	var spots := Array(String(opt.get("at", "600,1900,3300")).split(",")).map(func(s: String) -> float: return float(s))
	hero.place(Vector2(spots[0], place.ground.stands(spots[0], -100000)))
	ActWorld.camera.follow(hero)
	var slow := float(opt.get("pace", "0.5"))
	for i in spots.size():
		await _go_to(spots[i], slow)
		bits = 0
		for k in int(float(opt.get("stops", "2.5")) * 60):
			await physics_frame


func _go_to(x: float, pace: float) -> void:
	var usual: float = hero.feel.run_speed
	hero.feel.run_speed = usual * pace
	var stuck := 0
	var jumped := false
	for i in 60 * 30:
		if absf(x - hero.position.x) < 12.0:
			break
		var way := signf(x - hero.position.x)
		bits = ActInput.RIGHT if way > 0 else ActInput.LEFT
		var next: float = hero.position.x + way * (hero.size.x * 0.5 + 30)
		var hole := place.ground.stands(next, hero.position.y - 71) == WldGround.NOTHING        # ground, planks or a ledge under the next step
		if hero.on_floor and (hole or hero.position.y - place.ground.top(next) > 70 or stuck > 14):
			bits |= ActInput.JUMP
			hero.feel.run_speed = usual                      # over a hole or up a step she needs her whole speed
		elif hero.on_floor:
			hero.feel.run_speed = usual * pace
		elif jumped:
			bits |= ActInput.JUMP                             # held while she flies
		jumped = bits & ActInput.JUMP != 0
		var was := hero.position.x
		await physics_frame
		stuck = stuck + 1 if absf(hero.position.x - was) < 0.5 else 0
	hero.feel.run_speed = usual


## All lamps burn for a while; then they go out along the way while she walks, and the dark is left alone for a while.
func _dark(seconds: float) -> void:
	var spots := String(opt.get("at", "1500,3000")).split(",")
	var x := float(spots[0])
	hero.place(Vector2(x, place.ground.stands(x, -100000)))
	ActWorld.camera.follow(hero)
	for i in 180:
		await physics_frame
	place.lamps_on(false, seconds, float(opt.get("from", "nan")) if opt.has("from") else NAN)
	await _go_to(float(spots[spots.size() - 1]), float(opt.get("pace", "0.4")))
	bits = 0
	while place.lights.stirs:
		await physics_frame
	for i in 150:
		await physics_frame


func _walk(seconds: float) -> void:
	var stuck := 0
	for i in int(seconds * 60):
		bits = ActInput.RIGHT
		var x := hero.position.x
		var ahead := place.ground.top(x + hero.size.x + 40)
		if ahead == WldGround.NOTHING or hero.position.y - ahead > 70 or stuck > 3:
			bits |= ActInput.JUMP
		if i % 260 > 200 and i % 20 < 3 and hero.on_floor:
			bits |= ActInput.ATTACK
		await physics_frame
		stuck = stuck + 1 if absf(hero.position.x - x) < 0.5 else 0
		if hero.position.x > place.level.wide - 160:
			break


func _fight(seconds: float) -> void:
	var x := hero.position.x
	if opt.has("at"):
		x = float(opt.at)
		hero.place(Vector2(x, place.ground.stands(x, -100000)))
		ActWorld.camera.follow(hero)
	for i in FOES.size():
		_foe(FOES.keys()[i], x + 480 + i * 190)
	fight.play("mixed")
	for i in int(seconds * 60):
		await physics_frame
		foes = foes.filter(func(f: Variant) -> bool: return is_instance_valid(f))
		if i % 60 == 0 and foes.size() < 2:
			for k in 3:
				_foe(FOES.keys()[k], hero.position.x + (760 if k % 2 == 0 else -760))
		if opt.has("shots") and i % int(opt.shots) == int(opt.shots) - 1:
			await RenderingServer.frame_post_draw
			_save("%s_fight_%d" % [opt.place.get_file(), i])
