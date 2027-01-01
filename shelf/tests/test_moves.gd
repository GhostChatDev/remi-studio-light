extends TestKit
## The moves of the shelf: what goes round closes, a blow is fast when the table says so, standing feet stand still, and the printed table is true.

const CHOP: String = "1H_Melee_Attack_Chop"


func run() -> void:
	_library()
	_blows()
	_strides()
	check(FileAccess.get_file_as_string(ShfTables.MOVES) == ShfTables.moves(), "MOVES.md is what the moves say (else: godot --headless --path shelf -s tools/tables.gd)")
	check(ShfTables.moves().count("\n| `") == 95, "and every move is in it once")


func _library() -> void:
	check(ShfMoves.names().size() == 95 and ShfMoves.names("attack").size() == 17, "95 moves, found by a word")
	var jump := 0.0
	var worst := ""
	for move in ShfMoves.names():
		if ShfMoves.loops(move):
			var from := ShfMoves.pose(move, 0.0)
			var to := ShfMoves.pose(move, ShfMoves.steps(move) / ShfMoves.STEPS)
			for joint: String in ["hand_l", "hand_r", "foot_l", "foot_r", "head"]:
				var gap := ShfMoves.point(from, joint).distance_to(ShfMoves.point(to, joint))
				if gap > jump:
					jump = gap
					worst = move
	check(jump < 0.03, "what goes round ends where it began (worst: %s, %.3f m)" % [worst, jump])


func _speed(move: String, joint: String, step: int) -> float:
	return ShfMoves.point(ShfMoves.pose(move, step / 60.0), joint).distance_to(ShfMoves.point(ShfMoves.pose(move, (step - 1) / 60.0), joint)) * 60.0


func _blows() -> void:
	for move: String in ShfMoves.STRIKERS:
		var all := ShfMoves.blows(move)
		var good := not all.is_empty()
		for one in all:
			good = good and one.from <= one.hit and one.hit <= one.to and one.to < ShfMoves.steps(move)
			if one.speed > 0.0 and one.from > ShfMoves.LATE + 1:
				good = good and _speed(move, one.joint, one.hit) > 1.4 * _speed(move, one.joint, one.from - 4)
		check(good, "%s: in its blow the %s is fast, before it is not %s" % [move, all[0].joint if good else "?", all.map(func(b: Dictionary) -> String: return "%d..%d..%d" % [b.from, b.hit, b.to])])
	check(ShfMoves.blows("Dualwield_Melee_Attack_Chop").map(func(b: Dictionary) -> String: return b.joint) == ["tip_r", "tip_l"], "two blades, two blows, right then left")
	check(ShfMoves.blow("Idle").is_empty() and ShfMoves.blow("Cheer").is_empty(), "who stands or cheers hits nobody")
	near(ShfMoves.moment(CHOP, "startup", 1.0) * 60.0, ShfMoves.blow(CHOP).hit, 0.01, "startup ends at the contact, step")
	near(ShfMoves.moment(CHOP, "active", 1.0), ShfMoves.moment(CHOP, "recovery", 0.0), 0.0001, "recovery begins where active ends")
	near(ShfMoves.moment(CHOP, "recovery", 1.0) * 60.0, ShfMoves.steps(CHOP), 0.01, "and ends with the move")


## The body goes on by stride / steps each step: the foot that stands must then stand still in the world.
func _strides() -> void:
	for move: String in ["Walking_A", "Walking_B", "Walking_Backwards", "Running_A", "Running_B", "Running_C"]:
		var way := ShfMoves.stride(move).y / ShfMoves.steps(move)
		var slid := PackedFloat32Array()
		for i in range(1, ShfMoves.steps(move) + 1):
			var was := ShfMoves.pose(move, (i - 1) / 60.0)
			var now := ShfMoves.pose(move, i / 60.0)
			for joint: String in ["foot_l", "foot_r"]:
				if ShfMoves.point(was, joint).y < 0.035 and ShfMoves.point(now, joint).y < 0.035:
					slid.append(absf(ShfMoves.point(now, joint).z - ShfMoves.point(was, joint).z + way))
		var most := 0.0
		for s in slid:
			most += s
		check(slid.size() > 3 and most / slid.size() < 0.012, "%s: a standing foot slides %.1f mm a step in the mean, with %.2f m a loop" % [move, most / maxf(slid.size(), 1.0) * 1000.0, ShfMoves.stride(move).y])
