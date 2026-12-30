extends TestKit
## What must stay true however the numbers in GameBout change: both fighters are whole and have a picture for all they do, a blow reaches as far as it looks,
## guard, repel, sway, red blow and throw answer each other, posture breaks and ends in a finish, no row of hits takes half a bar, no single blow is the whole
## game, the world stands still in the menu.
## A whole duel: test_play.gd.

const MOST: float = 0.5                ## part of a full bar that one row of hits may take, whatever happens
const ONE_TRICK: int = 3               ## of 6 duels that somebody may win against level 3 who knows only one blow, from wherever he strikes
const PLACES: Array[int] = [-80, 200, 500]      ## mm from the end of its reach at which he strikes
const SEEN: float = 14.0               ## px that the box of a blow may end beside the point of the blade, the fist or the foot in the picture

## True: his numbers come from the dials of Remi Studio, not from here. Then a duel that is too short, too long or unfair is told, not red.
const OWN_FEEL: bool = false

var game: GameMain
var ring: GameRing
var held: int = 0


func run() -> void:
	GameMain.settings_file = "user://test_rules.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	_whole()
	_drawn()
	_place()
	_combos()
	_tricks()
	_beginner()
	_same()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await _reaches()
	await _answers()
	await _posture()
	await _picture()
	await _draws()
	await _hints()
	await _pause()
	DirAccess.remove_absolute(GameMain.settings_file)


## Fairness is red here, and only told where somebody turned the dials himself.
func _fair(good: bool, what: String) -> void:
	if good or not OWN_FEEL:
		check(good, what)
	else:
		print("NOT RED, for you chose it so: %s" % what)


func _again(gap: int = 0) -> void:
	held = 0
	GameRing.number = 1
	game.start()
	ring = game.room
	ring.hero.control = func() -> int: return held
	ring.mind = null                                   # the rival does what control_rival presses: nothing
	while ring.sim.phase_id != FightSim.FIGHT:
		await physics_frame
	if gap > 0:
		ring.sim.fighters[0].x = -gap / 2
		ring.sim.fighters[1].x = gap - gap / 2
	await frames(2)


func _whole() -> void:
	for who in 2:
		var f := GameBout.fighter(who)
		var wrong := f.problems().filter(func(p: String) -> bool: return not GameBout.FINISHES.any(func(id: String) -> bool: return p.begins_with(id)) and not GameBout.WITHOUT.any(func(w: String) -> bool: return p.ends_with("has no " + w)))
		wrong = wrong.filter(func(p: String) -> bool: return not "there is no attack clip" in p and not 'the command "" cannot' in p)      # _drawn() asks for the clips; the blows of the row have no button of their own
		_fair(wrong.is_empty(), "%s: fair, whole and without an endless row of hits %s" % [f.id, wrong])
		for id: String in GameBout.PEOPLE[who].moves:
			check(GameBout.MOVES.has(id), "%s changes a move that exists: %s" % [f.id, id])
	var rules := GameBout.rules()
	for key: String in GameBout.RULES:
		check(key in rules, "the rules know the number '%s'" % key)
	var room := Vector2i(GameData.ROOM[0].length(), GameData.ROOM.size()) * GameData.TILE
	check(GameData.ROOM.all(func(line: String) -> bool: return line.length() == GameData.ROOM[0].length()), "all rows of ROOM are equally long")
	check(room.x >= GameData.PICTURE.x and room.y >= GameData.PICTURE.y, "ROOM (%s px) is at least as large as the PICTURE (%s)" % [room, GameData.PICTURE])
	check(rules.half_x * 2 * GameBout.PX <= room.x - 60 and rules.half_x * 2 > rules.start_gap, "the walls of the rules stand inside the room, and both have room to begin")
	check(rules.hop_vy < rules.jump_vy, "up only tapped is a lower jump than up held")


