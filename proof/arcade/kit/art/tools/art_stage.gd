extends RefCounted
## A place with a hero and foes in it, for the tools of this kit: one moment of a fight that can be looked at again and again in other arts.
##   var s = Stage.new(); await s.build(tree, {"place": "meadow", "hero": "res://kit/paint/cast/kesra", "at": 1500.0})

const COMBO: String = "res://kit/combo/cmb_scene.gd"
const SIGNS: String = "res://kit/world/wld_signs.gd"
const CAST: String = "res://kit/paint/cast/"
const FOES: Dictionary = {"nibbler": "grunt", "lancer": "slinger", "hulk": "plated", "flitter": "flitter"}      # painted figure -> kind of foe

var tree: SceneTree
var view: ActPixelView
var place: WldPlace
var fight: RefCounted = null
var hero: ActBody
var foes: Array = []
var bits: int = 0
var juice: Array = []                  # [step, what, at, weight, dir]: what the hits have asked for, so that every art can paint it
var usual: Array[CanvasItem] = []      # what paints it in the usual look
var signs: Node = null                 # painted warnings and numbers of kit world, in the usual look and in every art
var _hot: Array = []                   # the sparks of the usual look in them, while an art paints its own
var _hit: int = -99                    # step of the last blow that landed
var _told: int = -99
var _still: int = 0


func build(of: SceneTree, opt: Dictionary) -> void:
	tree = of
	ActInput.setup()
	tree.root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	tree.root.size = Vector2i(1920, 1080)
	view = ActPixelView.new(Vector2i(1920, 1080))
	tree.root.add_child(view)
	await tree.process_frame
	var folder: String = opt.place if String(opt.place).is_absolute_path() else "res://kit/world/places/" + String(opt.place)
	place = WldPlace.open(view.world, folder, {"hour": float(opt.get("hour", 12.0)), "weather": opt.get("weather", "clear"), "wind": 0.5})
	if ResourceLoader.exists(COMBO):
		var how := {"feel": false}
		if opt.has("list"):
			how["list"] = load("res://kit/combo/cmb_list.gd").call("open", opt.list)
		fight = load(COMBO).call("make", view.world, place.ground, how)
		hero = fight.hero
		hero.control = func() -> int: return bits
		PntSkin.wear(fight.mote, CAST + "mote")
	else:
		var h := ActHero.new()
		view.world.add_child(h)
		h.place(place.ground.spawn("P"))
		hero = h
		var cam := ActCamera.new()
		view.world.add_child(cam)
		cam.follow(h)
	var skin := PntSkin.wear(hero, opt.get("hero", CAST + "kesra"))
	if opt.has("feel"):
		usual.append(load(opt.feel).call("wear", hero, skin))
	if ResourceLoader.exists(SIGNS):
		signs = load(SIGNS).call("over", place, {"counter": false})
		await tree.physics_frame
	_listen()
	hero.place(Vector2(float(opt.at), place.ground.stands(float(opt.at), -100000)))
	hero.facing = 1
	ActWorld.camera.follow(hero)


## Writes down what a hit asks for and hands it on to whoever painted it until now.
func _listen() -> void:
	var j := ActJuice.current
	if j == null:
		return
	j.numbers = signs != null
	var had := j.painter
	var ear := [Callable()]
	ear[0] = func(what: String, at: Vector2, weight: int, dir: Vector2) -> void:
		juice.append([Engine.get_physics_frames(), what, at, weight, dir])
		if had.is_valid():
			had.call(what, at, weight, dir)
			return
		var push := [j.trauma, j.kick]
		j.painter = Callable()
		if what == "hit":
			ActJuice.hit(at, weight, dir)
		else:
			ActJuice.dust(at, dir.x)
		j.trauma = push[0]
		j.kick = push[1]
		j.painter = ear[0]
	j.painter = ear[0]
	if not had.is_valid():
		usual.append(j)


## The same sparks and the same dust, painted by the art that is on now.
func same_bits(look: ArtLook) -> void:
	for one in usual:
		one.visible = look == null
	if signs != null:
		var over: Array = signs.bits.over
		over.append_array(_hot)
		_hot.clear()
		if look != null:
			_hot = over.filter(func(b: Object) -> bool: return b.kind in [6, 7])        # the glow and the sparks of a hit
			for b: Object in _hot:
				over.erase(b)
		signs.bits.queue_redraw()
	if look == null:
		return
	look.bits.bits.clear()
	look.bits._dice.seed = 5
	var now := _still if _still > 0 else Engine.get_physics_frames()
	for t in range(now - 30, now + 1):
		look.bits.step()
		for one in juice:
			if one[0] == t and (one[1] == "hit" or signs == null):
				look.bits._draws(one[1], one[2], one[3], one[4])
	look.bits.queue_redraw()


func foe(which: String, x: float) -> Node2D:
	if fight == null:
		return null
	var f: Node2D = fight.foe(FOES[which], Vector2(x, place.ground.stands(x, -WldGround.NOTHING)))
	foes.append(f)
	PntSkin.wear(f, CAST + which)
	f.connect("was_hit", func(_much: int, _how: String) -> void: _hit = Engine.get_physics_frames())
	return f


func steps(n: int, seen: bool = false) -> void:
	RenderingServer.render_loop_enabled = seen
	for i in n:
		await tree.physics_frame
	RenderingServer.render_loop_enabled = true


## Goes on until the hero's stroke stands in the air over somebody who has just been hit; at most so many steps.
func moment(most: int = 900, nth: int = 1) -> bool:
	RenderingServer.render_loop_enabled = false
	var found := 0
	for i in most:
		await tree.physics_frame
		var s: Array = hero.skin.over.strokes
		if not s.is_empty() and s[0].age <= 1 and Engine.get_physics_frames() - _hit <= 3 and Engine.get_physics_frames() - _told > 30:
			_told = Engine.get_physics_frames()
			found += 1
			if found >= nth:
				break
	_still = Engine.get_physics_frames()                  # the clock of the engine goes on in a pause, the fight does not
	RenderingServer.render_loop_enabled = true
	return found >= nth


func picture() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := view.small.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img
