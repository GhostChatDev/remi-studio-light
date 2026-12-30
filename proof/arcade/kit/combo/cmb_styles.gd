class_name CmbStyles
extends RefCounted
## Bots that play the same waves in different ways, and who wins: the check that no single trick is the best answer to everything.
##   var got := await CmbStyles.compare(tree, list)            {"mash": {steps, lost, falls, best, style, points}, ...}
##   CmbStyles.told(got) -> Array[String]                      in plain words; CmbStyles.problems(got) says what is out of balance
## points: 100 for waves cleared as fast as `par`, less for slow ones and for health lost. More is better.

const WAVES: Array = [["grunt", "grunt", "grunt", "grunt"], ["plated", "grunt", "grunt", "slinger", "grunt"], ["grunt", "flitter", "plated", "grunt", "flitter", "grunt"]]
const MOST: int = 60 * 45              # steps for one wave
const PAR: int = 60 * 34               # steps for all of them, for a good player


static func compare(tree: SceneTree, list: CmbList, ways: Array = ["mash", "spin", "blade", "mixed"], seeds: Array = [1, 2], waves: Array = WAVES) -> Dictionary:
	var out := {}
	for way: String in ways:
		var sum := {"steps": 0, "lost": 0, "falls": 0, "best": 0, "style": 0, "points": 0.0, "waves": 0}
		for of_seed: int in seeds:
			var one := await play(tree, list, way, of_seed, waves)
			for word: String in ["steps", "lost", "falls", "waves"]:
				sum[word] += one[word]
			for word: String in ["best", "style"]:
				sum[word] = maxi(sum[word], one[word])
		for word: String in ["steps", "lost"]:
			sum[word] = roundi(float(sum[word]) / seeds.size())
		sum.points = roundf(100.0 * PAR * waves.size() / WAVES.size() / maxf(sum.steps, 1.0) - sum.lost * 0.25 - sum.falls * 20.0 / seeds.size())
		out[way] = sum
	return out


static func play(tree: SceneTree, list: CmbList, way: String, of_seed: int, waves: Array) -> Dictionary:
	var hall := Node2D.new()
	tree.root.add_child(hall)
	var s := CmbScene.make(hall, CmbScene.yard(44), {"list": list, "seed": of_seed, "camera": false, "feel": false})
	s.play(way, of_seed)
	var got := {"steps": 0, "lost": 0, "falls": 0, "best": 0, "style": 0, "waves": 0}
	s.hero.was_hurt.connect(func(damage: int) -> void: got.lost += damage)
	for names: Array in waves:
		var x := s.map.spawn("P").x
		s.crowd.call_wave(names, hall, s.tall, [Vector2(x - 4.0 * s.tall, s.map.spawn("P").y), Vector2(x + 4.0 * s.tall, s.map.spawn("P").y)])
		for i in MOST:
			await tree.physics_frame
			got.steps += 1
			if s.hero.st == "dead" and s.hero.t > 40:
				got.falls += 1
				s.hero.revive(s.map.spawn("P"))
			if s.crowd.alive().is_empty():
				got.waves += 1
				break
		for f in s.crowd.alive():
			f.queue_free()
		await tree.physics_frame
	got.best = s.counter.best
	got.style = s.counter.best_rank
	s.clear()
	hall.free()
	return got


static func told(got: Dictionary) -> Array[String]:
	var names := got.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return got[a].points > got[b].points)
	var out: Array[String] = []
	for n: String in names:
		var g: Dictionary = got[n]
		out.append("%-6s %5.1f s   health lost %3d   down %d times   longest chain %3d   best rank %d   waves %d   points %d" % [n, g.steps / 60.0, g.lost, g.falls, g.best, g.style, g.waves, g.points])
	return out


static func problems(got: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not got.has("mixed"):
		return out
	for way: String in got:
		if way != "mixed" and got[way].points >= got.mixed.points:
			out.append("\"%s\" does as well as using everything (%d against %d points): %s" % [way, got[way].points, got.mixed.points,
				{"spin": "make the spin weaker or its meter slower", "mash": "make foes punish one button: shorter stuns, more armour", "blade": "the companion is not worth it: more damage for a burst"}.get(way, "look at its numbers")])
	return out