## Every picture that the rules can ask for lies in both sheets, and these are baked from the bodies as they are now.
func _drawn() -> void:
	var asked: Dictionary = {}
	for s: String in FightCheck.STUNS + ["guard_idle", "walk_f", "walk_b", "crouch", "block_high", "block_low", "fall", "win", "lie", "dash", "backdash", "jump", "land", "get_up", "throw",
			"repel_a", "repel_b", "clash", "recoil", "sway_under", "sway_over", "sway_aside", "stagger", "hurt_great", "hurt_chin", "hurt_turn"]:
		if not s in ["wall_splat", "ko"]:
			asked[GameBout.CLIPS.get(s, s)] = true
	for id: String in GameBout.MOVES:
		asked[GameBout.CLIPS.get(GameBout.MOVES[id].clip, GameBout.MOVES[id].clip)] = true
	for scene: Dictionary in GameBout.SCENES.values():
		for row: Array in scene.me + scene.they:
			asked[row[1]] = true
	var taken := GameSteps.ALL.keys().filter(func(k: String) -> bool: return DrwMoves.ALL.has(k)) + GameSteps.POSES.keys().filter(func(k: String) -> bool: return DrwMoves.POSES.has(k))
	check(taken.is_empty(), "steps.gd writes over no move and no pose that every body has: in another game it would change how the hero stands %s" % [taken])
	for who: String in ["hero", "foe"]:
		var body := DrwBody.open("res://game/%s_body.gd" % who)
		var art := SprSheet.open("res://art/%s" % who)
		check(body.problems().is_empty() and art.problems.is_empty(), "%s_body.gd can be painted and art/%s opens %s %s" % [who, who, body.problems(), art.problems])
		check(art.made_from == body.mark(), "art/%s shows %s_body.gd and steps.gd as they are now (if not: bake it again, the first lines of that file say how)" % [who, who])
		var gone := asked.keys().filter(func(c: String) -> bool: return not art.has(c))
		check(gone.is_empty(), "%s: a picture for all that happens in a duel %s" % [who, gone])


func _place() -> void:
	var made := StgBake.bake(load("res://game/place.gd").place())
	check(made.problems.is_empty(), "place.gd can be painted %s" % [made.problems])
	var other: Array[String] = []
	for file in StgBake.save(made, "user://test_place/place"):
		var baked := "res://art/" + file.get_file()
		if not FileAccess.file_exists(baked) or (FileAccess.get_file_as_string(baked).replace("\r\n", "\n") != FileAccess.get_file_as_string(file) if file.ends_with(".json")
				else Image.load_from_file(ProjectSettings.globalize_path(baked)).get_data() != Image.load_from_file(ProjectSettings.globalize_path(file)).get_data()):
			other.append(file.get_file())
	check(other.is_empty(), "art/place shows place.gd and ROOM as they are now %s (if not, bake it again: the first lines of place.gd say how)" % [other])


## The kit looks for the worst row of hits: in the open, and with everything against you, at the wall, with a full bar, after a counter.
func _combos() -> void:
	for who in 2:
		for all: bool in [false, true]:
			var worst: Dictionary = FightLab.new(GameBout.fighter(who), GameBout.fighter(1 - who)).search({"width": 6, "wall": all, "counter": all, "meter": all})
			var part := float(worst.damage) / GameBout.fighter(1 - who).hp
			_fair(part <= MOST, "%s: the longest row of hits%s takes %d %% of a bar, at most %d: %s" % [GameBout.PEOPLE[who].id, " with everything" if all else "", int(part * 100), int(MOST * 100), worst.path])


## Somebody who knows one blow and walks up to do it again and again does not win against level 3, wherever he strikes from.
func _tricks() -> void:
	for id: String in GameBout.MOVES:
		var m := GameBout.fighter(0).get_move(id)
		if m.from == FightMove.From.AIR or m.buttons == 0:
			continue
		for place: int in PLACES:
			var won := 0
			var came := 0
			for n in 6:
				var sim := GameBout.sim(n + 1, 3)
				var mind := GameMind.new(3, sim.rng)
				var wait := 0
				while sim.phase_id != FightSim.OVER and sim.step_no < 15000:
					var me := sim.fighters[0]
					var on := FightInput.RIGHT if me.looks_right else FightInput.LEFT
					var way: int = {2: FightInput.DOWN, 3: FightInput.DOWN | on, 6: on, 4: FightInput.LEFT + FightInput.RIGHT - on}.get(m.dir, 0)
					wait -= 1
					var near := sim.gap < m.reach(sim.rules.hurt_radius) + place
					if near and wait <= 0:
						wait = 8
					sim.step((m.buttons | way if wait > 5 else way) if near else on, mind.think(sim, 1))
					came += int(me.state == FightBody.State.ATTACK and me.move().id == id and me.t == 1)
				won += int(sim.winner == 0)
				if won > ONE_TRICK or won + 5 - n <= ONE_TRICK:      # decided, whatever the duels that are left would bring
					break
			check(came > 0, "'%s' comes when its buttons are pressed" % id)
			_fair(won <= ONE_TRICK, "only '%s', again and again from %d mm, wins %d of 6 duels, at most %d" % [id, m.reach(260) + place, won, ONE_TRICK])


