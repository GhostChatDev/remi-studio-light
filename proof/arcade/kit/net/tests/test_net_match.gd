extends NetBench
## What goes wrong on purpose: rubbish on the line, one end that cheats or breaks, a cable pulled out, leaving; and what a
## player would notice: sounds twice, a lost press, a replay that is not the match.

const NEEDED: Array[String] = ["hit", "block", "whiff"]


func run() -> void:
	_rubbish()
	_desync()
	_cable()
	_leaving()
	_same_end()
	_sounds_once()
	_short_press()
	_replay()
	_changed()
	_lobby()
	_other_version()


func pair_of(setup: Dictionary, lines: Array[NetLoop]) -> Array[NetMatch]:
	return [NetMatch.online(setup, lines[0], 0), NetMatch.online(setup, lines[1], 1)]


## Ticks both with random hands until `stop` says so or the ticks are over.
func play(bouts: Array[NetMatch], ticks: int, rng_seed: int, each := Callable()) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var last: PackedInt32Array = [0, 0]
	for t in ticks:
		(bouts[0].net.line as NetLoop).wire.tick(STEP_MS)
		for i in 2:
			last[i] = mash(rng, last[i])
			bouts[i].tick(last[i])
		if each.is_valid():
			each.call(t)


func short_setup(rules: String = "arena_3d", rounds: int = 1) -> Dictionary:
	var ids := FightData.ids(rules)
	return {"rules": rules, "a": ids[0], "b": ids[1], "seed": 5, "rounds": rounds, "clock": 900, "intro": 30}


func _rubbish() -> void:
	var lines := NetLoop.pair(2, 40.0, 5.0, 0.0)
	var bouts := pair_of(short_setup(), lines)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var seen: Array[PackedByteArray] = []
	play(bouts, 600, 1, func(_t: int) -> void:
		var bad: PackedByteArray = []
		for i in rng.randi() % 80:
			bad.append(rng.randi() & 0xff)
		if bad.size() > 1:
			bad[0] = 1 + rng.randi() % 2
			bad[1] = 0
		lines[0].send(bad)
		if not lines[0].wire.on_way[1].is_empty():
			var real: PackedByteArray = lines[0].wire.on_way[1][0][2]
			seen.append(real.duplicate())
			if real.size() > 50:
				lines[0].send(real.slice(0, real.size() - 3))      # cut off
		if seen.size() > 90:
			lines[0].send(seen[rng.randi() % seen.size()]))       # old ones come again
	check(bouts[1].ended == "" and bouts[1].net.sure > 550 and bouts[1].net.real[0] == bouts[0].net.real[0].slice(0, bouts[1].net.real[0].size()), "random bytes, cut packets and old packets change nothing")


func _desync() -> void:
	var bouts := pair_of(short_setup(), NetLoop.pair(2, 30.0, 5.0, 0.05))
	play(bouts, 200, 1)
	bouts[1].sim.fighters[0].hp -= 1
	for i in NetRollback.RING:                       # the fault is in every state it could go back to
		bouts[1].net._states[i] = _with_less_health(bouts[1].net._states[i])
	play(bouts, 160, 2)
	check(bouts[0].ended == "desync" and bouts[1].ended == "desync", "one health point of difference is found by both ends")
	var r := bouts[0].net.report
	check(r.step >= 200 and r.step <= 270 and r.step % 30 == 0, "at the next check, step %d" % r.step)
	check((r.different as Array).any(func(d: String) -> bool: return d.begins_with("fighter 0 hp")), "the report names it: %s" % ", ".join(r.different))
	var written: Variant = JSON.parse_string(FileAccess.get_file_as_string(bouts[0].report_path))
	check(written is Dictionary and written.different.size() == r.different.size() and NetReplay.unpack(PackedInt32Array(written.a)).size() > 200, "and the file has the buttons to play it again")


func _with_less_health(state: PackedInt64Array) -> PackedInt64Array:
	var s := state.duplicate()
	if s.size() > 20:
		s[15 + FightBody.SAVED.find("hp")] -= 1
	return s


