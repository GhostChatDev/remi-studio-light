extends TestKit
## A game brings its own weapon and its own clip to a body of the kit.


func run() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["ren_hale"])
	root.add_child(b)
	b.hold("sword")
	b.snap("sword_1", "active", 0.0)
	var blade: Vector3 = b.joint("tip") - b.joint("hand_r")
	b.hold_own(Node3D.new(), Vector3(0, 0, -2.0))
	var pole: Vector3 = b.joint("tip") - b.joint("hand_r")
	check(pole.length() > 1.8 and rad_to_deg(pole.angle_to(blade)) < 6.0, "an own weapon points like the sword, %.2f m long" % pole.length())
	b.hold("")
	check(b.joint("tip") == b.joint("hand_r"), "and can be laid down")
	var before: int = RigClips.names().size()
	RigClips.add({"test_own": {"kind": "loop", "keys": [[0.0, "stand"], [1.0, "stand"]]}, "idle": {"kind": "loop", "keys": []}})
	b.snap("test_own", "loop", 0.5)
	check(b.clip == "test_own" and RigClips.names().size() == before + 1 and RigClips.find("idle").times.size() > 2, "a clip of a game's own is found; a ready one stays as it is")
	b.free()