## Somebody who knows two buttons, cut and great cut, and only walks towards the other one wins against level 1, and something happens at once. Level 5 is
## another matter.
func _beginner() -> void:
	var won: Array[int] = [0, 0]
	var first := 0
	for i in 2:
		for n in 8:
			var sim := GameBout.sim(n + 1, [1, 5][i])
			var mind := GameMind.new([1, 5][i], sim.rng)
			var hit := 0
			while sim.phase_id != FightSim.OVER and sim.step_no < 15000:
				var now := ActInput.RIGHT if sim.fighters[0].looks_right else ActInput.LEFT
				if sim.gap < 1900 and sim.step_no % 24 < 3:
					now |= ActInput.ATTACK if (sim.step_no / 24) % 3 > 0 else ActInput.DASH
				sim.step(GameBout.bits(now), mind.think(sim, 1))
				if hit == 0 and sim.events.any(func(e: Dictionary) -> bool: return e.id in ["hit", "counter", "block", "repel"]):
					hit = sim.step_no
			won[i] += int(sim.winner == 0)
			first = maxi(first, hit)
	_fair(won[0] >= 6, "with two buttons one wins %d of 8 duels against level 1" % won[0])
	_fair(won[1] <= 2, "and %d of 8 against level 5" % won[1])
	_fair(first < 60 * 10, "the first blow falls within ten seconds, at the latest after %.1f" % (first / 60.0))


## The same number and the same buttons are the same duel, step by step, and one that was saved in the middle goes on the same.
func _same() -> void:
	var sums: Array[int] = []
	var middle: PackedInt64Array = []
	var after: Array[int] = []
	for twice in 2:
		var sim := GameBout.sim(5, 4)
		var a := GameMind.new(4, 1)
		var b := GameMind.new(4, 2)
		for i in 1500:
			if i == 900 and twice == 0:
				middle = sim.save()
			var held := [a.think(sim, 0), b.think(sim, 1)]
			sim.step(held[0], held[1])
			if i >= 900 and twice == 0:
				after.append_array(held)
		sums.append(sim.checksum())
	check(sums[0] == sums[1], "the same number is the same duel")
	var again := GameBout.sim(77, 4)
	again.load_state(middle)
	for i in range(0, after.size(), 2):
		again.step(after[i], after[i + 1])
	check(again.checksum() == sums[0], "saved in the middle and opened again it goes on the same: posture and all")


## A blow hits where one sees it: the end of its box, and the point of the blade, the fist or the foot in the picture of the contact.
func _reaches() -> void:
	await _again()
	for who in 2:
		var art := SprSheet.open("res://art/" + ["hero", "foe"][who])
		for m in GameBout.fighter(who).moves:
			if m.level == FightMove.Level.THROW:
				continue
			var clip: String = GameBout.CLIPS.get(m.clip, m.clip)
			var far := 0.0
			for i in 5:
				var limb := (art.region(clip, "active", i / 4.0).size.x - art.pivot(clip, "active", i / 4.0).x) / art.grain
				far = maxf(far, limb if m.id in ["hilt", "knee", "kick", "sweep", "shove", "wheel"] else (art.points(clip, "active", i / 4.0).get("tip", Vector2.ZERO) as Vector2).x)
			var box := (m.far + GameBout.rules().hurt_radius) * GameBout.PX        # so far away may the middle of the other one be
			check(absf(far - box) < SEEN, "%s, %s: it hits up to %d px, and is seen up to %d" % [GameBout.PEOPLE[who].id, m.id, int(box), int(far)])


## One blow of the rival against one answer of the hero, `early` steps before it lands, held for `long` steps. What came of it, "1 hit": of the rival.
func _against(blow: int, answer: int, early: int, long: int, gap: int = 1300) -> Dictionary:
	await _again(gap)
	ring.counted.clear()
	var from := ring.sim.step_no
	var foe := ring.sim.fighters[1]
	ring.control_rival = func() -> int: return blow if ring.sim.step_no - from in [2, 3, 4] else 0
	var pressed := -1
	for i in 140:
		if pressed < 0 and foe.state == FightBody.State.ATTACK and foe.move().startup - foe.t <= early:
			pressed = i
		held = answer if pressed >= 0 and i < pressed + long else 0
		await physics_frame
		if foe.state == FightBody.State.ATTACK and foe.t > foe.move().startup + foe.move().active + 2 or ring.counted.has("1 repel"):
			break
	held = 0
	return ring.counted.duplicate()