func _cable() -> void:
	var lines := NetLoop.pair(2, 30.0)
	var bouts := pair_of(short_setup(), lines)
	play(bouts, 100, 1)
	lines[0].wire.cut = true
	play(bouts, 60, 2)
	var at := bouts[0].sim.step_no
	check(bouts[0].net.guessed() == 8 and bouts[0].net.in_trouble() and bouts[0].ended == "", "without packets it guesses 8 steps, then stands still and says so")
	lines[0].wire.cut = false
	play(bouts, 60, 3)
	check(bouts[0].sim.step_no > at + 40 and bouts[1].net.state == NetRollback.State.PLAY and not bouts[0].net.in_trouble(), "a second later it goes on as if nothing had been")
	lines[0].wire.cut = true
	play(bouts, 299, 4)
	check(bouts[0].ended == "", "it waits five seconds")
	play(bouts, 20, 4)
	check(bouts[0].ended == "lost" and bouts[1].ended == "lost" and bouts[0].may_leave(), "then the match is given up at both ends")


func _leaving() -> void:
	var bouts := pair_of(short_setup(), NetLoop.pair(2, 60.0, 5.0, 0.2))
	play(bouts, 100, 1)
	check(not bouts[0].may_leave(), "in the middle, going away takes something from the other one")
	bouts[0].leave()
	for i in 20:
		(bouts[1].net.line as NetLoop).wire.tick(STEP_MS)
		bouts[1].tick(0)
	check(bouts[1].ended == "left" and bouts[1].net.sure == bouts[0].net.real[0].size(), "who stays plays to the last button that was sent, then knows it")
	# the winner leaves at the first chance: the other one must still see the end
	bouts = pair_of(short_setup(), NetLoop.pair(8, 60.0, 5.0, 0.2))
	var gone: Array[int] = [-1]
	var rng := RandomNumberGenerator.new()
	var last: PackedInt32Array = [0, 0]
	for t in 2400:
		(bouts[0].net.line as NetLoop).wire.tick(STEP_MS)
		for i in 2:
			last[i] = mash(rng, last[i])
			if gone[0] != i:
				bouts[i].tick(last[i])
			if gone[0] < 0 and bouts[i].ended == "over":
				bouts[i].leave()
				gone[0] = i
	check(gone[0] >= 0 and bouts[0].ended == "over" and bouts[1].ended == "over" and bouts[0].sim.winner == bouts[1].sim.winner, "end %d leaves in the very step it knows the result, and the other one sees the same result" % gone[0])


## Two packets come at once at one end, and one after the other at the other end: the last page of the fight is the same for both all the same.
func _same_end() -> void:
	var other: Array[String] = []
	for seed_ in 10:
		var bouts := pair_of(short_setup(), NetLoop.pair(seed_ + 1, 40.0, 60.0, 0.15))
		play(bouts, 2400, seed_ + 1)
		if bouts[0].ended != "over" or bouts[1].ended != "over" or bouts[0].end_step != bouts[1].end_step or bouts[0].log.inputs != bouts[1].log.inputs:
			other.append("%d: %s %d, %s %d" % [seed_, bouts[0].ended, bouts[0].end_step, bouts[1].ended, bouts[1].end_step])
	check(other.is_empty(), "over ten bad lines both ends write down the same end, with the same buttons %s" % [other])


