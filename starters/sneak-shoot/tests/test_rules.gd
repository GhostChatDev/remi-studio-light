extends TestKit
## What must stay true however the numbers of GameData change: the land can be walked, sight, noise, cover, blade, barrels and flasks do what they say.


func alone(where: Vector2, kind := "skink", foe := Vector2.ZERO) -> GameRules:
	var r := GameRules.new(2)
	r.foes.clear()
	r.at = where
	if foe != Vector2.ZERO:
		r._foe(kind, foe, [foe])
	return r


func go(r: GameRules, seconds: float) -> void:
	for i in int(seconds * 60):
		r.step()


func run() -> void:
	var r := GameRules.new()
	for c: Array in r.CREW:
		for p: Vector2 in c[1]:
			check(r.what(Vector2i(p.floor())) == "." and not r.grid.get_id_path(Vector2i(r.START.floor()), Vector2i(p.floor())).is_empty(), "%s stands free at %s and he can be walked to" % [c[0], p])
	for p: Vector2 in [r.START, r.HOME] + r.MEDS + r.LATE.map(func(l: Array) -> Vector2: return l[1]):
		check(r.what(Vector2i(p.floor())) == ".", "free: %s" % p)
	check(not r.grid.get_id_path(Vector2i(r.START.floor()), Vector2i(r.CORE.floor())).is_empty(), "a way to the core")
	r = alone(Vector2(15, 13.5), "skink", Vector2(15, 8.5 + 3))
	r.foes[0].face = Vector2(0, 1)
	go(r, 1.5)
	check(r.foes[0].mind == "sure", "in his cone he is found")
	r = alone(Vector2(12.5, 26.5), "skink", Vector2(12.5, 30.0))
	r.foes[0].face = Vector2(0, -1)
	r.foes[0].wait = 0.0
	r.sneak = true
	check(not r.can_see(r.foes[0]), "sneaking behind a barrel he is not seen")
	r.sneak = false
	check(r.can_see(r.foes[0]), "standing there he is")
	r = alone(Vector2(15.5, 25), "skink", Vector2(15.5, 32.5))
	r.foes[0].face = Vector2(0, 1)
	r.way = Vector2(0, 1)
	r.sneak = true
	for i in 900:
		if r.at.distance_to(r.foes[0].at) < 1.3:
			break
		r.foes[0].face = Vector2(0, 1)
		r.foes[0].wait = 1.0
		r.step()
	check(r.foes[0].mind == "calm", "sneaking up from behind stays unheard")
	r.aim = (r.foes[0].at - r.at).normalized()
	r.fire = true
	r.step()
	check(r.foes.is_empty() and r.shots == GameData.HERO.shots, "and the trigger is a silent blow")
	r = alone(Vector2(15, 25), "skink", Vector2(19, 30.5))
	r.aim = Vector2(-1, 0)
	r.fire = true
	go(r, 0.1)
	check(r.foes[0].mind != "calm", "a shot is heard")
	go(r, 2.2)
	check(r.reload > 0.0 or r.shots > 0, "all shots, then he loads")
	r = alone(Vector2(21.5, 26.5), "skink", Vector2(21.5, 31.5))
	r._sure(r.foes[0])
	r.sneak = true
	var hp := r.hp
	for i in 60:
		r.bolts.append({"at": Vector2(21.5, 31), "way": Vector2(0, -13), "left": 12.0, "mine": false, "hurts": 8.0, "from": Vector2(21.5, 31.5), "ducked": false})
		r.step()
	check(r.hp == hp, "cover stops shots")
	r = alone(Vector2(19.5, 21.0), "nipper", Vector2(20.4, 23.0))
	r.blow(Vector2i(19, 24))
	r.step()
	check(r.foes.is_empty(), "a barrel blows a nipper away")
	r = alone(Vector2(7, 25), "skink", Vector2(7, 22.4))
	r._sure(r.foes[0])
	r.throw_(Vector2(7, 22.6))
	go(r, 0.7)
	check(r.foes[0].stun > 1.0, "a flask blinds him")
	for row in r.MAP:
		check(row.length() == r.MAP[0].length(), "every row of the map is as long as the first") if row.length() != r.MAP[0].length() else null
	for kind: String in r.KINDS:
		check(ResourceLoader.exists("res://art/%s.glb" % kind) and GamePerson.WALKS.has(kind), "%s has a body and a way to walk" % kind)
	for n: String in ["shot", "foe", "boom", "hit", "load", "flash", "med", "core", "win", "lost", "huh", "sure", "step", "strike"]:
		check(ResourceLoader.exists("res://sound/%s.wav" % n), "sound: %s" % n)
