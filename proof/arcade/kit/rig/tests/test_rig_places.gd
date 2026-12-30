extends TestKit
## Few pictures of a clip still show its poses: the wind-up, the contact, the way out; and no two of them are the same.


func run() -> void:
	var blows := 0
	var bad: Array[String] = []
	for id in RigClips.names():
		var c := RigClips.find(id)
		for phase in RigClips.phases(id):
			for n in range(1, 9):
				var at := RigPlaces.of(id, phase, n)
				var sorted := at.duplicate()
				sorted.sort()
				if at.size() != n or at != sorted or at[0] < 0.0 or at[-1] > 1.0 or range(n - 1).any(func(i: int) -> bool: return at[i + 1] - at[i] < 0.002):
					bad.append("%s %s %d: %s" % [id, phase, n, at])
		if c.kind != "move" or c.strike == "" or id.begins_with("shoot"):
			continue
		blows += 1
		for n in [2, 3]:
			var out := RigPlaces.of(id, "startup", n)
			var hit := RigPlaces.of(id, "active", n)
			var contact := RigPlaces._way(c, 1.0, 1.0)
			# No moment of the startup is much farther from the blow than the best picture of it.
			var widest := 0.0
			for i in 50:
				widest = maxf(widest, RigPlaces._way(c, i / 50.0, 1.0))
			var best := 0.0
			for t in out:
				best = maxf(best, RigPlaces._way(c, t, 1.0))
			if best < widest * 0.5 or contact != 0.0 or hit[0] != 0.0 or out[-1] > RigPlaces.LATE:
				bad.append("%s with %d: the wind-up %.1f of %.1f m, active from %.2f, startup until %.2f" % [id, n, best, widest, hit[0], out[-1]])
			if RigPlaces._way(c, out[-1], 1.0) < 0.35 or RigPlaces._way(c, out[0], out[1]) < 0.1:
				bad.append("%s with %d: two pictures of the startup look the same" % [id, n])
	check(blows > 25, "%d blows looked at" % blows)
	for line in bad:
		print("  ", line)
	check(bad.is_empty(), "places in order, the wind-up in it, the contact first in active, nothing twice (%d wrong)" % bad.size())
	check(RigPlaces.of("sword_up", "startup", 2) == PackedFloat32Array([0.55, 0.8]), "two pictures of a rising cut: low behind him, then on its way up")
	check(RigPlaces.of("sword_2", "startup", 2) == PackedFloat32Array([0.3, 0.42]) and RigPlaces.of("sword_2", "startup", 4).size() == 4, "a flat cut round the body: places chosen by eye, as long as they are enough")
	check(RigPlaces.of("walk_f", "loop", 4) == PackedFloat32Array([0.0, 0.25, 0.5, 0.75]), "a loop is cut evenly")
	check(RigPlaces.of("ko", "stun", 3)[-1] == 1.0 and RigPlaces.of("hit_mid", "stun", 2)[-1] < 1.0, "who falls is seen lying, who is hit is not seen standing again")
