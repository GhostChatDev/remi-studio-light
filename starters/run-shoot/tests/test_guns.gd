extends TestKit
## Each gun shoots in its own way: how many shots at once, how often, how far; and none is so strong that the others are for nothing.

var game: GameMain


func run() -> void:
	GameMain.settings_file = "user://guns.cfg"
	var power := {}
	for id: String in GameKitchen.GUNS:
		GameKitchen.ARM = id
		power[id] = await _try(id)
	GameKitchen.ARM = "pistol"
	check(power.values().max() < power.values().min() * 3.5, "near by, all are of use: damage a second %s" % power)


func _try(id: String) -> float:
	check(GameArm.book().arms.has(id), "%s is drawn" % id)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	var hero := game.room.hero
	var gun: Dictionary = hero.feel.gun
	var kind: Dictionary = GameKitchen.GUNS[id]
	var most := 0
	var seen := 0
	hero.shot.connect(func(_c: bool) -> void: seen += 1)
	hero.control = func() -> int: return ActInput.SHOOT | ActInput.ATTACK if hero.steps % 3 == 0 else 0
	for i in 60:
		await physics_frame
		most = maxi(most, ActShots.current.list.filter(func(s: Dictionary) -> bool: return s.team == ActBox.HERO).size())
	check(most >= int(kind.get("more", 1)), "%s: %d in the air at once" % [id, most])
	game.queue_free()
	await frames(2)
	return float(gun.damage) * int(kind.get("more", 1)) * 60.0 / float(gun.every)
