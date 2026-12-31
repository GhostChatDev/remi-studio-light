extends TestKit
## The whole game with the hands of a player: title, all rooms, the end, once more.


func run() -> void:
	var main: GameMain = load("res://game/main.tscn").instantiate()
	var hands := [0]
	main.control = func() -> int: return hands[0]
	root.add_child(main)
	await frames(3)
	check(not main.playing, "it begins with its title")
	var was := main.room.hero.position
	hands[0] = ActInput.RIGHT
	await frames(20)
	check(main.room.hero.position.is_equal_approx(was), "nobody walks behind the title")
	hands[0] = ActInput.JUMP
	await frames(2)
	check(main.playing, "jump starts it")
	var bot := WalkBot.new()
	main.control = func() -> int:
		bot.room = main.room
		return bot.think()
	var steps := 0
	while not main.over and steps < 60 * 60:
		await frames(1)
		steps += 1
	check(main.over and main.number == GameData.ROOMS.size() - 1, "a bot plays all %d rooms in %.1f s, %d falls, %d lights" % [GameData.ROOMS.size(), steps / 60.0, main.falls, main.gathered])
	main.control = func() -> int: return hands[0]
	hands[0] = 0
	await frames(3)
	hands[0] = ActInput.JUMP
	await frames(3)
	check(main.playing and main.number == 0 and main.falls == 0, "and it can be played again")
	main.queue_free()
