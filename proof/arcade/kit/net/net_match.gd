class_name NetMatch
extends RefCounted
## One match, played here, online or from a file, behind the same few lines. In a game that has its own loop:
##   var bout := NetMatch.local(setup)                          or NetMatch.online(setup, line, who), or NetMatch.replay(log)
##   func _physics_process(_delta):
##       bout.tick(my_buttons, buttons_of_a_second_player_here)  online only the first count, for whichever side is yours; a replay needs none
##       for e in bout.events: show(e)                          every event once, also after going back
##       picture.show(bout.sim)
## bout.ended: "" while it runs, "over" (see sim.winner), "left", "lost" (no answer), "desync" (a report is written).

const DUMP: String = "user://desync_%d_%d.json"

var kind: String = "local"
var setup: Dictionary
var sim: FightSim
var who: int = 0                     # the side of this machine's player
var events: Array[Dictionary] = []   # to show in this tick
var ghosts: Array[Dictionary] = []   # shown before, but the truth took them back
var ended: String = ""
var end_step: int = 0
var net: NetRollback                 # only online
var log: NetReplay                   # what is recorded, or what is played
var report_path: String = ""
var _ticks_apart: int = 0
var _marks: Dictionary[int, PackedInt64Array] = {}   # states of a replay on the way, to go back quickly


## A game with other rules gives its own sim. A setup is then only needed for the replay.
static func local(a_setup: Dictionary, a_sim: FightSim = null) -> NetMatch:
	var m := NetMatch.new()
	m.setup = a_setup
	m.sim = a_sim if a_sim != null else NetSetup.make_sim(a_setup)
	m.log = NetReplay.new()
	m.log.setup = a_setup
	return m


static func online(a_setup: Dictionary, line: NetLine, i_am: int, a_sim: FightSim = null) -> NetMatch:
	var m := NetMatch.local(a_setup, a_sim)
	m.kind = "online"
	m.who = i_am
	m.net = NetRollback.new(m.sim, line, i_am, a_setup.get("delay", 2), a_setup.get("back", 8))
	m.net.match_no = a_setup.get("match_no", 0)
	m.net.watcher = NetEvents.new()
	return m


static func replay(a_log: NetReplay) -> NetMatch:
	var m := NetMatch.new()
	m.kind = "replay"
	m.setup = a_log.setup
	m.sim = NetSetup.make_sim(a_log.setup)
	m.log = a_log
	return m


func tick(a: int = 0, b: int = 0) -> void:
	events.clear()
	ghosts.clear()
	match kind:
		"online": _tick_online(a)
		"replay":
			if sim.step_no < log.steps:
				_play(log.inputs[0][sim.step_no], log.inputs[1][sim.step_no])
			elif ended == "":
				ended = "over"
		_:
			_note_sum()
			if ended == "":
				log.inputs[0].append(a & 0xffff)
				log.inputs[1].append(b & 0xffff)
			_play(a, b)


func _play(a: int, b: int) -> void:
	if kind == "replay" and sim.step_no % 60 == 0 and not _marks.has(sim.step_no):
		_marks[sim.step_no] = sim.save()
	sim.step(a, b)
	for e in sim.events:
		events.append(e.duplicate())
		if e.id == "over":
			_finish("over")


func _note_sum() -> void:
	if ended == "" and sim.step_no > 0 and sim.step_no % NetRollback.CHECK_EVERY == 0:
		log.sums.append(sim.checksum())


func _tick_online(bits: int) -> void:
	net.tick(bits)
	events.append_array(net.fresh)
	ghosts.append_array(net.watcher.ghosts)
	for e in events:
		if e.id == "over":
			_finish("over", e.step + 1)
	match net.state:
		NetRollback.State.LEFT: _finish("left")
		NetRollback.State.LOST: _finish("lost")
		NetRollback.State.DESYNC:
			_finish("desync")
			_ticks_apart += 1
			if report_path == "" and (net.report.has("other_state") or _ticks_apart > 60):
				_write_report()


## at: the step with which it ended, if that is known; else as far as the buttons of both are certain.
func _finish(how: String, at: int = -1) -> void:
	if ended != "":
		return
	ended = how
	end_step = sim.step_no
	if net != null:
		end_step = at if at >= 0 else mini(net.sure, sim.step_no)
		log.inputs = [net.real[0].slice(0, end_step), net.real[1].slice(0, end_step)]
		log.sums = net.sums.duplicate()
	log.print_number = NetSetup.fingerprint()


## The other one needs nothing more from us, so nobody is hurt when this end goes away.
func may_leave() -> bool:
	return net == null or net.state != NetRollback.State.PLAY or ended != "" and net.other_knows(end_step)


func leave() -> void:
	if net != null:
		net.leave()


## Jumps to any step of a replay, forward or back.
func seek(step: int) -> void:
	step = clampi(step, 0, log.steps)
	var from: int = -1
	for at: int in _marks:
		if at <= step:
			from = maxi(from, at)
	if step < sim.step_no or from > sim.step_no:
		if from < 0:
			sim = NetSetup.make_sim(setup)
		else:
			sim.load_state(_marks[from])
	while sim.step_no < step:
		_play(log.inputs[0][sim.step_no], log.inputs[1][sim.step_no])
	events.clear()
	ended = "" if step < log.steps else "over"


## Everything needed to find the fault: both states, the names of the numbers that differ, and all buttons, so it can be played again.
func _write_report() -> void:
	var r := net.report
	report_path = DUMP % [setup.get("match_no", 0), who]
	var out := {"step": r.step, "who": who, "my_check": str(r.mine), "their_check": str(r.theirs), "setup": setup, "different": NetMatch.differences(r.get("state", []), r.get("other_state", [])),
		"a": NetReplay.pack(net.real[0]), "b": NetReplay.pack(net.real[1]), "my_state": r.get("state", []), "their_state": r.get("other_state", [])}
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(out, "\t"))
	r.different = out.different
	push_warning("The two machines do not agree at step %d: %s. Written to %s" % [r.step, ", ".join(out.different), report_path])


## Names of the numbers of FightSim.save() that are not the same.
static func differences(mine: PackedInt64Array, theirs: PackedInt64Array) -> Array[String]:
	const HEAD: Array[String] = ["step_no", "phase_id", "phase_t", "round", "timer", "wins 0", "wins 1", "winner", "round_winner", "flash", "rng", "right_x", "right_z", "flip", "shots"]
	var out: Array[String] = []
	var one: int = FightBody.SAVED.size() + FightInput.RUNS
	for i in maxi(mine.size(), theirs.size()):
		if i < mine.size() and i < theirs.size() and mine[i] == theirs[i]:
			continue
		var name: String = "number %d" % i
		if i < HEAD.size():
			name = HEAD[i]
		elif i < HEAD.size() + one * 2:
			@warning_ignore("integer_division")
			var body: int = (i - HEAD.size()) / one
			var at: int = (i - HEAD.size()) % one
			name = "fighter %d %s" % [body, FightBody.SAVED[at] if at < FightBody.SAVED.size() else "directions"]
		out.append("%s: %s / %s" % [name, mine[i] if i < mine.size() else "-", theirs[i] if i < theirs.size() else "-"])
	return out
