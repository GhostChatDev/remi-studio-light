extends SceneTree
## One of two real programs of test_net_udp.gd: meets the other one over UDP, plays a match with random hands at real speed
## or faster, and writes what it saw.   godot --headless -s kit/net/tests/net_peer.gd -- host|join <port> <hands> <file> <ms per step>


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var host: bool = args[0] == "host"
	var line: NetEnet = NetEnet.host(args[1].to_int()) if host else NetEnet.join("127.0.0.1", args[1].to_int())
	var lobby := NetLobby.new(line, host, args[0])
	lobby.extra = {"rounds": 1, "clock": 1200, "intro": 30}
	lobby.me.ready = true
	var rng := RandomNumberGenerator.new()
	rng.seed = args[2].to_int()
	var step_us: int = int(args[4].to_float() * 1000.0)
	var bout: NetMatch
	var last: int = 0
	var after: int = 0
	var next: int = Time.get_ticks_usec()
	var began: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - began < 45000 and after < 40:
		next += step_us
		OS.delay_usec(maxi(0, next - Time.get_ticks_usec()))
		if bout == null:
			lobby.tick()
			if lobby.setup.is_empty():
				if lobby.trouble != "":
					break
				continue
			bout = NetMatch.online(lobby.setup, line, 0 if host else 1)
			bout.net.prelude = lobby.start_packet
		last = NetBench.mash(rng, last)
		bout.tick(last)
		line.flush()
		if bout.ended != "" and bout.may_leave():
			after += 1
	var out := {"trouble": lobby.trouble, "ended": "never"}
	if bout != null:
		bout.leave()
		out = {"trouble": lobby.trouble, "ended": bout.ended, "winner": bout.sim.winner, "steps": bout.end_step, "wrong": bout.log.first_wrong(), "sums": Array(bout.log.sums).map(str), "setup": str(bout.setup),
			"rollbacks": bout.net.rollbacks, "deepest": bout.net.deepest, "ping": bout.net.ping, "worst_us": bout.net.worst_us, "bytes": line.bytes_out, "packets": line.packets_out, "a": NetReplay.pack(bout.log.inputs[0]), "b": NetReplay.pack(bout.log.inputs[1])}
	line.close()
	var file := FileAccess.open(args[3], FileAccess.WRITE)
	file.store_string(JSON.stringify(out))
	file.close()
	quit()