func _sounds_once() -> void:
	var setup := short_setup("arena_3d", 1)
	var bouts := pair_of(setup, NetLoop.pair(2, 100.0, 20.0, 0.1))
	var counts: Array[Dictionary] = [{}, {}]
	var ghosts: Dictionary = {}
	var raw: Array[int] = [0]
	play(bouts, 1400, 6, func(_t: int) -> void:
		for i in 2:
			for e in bouts[i].events:
				counts[i][e.id] = counts[i].get(e.id, 0) + 1
		for e in bouts[0].ghosts:
			ghosts[e.id] = ghosts.get(e.id, 0) + 1)
	check(bouts[0].ended == "over" and bouts[1].ended == "over", "the match has an end")
	var truth: Dictionary = {}
	var alone := NetMatch.local(setup)
	for i in bouts[0].end_step:
		alone.tick(bouts[0].log.inputs[0][i], bouts[0].log.inputs[1][i])
		for e in alone.events:
			truth[e.id] = truth.get(e.id, 0) + 1
	print("NET: events true %s | shown by end 0 %s | taken back %s | held back %d" % [truth, counts[0], ghosts, bouts[0].net.watcher.saved])
	for id in NEEDED:
		check(counts[0].get(id, 0) - ghosts.get(id, 0) == truth.get(id, 0), "%s: %d true, %d shown, %d of them taken back" % [id, truth.get(id, 0), counts[0].get(id, 0), ghosts.get(id, 0)])
	for id: String in ["ko", "round", "over", "time"]:
		check(counts[0].get(id, 0) == truth.get(id, 0) and counts[1].get(id, 0) == truth.get(id, 0) and not ghosts.has(id), "%s: exactly %d times at both ends, never by a wrong guess" % [id, truth.get(id, 0)])
	check(bouts[0].net.watcher.saved > 20, "%d events were not shown a second time" % bouts[0].net.watcher.saved)


## One tick long, in a tick that stands still: it must come in the next step.
func _short_press() -> void:
	var bouts := pair_of(short_setup(), NetLoop.pair(2, 30.0))
	play(bouts, 50, 1)
	var n := bouts[0].net
	n._give = 1
	bouts[0].tick(0)
	n._give = 1
	bouts[0].tick(FightInput.LP)
	var size := n.real[0].size()
	bouts[0].tick(0)
	check(n.real[0].size() == size + 1 and n.real[0][size] & FightInput.LP, "a press in a tick that waits is used in the next one")


func _replay() -> void:
	var bouts := pair_of(short_setup("classic_2d", 1), NetLoop.pair(2, 60.0, 10.0, 0.1))
	play(bouts, 1400, 3)
	var made := bouts[0].log
	made.names = ["ANN", "BEN"]
	check(bouts[0].ended == "over" and made.save("user://test.rep") == OK, "a match is stored")
	var read := NetReplay.read("user://test.rep")
	check(read != null and read.inputs == made.inputs and read.setup == made.setup and read.sums == made.sums and read.names == made.names, "and read back: %d steps, %d bytes" % [read.steps, FileAccess.get_file_as_bytes("user://test.rep").size()])
	check(read.first_wrong() == -1 and read.sums.size() > 15, "it plays the same match, %d check numbers" % read.sums.size())
	read.inputs[0][300] ^= FightInput.LP | FightInput.DOWN
	check(read.first_wrong() > 300, "one changed button is noticed at step %d" % read.first_wrong())
	var show := NetMatch.replay(NetReplay.read("user://test.rep"))
	var at_400: int = 0
	while show.ended == "":
		if show.sim.step_no == 400:
			at_400 = show.sim.checksum()
		show.tick()
	check(show.sim.winner == bouts[0].sim.winner and show.sim.phase == "over", "the viewer comes to the same end")
	show.seek(400)
	check(show.sim.step_no == 400 and show.sim.checksum() == at_400 and show.ended == "", "it can jump back to step 400")
	show.seek(700)
	show.seek(401)
	show.seek(400)
	check(show.sim.checksum() == at_400, "forward and back again")
	FileAccess.open("user://test.rep", FileAccess.WRITE).store_string("not a replay at all")
	check(NetReplay.read("user://test.rep") == null and NetReplay.read("user://nothing.rep") == null, "a broken or missing file is no replay")