## What answers what: the guard stops all but a red blow and a throw; tapped late it repels; under, over and aside each get out of the way of something.
func _answers() -> void:
	var cut := ActInput.ATTACK
	var low := ActInput.DOWN | ActInput.ATTACK
	var red := ActInput.LEFT | ActInput.DASH
	var guard := ActInput.SPECIAL
	var away := ActInput.LEFT
	for one: Array in [["cut", cut, "nothing", 0, 0, 0, "1 hit"], ["cut", cut, "guard held", guard, 12, 40, "1 block"], ["low cut", low, "guard held", guard, 12, 40, "1 block"], ["great cut", ActInput.DASH, "guard held", guard, 14, 40, "1 block"],
			["cut", cut, "guard tapped late", guard, 3, 4, "1 repel"], ["great cut", ActInput.DASH, "guard tapped late", guard, 3, 4, "1 repel"], ["red thrust", red, "guard tapped late", guard, 3, 4, "1 hit"], ["red thrust", red, "guard held", guard, 14, 40, "1 hit"],
			["red thrust", red, "aside", away, 4, 3, "0 sway"], ["cut", cut, "aside", away, 4, 3, "0 sway"], ["cut", cut, "under", ActInput.DOWN, 4, 3, "0 sway"], ["low cut", low, "over", ActInput.UP, 4, 3, "0 sway"],
			["low cut", low, "aside", away, 4, 3, "1 hit"], ["throw", ActInput.SHOOT, "guard held", guard, 14, 40, "1 throw"], ["throw", ActInput.SHOOT, "aside", away, 4, 3, ""]]:
		var came := await _against(one[1], one[3], one[4], one[5], 800 if one[0] == "throw" else 1300)
		var hurt: bool = came.has("1 hit") or came.has("1 counter") or came.has("1 throw")
		check((came.has(one[6]) or one[6] == "") and hurt == (one[6] in ["1 hit", "1 throw"]), "%s against %s: %s %s" % [one[0], one[2], one[6] if one[6] != "" else "nothing", came])
	var hits := 0
	for n in 6:                                                                 # tapped again and again without looking
		await _again(1300)
		ring.counted.clear()
		var from := ring.sim.step_no + n
		ring.control_rival = func() -> int: return ActInput.ATTACK if (ring.sim.step_no - from) % 50 < 3 else 0
		ring.hero.control = func() -> int: return ActInput.SPECIAL if ring.sim.step_no % 7 < 2 else 0
		await frames(200)
		hits += ring.counted.get("1 hit", 0)
	check(hits >= 6, "to hammer on guard is no answer: hit %d times" % hits)


## Posture: a repel costs the one who struck, a full bar makes him stagger, and one button ends it. Whoever has taken four hits strikes through.
func _posture() -> void:
	await _against(ActInput.ATTACK, ActInput.SPECIAL, 3, 4)
	check(ring.sim.posture[1] > 80 and ring.sim.posture[0] < 40, "a repel costs posture: him %d, you %d" % [ring.sim.posture[1], ring.sim.posture[0]])
	for one: Array in [[ActInput.ATTACK, "finish_pass", 0], [ActInput.DASH, "finish_three", 0], [ActInput.DASH, "finish_turn", 1]]:
		await _again(1300)
		var foe := ring.sim.fighters[1]
		ring.counted.clear()
		ring.sim.posture[1] = 1000
		ring.sim.wins[0] = ring.sim.rules.rounds_to_win - 1 if one[2] == 1 else 0
		if one[2] == 1:
			foe.hp = 100
		ring.control_rival = func() -> int: return ActInput.ATTACK if ring.sim.broken[1] == 0 and ring.sim.finish_by < 0 and ring.counted.is_empty() else 0
		for i in 60:
			held = ActInput.SPECIAL if foe.state == FightBody.State.ATTACK and foe.move().startup - foe.t in [1, 2, 3] else 0
			await physics_frame
			if ring.sim.broken[1] > 0:
				break
		check(ring.sim.broken[1] > 0 and ring.figures[1].state(0).clip == "hurt_great", "a full bar: it throws him back")
		held = 0
		await frames(34)
		check(ring.figures[1].state(0).clip == "stagger", "and he staggers")
		held = one[0]
		await frames(3)
		held = 0
		var hp := foe.hp
		var came: String = ring.sim.fighters[0].move_name()
		var close := false
		for i in 260:
			await physics_frame
			close = close or ring.camera.zoom.x == GameBout.SCENES[one[1]].get("near", 1.5)
			if ring.sim.finish_by < 0 and ring.camera.zoom.x == 1.0:
				break
		check(came == one[1] and close and foe.hp < hp and ring.camera.zoom.x == 1.0, "%s: the picture goes near, it hurts (%d to %d), and it comes back" % [came, hp, foe.hp])
		check(absi(ring.sim.fighters[0].x) <= ring.sim.rules.half_x and absi(foe.x) <= ring.sim.rules.half_x, "and both are still inside")
	await _again(1300)
	ring.sim.sore[1] = GameBout.POSTURE.sore
	ring.counted.clear()
	ring.control_rival = func() -> int: return ActInput.ATTACK
	held = ActInput.ATTACK
	await frames(3)
	held = 0
	await frames(50)
	check(ring.counted.get("1 armor", 0) > 0 and ring.counted.get("1 hit", 0) + ring.counted.get("1 counter", 0) > 0, "after four hits he strikes through a light blow %s" % ring.counted)


