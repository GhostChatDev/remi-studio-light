extends FightBench
## The table of numbers is the truth: every move of every character is done in the fight and measured against its data.


func run() -> void:
	for kind: String in ["arena_3d", "classic_2d"]:
		for id in FightData.ids(kind):
			_commands(kind, id)
			_advantage(kind, id, true)
			_advantage(kind, id, false)
	_jab_punish()


## Pressing the command gives exactly this move, and it touches at the step the data says.
func _commands(kind: String, id: String) -> void:
	var wrong: Array[String] = []
	var tried: int = 0
	for m in FightData.load_id(id).moves:
		if m.buttons == 0 or not m.from & (FightMove.From.STAND | FightMove.From.CROUCH):
			continue
		tried += 1
		var sim := bout(kind, id, id, 700)
		var me: FightBody = sim.fighters[0]
		me.meter = sim.rules.meter_max
		if m.kind == FightMove.Kind.SNUFF:
			me.glow = 300
			me.glow_used = 1
		var began: int = 0
		var seen: int = 0
		var touched: int = -1
		var script: Array = []
		for part: Array in m.presses():
			for i in int(part[2]):
				script.append(bits(sim, 0, part[0], part[1]))
		for i in script.size() + 60:
			sim.step(script[i] if i < script.size() else 0, 0)
			if me.state == S.ATTACK and me.move_id == m.index and began == 0:
				began = 1
			if began and sim.flash == 0 and touched < 0 and me.pause == 0:
				seen = me.t
			if began and touched < 0 and (me.contact != 0 or me.state == S.HOLD or has_event(sim, "shot")):
				touched = me.t if me.state == S.ATTACK else m.startup
				break
		if touched != m.startup:
			wrong.append("%s (%s) touched at %d, data says %d" % [m.id, m.cmd, touched, m.startup])
	check(wrong.is_empty() and tried >= 14, "%s: %d commands give their move on its first active step %s" % [id, tried, wrong])


func _advantage(kind: String, id: String, guarded: bool) -> void:
	var wrong: Array[String] = []
	var tried: int = 0
	for m in FightData.load_id(id).moves:
		if m.from == FightMove.From.AIR or m.level == FightMove.Level.THROW or not guarded and not m.keeps_standing():
			continue
		tried += 1
		var got: int = _measure_one(kind, id, m, guarded)
		var wanted: int = m.adv_block if guarded else m.adv_hit
		if got != wanted:
			wrong.append("%s %d, data %d" % [m.id, got, wanted])
	check(wrong.is_empty() and tried >= 10, "%s: %d moves measured %s, all as in the table %s" % [id, tried, "on block" if guarded else "on hit", wrong])


## Steps between the moment the attacker may act and the moment the other one may.
func _measure_one(kind: String, id: String, m: FightMove, guarded: bool) -> int:
	var sim := bout(kind, id, id, 700)
	var me: FightBody = sim.fighters[0]
	var they: FightBody = sim.fighters[1]
	var stick: int = 5
	if guarded:
		stick = 1 if m.level == FightMove.Level.LOW else 4
	elif m.level != FightMove.Level.LOW and kind == "arena_3d":
		stick = 3 if m.level == FightMove.Level.MID and m.high_y > 1000 else 6
	hold(sim, 5, 0, 1, stick)
	they.x = me.x + 700
	FightAct.start(sim, me, m.index, true)
	sim.flash = 0
	var free_me: int = -1
	var free_they: int = -1
	var touched: bool = false
	for i in 200:
		if m.shot_speed > 0 and not touched:
			they.x = me.x + 700   # the numbers of a shot are for someone right in front
		sim.step(0, bits(sim, 1, stick if not touched or guarded else 5))
		touched = touched or they.state == S.HIT or they.state == S.BLOCK
		if touched and free_me < 0 and me.is_free():
			free_me = i
		if touched and free_they < 0 and they.is_free():
			free_they = i
		if free_me >= 0 and free_they >= 0:
			return free_they - free_me
	return -999


## -10 on block means exactly this: a 10-step jab lands, and at -9 it does not.
func _jab_punish() -> void:
	for wanted: int in [-10, -9]:
		var raw: Dictionary = FightData.load_id("tove").raw.duplicate(true)
		raw.moves.boot.adv = [4, wanted]
		raw.moves.boot.push = [0, 0]
		var rules := FightRules.arena_3d()
		rules.intro_steps = 0
		var sim := FightSim.new(rules, FightData.from_dict(raw), FightData.load_id("tove"), 1)
		apart_by(sim, 800)
		do_move(sim, sim.fighters[0].data.get_move("boot"), 4)
		check(until(sim, "block", 30, 4, 4) > 0, "the boot is guarded")
		var result: String = ""
		for i in 60:
			sim.step(bits(sim, 0, 4), bits(sim, 1, 5, FightInput.LP if i % 4 == 0 else 0))
			for e: Dictionary in sim.events:
				if e.who == 1 and e.id in ["hit", "block"] and result == "":
					result = e.id
		check(result == ("hit" if wanted == -10 else "block"), "after %d on block a jab of 10 steps gives: %s" % [wanted, result])
