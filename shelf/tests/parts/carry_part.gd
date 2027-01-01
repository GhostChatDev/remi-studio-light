extends TestKit
## Runs inside a small game with the kit `rig` and the item `moves` (test_carry.gd makes it): the people of the studio play the moves of the animator.

const MOVES: Array[String] = ["1H_Melee_Attack_Chop", "2H_Melee_Attack_Slice", "Running_A", "Unarmed_Melee_Attack_Kick", "Death_A"]


func run() -> void:
	var clips := ShfCarry.rig_clips(MOVES)
	RigClips.add(clips)
	check(RigClips.has("Running_A") and clips["Running_A"].kind == "loop" and clips["1H_Melee_Attack_Chop"].kind == "move" and clips["Death_A"].kind == "stun", "a run goes round, a blow has three parts, a death one")
	check(clips["1H_Melee_Attack_Chop"].strike == "hand_r" and clips["Unarmed_Melee_Attack_Kick"].strike == "foot_r", "and the clip knows what strikes")
	near(clips["Running_A"].stride, ShfMoves.stride("Running_A").y * 0.93 / 0.519, 0.001, "metres in one round of the run, for longer legs")
	for look: String in RigLooks.ALL.keys().slice(0, 4):
		var body := RigBody3.build(RigLooks.ALL[look])
		root.add_child(body)
		_chop(body, look)
		_slice(body, look)
		_kick(body, look)
		body.snap("Death_A", "stun", 1.0)
		check(body.joint("head").y < 0.27 and body.joint("hips").y < 0.2, "%s lies on the floor at the end (head %.2f m, hips %.2f m)" % [look, body.joint("head").y, body.joint("hips").y])
		body.free()


func _chop(body: RigBody3, look: String) -> void:
	body.hold("sword")
	body.snap("1H_Melee_Attack_Chop", "startup", 0.85)
	var above := body.joint("tip")
	body.snap("1H_Melee_Attack_Chop", "active", 0.0)
	var contact := body.joint("tip")
	check(above.y > body.joint("head").y and above.y > contact.y + 0.4 and contact.z < -0.9, "%s: the sword comes from above, at the contact its end is %.2f m ahead" % [look, -contact.z])
	body.snap("1H_Melee_Attack_Chop", "startup", 0.4)
	near(body.joint("foot_l").y, 0.032, 0.03, "%s: before it hops into the blow the foot is on the floor" % look)


## Two hands stay on one handle for the whole blow.
func _slice(body: RigBody3, look: String) -> void:
	var most := 0.0
	for phase in ShfMoves.PHASES:
		for k in 6:
			body.snap("2H_Melee_Attack_Slice", phase, k / 5.0)
			var gap := body.joint("hand_l") - body.joint("hand_r")
			var blade := (body.joint("tip") - body.joint("hand_r")).normalized()
			most = maxf(most, (gap - blade * gap.dot(blade)).length())
			most = maxf(most, gap.length() - 0.27)         # big arms lay their fists a little further apart
	check(most < 0.1, "%s: the left fist stays on the handle, %.0f mm off at most" % [look, most * 1000.0])


func _kick(body: RigBody3, look: String) -> void:
	body.snap("Unarmed_Melee_Attack_Kick", "active", 0.0)
	var foot := body.joint("foot_r")
	check(foot.z < -0.45 and foot.y > 0.5, "%s kicks %.2f m ahead, %.2f m high" % [look, -foot.z, foot.y])