## Both stay in the picture, wherever they stand.
func _picture() -> void:
	var end: int = GameBout.rules().half_x
	var gap: int = GameBout.rules().max_gap
	for x: Array in [[-end, gap - end], [end - gap, end], [-gap / 2, gap / 2], [end - 1400, end], [end, -end]]:
		await _again()
		ring.sim.fighters[0].x = x[0]
		ring.sim.fighters[1].x = x[1]
		await frames(4)
		var view := Rect2(ring.camera.view())
		for who: ActBody in [ring.hero, ring.rival]:
			check(view.grow(-2).encloses(Rect2(who.middle() - Vector2(16, 30), Vector2(32, 60))), "at %s both are seen whole: %s in %s" % [x, who.middle(), view])


## Both fall in the same step, twice: nobody has won, and it is said so.
func _draws() -> void:
	await _again(1200)
	for i in 2:
		ring.sim.fighters[0].hp = 0
		ring.sim.fighters[1].hp = 0
		await frames(4)
		check(ring._say == "DRAW", "both down: it is called a draw: %s" % ring._say)
		for k in 600:
			await physics_frame
			if ring.sim.phase_id == FightSim.FIGHT or game.mode != GameMain.Mode.PLAY:
				break
	check(game.mode == GameMain.Mode.LOST and ring.says_end(false) == GameData.WORDS.draw, "and at the end it says so too")


func _hints() -> void:
	var shows := func() -> String: return GameData.HINTS.get(ring._shown, {}).get("until", "")
	await _again(1400)
	await frames(60)
	check(not ring.find_children("*", "ActHint", true, false).is_empty() and shows.call() == "cut", "whoever has done nothing yet sees which button to press")
	ring.control_rival = func() -> int: return ActInput.DASH
	await frames(8)
	check(shows.call() == "repel", "when a blow comes: guard")
	await _again(1400)
	ring.control_rival = func() -> int: return ActInput.LEFT | ActInput.DASH
	await frames(8)
	check(shows.call() == "sway", "when a red one comes: aside")
	ring.control_rival = func() -> int: return 0
	await _again(2600)
	for what: int in [ActInput.ATTACK, ActInput.DASH]:
		held = what
		await frames(4)
		held = 0
		await frames(60)
	check(ring.learned.has("cut") and ring.learned.has("heavy") and not shows.call() in ["cut", "heavy"], "what he has done is not shown any more %s" % [ring.learned.keys()])


## In the menu the duel stands still, with its clock, and goes on from there.
func _pause() -> void:
	await _again()
	await tap("game_pause")
	var step := ring.sim.step_no
	var left := ring.sim.timer
	await frames(30)
	check(game.mode == GameMain.Mode.PAUSE and ring.sim.step_no == step and ring.sim.timer == left, "in the menu the duel and its clock stand still")
	await tap("game_pause")
	await frames(10)
	check(game.mode == GameMain.Mode.PLAY and ring.sim.step_no > step, "and go on")
	await tap("game_pause")
	ring.hero.control = ActInput.read
	Input.action_press("act_jump")                     # GO ON, and the thumb stays on it
	await frames(12)
	check(game.mode == GameMain.Mode.PLAY and ring.sim.fighters[0].y == 0, "the button that closed the menu is no jump")
	Input.action_release("act_jump")
	await frames(3)
	Input.action_press("act_jump")
	await frames(10)
	check(ring.sim.fighters[0].y > 0, "the next press is one")
	Input.action_release("act_jump")
	GameRing.number = 0
