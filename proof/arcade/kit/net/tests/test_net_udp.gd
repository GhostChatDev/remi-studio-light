extends TestKit
## Two real Godot programs meet over UDP on this machine and play a match to its end; both must have seen the same one.
## Also what a player sees when nobody is there or the port is taken.

const PORT: int = 47921


func run() -> void:
	check(NetEnet.parse("192.168.1.20") == ["192.168.1.20", NetEnet.PORT] and NetEnet.parse(" host:99 ") == ["host", 99] and NetEnet.parse("a:b").is_empty() and NetEnet.parse("").is_empty() and NetEnet.parse("a:70000").is_empty(), "addresses are read as people type them")
	var files: Array[String] = []
	var ids: Array[int] = []
	for i in 2:
		files.append(ProjectSettings.globalize_path("user://udp_%d.json" % i))
		DirAccess.remove_absolute(files[i])
		ids.append(OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "kit/net/tests/net_peer.gd", "--", ["host", "join"][i], str(PORT), str(40 + i), files[i], "8"]))
	var began := Time.get_ticks_msec()
	while Time.get_ticks_msec() - began < 50000 and ids.any(func(id: int) -> bool: return OS.is_process_running(id)):
		OS.delay_msec(50)
	for id in ids:
		if OS.is_process_running(id):
			OS.kill(id)
	var seen: Array = files.map(func(f: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(f)))
	check(seen[0] is Dictionary and seen[1] is Dictionary, "both programs wrote down what they saw")
	if not (seen[0] is Dictionary and seen[1] is Dictionary):
		return
	for i in 2:
		var s: Dictionary = seen[i]
		print("NET UDP: end %d: %s after %d steps, went back %d times (deepest %d), ping %.1f ms, worst tick %.2f ms, %d packets of %d bytes" % [i, s.ended, s.get("steps", 0), s.get("rollbacks", 0), s.get("deepest", 0), s.get("ping", 0), s.get("worst_us", 0) / 1000.0, s.get("packets", 0), s.get("bytes", 0) / maxi(1, s.get("packets", 1))])
	check(seen[0].ended == "over" and seen[1].ended == "over", "the match came to its end at both (%s, %s)" % [seen[0].ended, seen[1].ended])
	check(seen[0].setup == seen[1].setup and seen[0].winner == seen[1].winner and seen[0].steps == seen[1].steps, "same setup, same length, same winner")
	check(seen[0].a == seen[1].a and seen[0].b == seen[1].b and seen[0].a != seen[0].b, "same buttons of both")
	var n: int = mini(seen[0].sums.size(), seen[1].sums.size())
	check(n >= 20 and seen[0].sums.slice(0, n) == seen[1].sums.slice(0, n) and seen[0].wrong == -1 and seen[1].wrong == -1, "%d check numbers are equal, and one machine alone comes to the same" % n)
	_taken_and_empty()


func _taken_and_empty() -> void:
	var one := NetEnet.host(PORT + 1)
	var two := NetEnet.host(PORT + 1)
	check(one.state == NetLine.OPENING and two.state == NetLine.CLOSED and two.trouble.contains("in use"), "a port that is taken is said so")
	var guest := NetEnet.join("127.0.0.1", PORT + 1)
	var third := NetEnet.join("127.0.0.1", PORT + 1)
	for i in 100:
		for line: NetEnet in [one, guest, third]:
			line.poll()
		OS.delay_msec(2)
	check(one.state == NetLine.OPEN and guest.state == NetLine.OPEN and third.state != NetLine.OPEN, "one guest comes in, a second one does not")
	guest.close()
	for i in 20:
		one.poll()
		OS.delay_msec(2)
	check(one.state == NetLine.CLOSED and one.trouble != "", "closing is seen at the other end: %s" % one.trouble)
	one.close()
	third.close()
	var lost := NetEnet.join("127.0.0.1", PORT + 7)
	lost._began -= NetEnet.OPENING_MS + 1
	lost.poll()
	check(lost.state == NetLine.CLOSED and lost.trouble.contains("Nobody"), "nobody there: %s" % lost.trouble)
	lost.close()
