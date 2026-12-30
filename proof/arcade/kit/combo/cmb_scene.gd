class_name CmbScene
extends RefCounted
## Everything a combo fight needs, put into a world in the right order. The lab, the check, the tests and a first game begin here.
##   var s := CmbScene.make(view.world, map)                       hero, mote, sparks, crowd, counter, shots, juice, camera
##   s.foe("grunt", Vector2(1200, 900));  s.crowd.call_wave(...)     s.hero.control = func() -> int: ...
## Options: hero = a CmbHero of your own, list = CmbList, tall = px of the hero, seed, camera = false, feel = false (no FxFeel, for tests without a picture).

var world: Node
var map: ActMap
var list: CmbList
var tall: float = 240.0
var hero: CmbHero
var mote: CmbMote
var sparks: CmbSparks
var crowd: CmbCrowd
var counter: CmbCounter
var shots: ActShots
var juice: ActJuice
var show: CmbShow
var camera: ActCamera
var bot: CmbBot = null


static func make(world_: Node, map_: ActMap, options: Dictionary = {}) -> CmbScene:
	var s := CmbScene.new()
	s.world = world_
	s.map = map_
	s.list = options.get("list", CmbList.open())
	s.tall = options.get("tall", 240.0)
	ActStep.reset()
	s.hero = options.hero if options.has("hero") else CmbHero.new()
	s.hero.takes(s.list, s.tall)
	s.sparks = CmbSparks.new()
	s.sparks.learn(s.list, s.tall)
	s.crowd = CmbCrowd.new(options.get("seed", 7))
	s.crowd.foes = s.list.foes_file()
	s.counter = CmbCounter.new()
	s.shots = ActShots.new()
	s.juice = ActJuice.new()
	s.mote = CmbMote.new()
	s.show = CmbShow.new(s.hero)
	for n: Node in [map_, s.crowd, s.shots, s.hero, s.show, s.sparks, s.mote, s.counter, s.juice]:
		if n.get_parent() == null:
			world_.add_child(n)
	s.counter.follow(s.hero)
	s.hero.place(map_.spawn("P"))
	s.mote.follow(s.hero)
	if options.get("feel", true):
		FxFeel.wear(s.hero, style())
	if options.get("camera", true):
		s.camera = ActCamera.new()
		world_.add_child(s.camera)
		s.camera.follow(s.hero)
	return s


## Warm light of an oar-blade.
static func style() -> FxStyle:
	return FxStyle.from({"blade": ["6a3a1c", "c07a34", "f0b45a", "ffe6a8", "fffdf0"], "ghost": ["c07a34", "8a5430", "4a3a44"], "material": "cloth", "signature": ["ferry", "bell", "anchor"]})


## A plain yard: a floor `deep` tiles thick, a wall on each side, so many tiles wide; P in the middle.
## With `banks` the walls are so many tiles thick, so a fight at the end of the yard is not at the edge of the picture.
static func yard(wide: int = 60, high: int = 18, tile: int = 64, deep: int = 2, banks: int = 1) -> ActMap:
	var lines: Array = []
	for y in high:
		lines.append("#" + ".".repeat(wide - 2) + "#")
	lines[high - 1] = "#" + ".".repeat(wide / 2 - 1) + "P" + ".".repeat(wide - wide / 2 - 2) + "#"
	for y in lines.size():
		lines[y] = "#".repeat(banks - 1) + lines[y] + "#".repeat(banks - 1)
	wide += 2 * (banks - 1)
	for y in deep:
		lines.append("#".repeat(wide))
	return ActMap.make(lines, tile)


func foe(which: String, at: Vector2, over: Dictionary = {}) -> CmbFoe:
	var f := CmbFoe.called(which, tall, over, crowd.foes)
	world.add_child(f)
	f.place(at)
	return f


## A bot takes the buttons: scene.play("mixed").
func play(way: String, of_seed: int = 3) -> CmbBot:
	bot = CmbBot.new(self, way, of_seed)
	hero.control = bot.bits
	return bot


## All that was put in, gone.
func clear() -> void:
	bot = null
	for f in CmbFoe.all.duplicate():
		f.free()
	for n: Node in [show, mote, sparks, counter, crowd, shots, camera, hero, juice, map]:
		if is_instance_valid(n):
			n.free()
	ActStep.reset()