## A rival made of a fighter of the kit and some changes, also from the file of the match.
func _changed() -> void:
	var was := FightData.load_id("idris")
	var setup := short_setup()
	setup.b_more = {"hp": 260, "moves": {"axe": {"damage": 30}, "extra": {"cmd": "1+LP", "clip": "palm", "frames": [15, 2, 25], "damage": 9}}}
	var made := NetMatch.local(setup)
	var data := made.sim.fighters[1].data
	check(data.hp == 260 and data.get_move("axe").damage == 30 and data.get_move("axe").startup == 21 and data.get_move("extra").damage == 9, "changes lie over a fighter, the rest of a move stays")
	check(was.hp != 260 and was.get_move("axe").damage != 30 and FightData.load_id("idris").hp == was.hp and NetSetup.fighter("idris").hp == was.hp and NetSetup.fighter("idris").get_move("axe").damage == was.get_move("axe").damage, "the fighter of the kit is as before")
	var rng := RandomNumberGenerator.new()
	var last: PackedInt32Array = [0, 0]
	for i in 1200:
		last = [mash(rng, last[0]), mash(rng, last[1])]
		made.tick(last[0], last[1])
	made.log.save("user://test_changed.rep")
	check(NetReplay.read("user://test_changed.rep").first_wrong() == -1, "and its replay is the same match")


func _lobby() -> void:
	var lines := NetLoop.pair(2, 60.0, 10.0, 0.3)
	var a := NetLobby.new(lines[0], true, "Ann")
	var b := NetLobby.new(lines[1], false, "Ben with a very long name")
	a.rules = "classic_2d"
	a.extra = {"rounds": 1}
	for t in 60:
		lines[0].wire.tick(STEP_MS)
		a.tick()
		b.tick()
	check(b.them.name == "Ann" and a.them.name == "Ben with a very " and b.rules == "classic_2d", "they know each other, and the guest has the rules of the host")
	near(a.ping, 150, 40, "the ping before the match")
	b.me.pick = 0
	a.me.ready = true
	for t in 60:
		lines[0].wire.tick(STEP_MS)
		a.tick()
		b.tick()
	check(a.setup.is_empty(), "one alone cannot begin")
	b.me.ready = true
	var bout_a: NetMatch
	var bout_b: NetMatch
	for t in 240:
		lines[0].wire.tick(STEP_MS)
		if bout_a == null:
			a.tick()
			if not a.setup.is_empty():
				bout_a = NetMatch.online(a.setup, lines[0], 0)
				bout_a.net.prelude = a.start_packet
		else:
			bout_a.tick(0)
		if bout_b == null:
			b.tick()
			if not b.setup.is_empty():
				bout_b = NetMatch.online(b.setup, lines[1], 1)
		else:
			bout_b.tick(0)
	check(a.setup == b.setup and a.setup.a == a.fighters()[0] and a.setup.b == a.fighters()[0], "with 30%% loss both begin with the same setup: %s" % str(a.setup))
	check(bout_b != null and bout_b.net.sure > 100 and bout_a.net.state == NetRollback.State.PLAY, "and the match runs")
	for wrong: Variant in [null, 7, {}, {"rules": "arena_3d", "a": "res://project.godot", "b": "tove", "seed": 1}, {"rules": "arena_3d", "a": "tove", "b": "tove", "seed": 1, "rounds": -4}, {"rules": "arena_3d", "a": "tove", "b": "tove", "seed": 1, "b_more": {"hp": 9000}}, {"rules": "arena_3d", "a": "tove", "b": "tove", "seed": "x"}]:
		check(not NetSetup.problems(wrong, a.known).is_empty(), "a bad setup is refused: %s" % str(wrong))


func _other_version() -> void:
	var lines := NetLoop.pair(2)
	var a := NetLobby.new(lines[0], true, "Ann")
	var hello := PackedByteArray([NetLobby.HELLO, NetSetup.PROTOCOL])
	hello.append_array(var_to_bytes({"print": 1234, "name": "Old"}))
	lines[1].send(hello)
	lines[0].wire.tick(20.0)
	a.tick()
	check(a.trouble_text().contains("another version") and a.setup.is_empty(), "other rules on the other machine are refused in plain words")
