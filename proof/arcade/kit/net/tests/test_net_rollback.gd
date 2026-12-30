extends NetBench
## Two ends over made lines of every quality: they must come to the same match, and to the one a single machine plays with the same buttons.

const STEPS: int = 2400


func run() -> void:
	for ping: int in [0, 50, 120, 200]:
		for loss: float in [0.0, 0.05, 0.2]:
			_line(ping, loss, "arena_3d" if loss != 0.05 else "classic_2d")
	_all_delays()
	_start_apart()
	_clock_drift()


func _line(ping: int, loss: float, kind: String) -> void:
	var lines := NetLoop.pair(ping + int(loss * 100.0) + 7, ping / 2.0, ping * 0.15, loss)
	lines[0].wire.twice = 0.03 if loss > 0.0 else 0.0
	var nets := ends(kind, lines, 2 if ping < 100 else 3)
	var ticks := run_ends(nets, STEPS, ping + 3)
	var same := _same(nets, kind, STEPS)
	var w := lines[0].wire
	check(ticks > 0 and same, "%s, ping %d, jitter %d, %d%% loss: %d steps the same at both ends and as on one machine" % [kind, ping, ping * 0.15, loss * 100, STEPS])
	for n in nets:
		print("NET: ping %d loss %d%% | end %d: measured ping %.0f, loss %.0f%%, back %d times, deepest %d, %d played again, stood still %d, gave away %d, worst tick %.2f ms, %d bytes a second" % [ping, loss * 100, n.who, n.ping, n.loss * 100, n.rollbacks, n.deepest, n.replayed, n.waits, n.syncs, n.worst_us / 1000.0, n.line.bytes_out * 60 / ticks])
	check(ticks < STEPS * 1.06, "it runs at full speed: %d ticks for %d steps" % [ticks, STEPS])
	near(nets[0].ping, ping * 1.15, 20 + ping * 0.1, "the ping on the panel is true")
	near(nets[0].loss, loss, 0.12, "and so is the loss")
	if ping >= 120:
		check(nets[0].rollbacks > 300 and nets[1].rollbacks > 300 and nets[0].deepest <= 8, "both had to go back (%d and %d times), never more than 8 steps" % [nets[0].rollbacks, nets[1].rollbacks])
	elif loss == 0.0:
		check(nets[0].rollbacks == 0, "a delay of 2 steps hides a ping of %d whole" % ping)
	if loss == 0.2:
		check(w.lost > STEPS * 0.3, "%d of %d packets were really lost, %d overtaken" % [w.lost, w.sent, w.overtaken])


## Checks all agreed numbers and the last final state against a match without a line.
func _same(nets: Array[NetRollback], kind: String, steps: int) -> bool:
	if nets[0].state != NetRollback.State.PLAY or nets[1].state != NetRollback.State.PLAY:
		return false
	var a := nets[0].real[0]
	var b := nets[1].real[1]
	for n in nets:
		if n.real[0].slice(0, steps) != a.slice(0, steps) or n.real[1].slice(0, steps) != b.slice(0, steps):
			return false
	@warning_ignore("integer_division")
	var checks_made: int = steps / 30
	var sim := fight(kind)
	for i in steps:
		if i > 0 and i % 30 == 0 and i / 30 <= checks_made - 1:
			@warning_ignore("integer_division")
			var k: int = i / 30 - 1
			if nets[0].sums[k] != sim.checksum() or nets[1].sums[k] != sim.checksum():
				return false
		sim.step(a[i], b[i])
	return nets[0].sums.size() >= checks_made - 1


func _all_delays() -> void:
	var back: Array[int] = []
	var good := true
	for delay in 5:
		var nets := ends("arena_3d", NetLoop.pair(5, 40.0, 5.0, 0.02), delay, 10)
		run_ends(nets, 900, 9)
		good = good and _same(nets, "arena_3d", 900)
		back.append(nets[0].replayed)
	check(good and back[0] > back[2] and back[2] > back[4], "delay 0 to 4 all agree, and more delay means fewer steps played again: %s" % str(back))
	var uneven := NetLoop.pair(5, 40.0, 5.0, 0.02)
	var two: Array[NetRollback] = [NetRollback.new(fight("arena_3d"), uneven[0], 0, 0), NetRollback.new(fight("arena_3d"), uneven[1], 1, 4)]
	run_ends(two, 900, 9)
	check(_same(two, "arena_3d", 900), "each end may have its own delay")


func _start_apart() -> void:
	var nets := ends("arena_3d", NetLoop.pair(3, 30.0, 4.0, 0.01))
	run_ends(nets, 1500, 5, 7)
	near(nets[0].now - nets[1].now, 0, 1, "one began 7 steps early: at the end they are level")
	check(nets[0].syncs + nets[0].waits >= 4 and nets[1].syncs <= 3, "the early one waited (%d), the late one did not (%d)" % [nets[0].syncs + nets[0].waits, nets[1].syncs])


func _clock_drift() -> void:
	var nets := ends("arena_3d", NetLoop.pair(3, 30.0, 4.0, 0.01))
	run_ends(nets, 2400, 5, 0, 100)
	check(absi(nets[0].now - nets[1].now) <= 2 and nets[0].syncs >= 15 and nets[0].syncs <= 40, "a clock that is 1%% faster gives away %d single ticks and stays level (%d)" % [nets[0].syncs, nets[0].now - nets[1].now])
