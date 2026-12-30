extends TestKit
## Every character's data is fair and whole, and the checker really finds each kind of mistake.


func run() -> void:
	for kind: String in ["arena_3d", "classic_2d"]:
		for id in FightData.ids(kind):
			var c := FightData.load_id(id)
			var found := c.problems()
			for problem in found:
				print("  ", id, ": ", problem)
			check(c.kind == kind and found.is_empty(), "%s: no problems in %d moves" % [c.name, c.moves.size()])
			check(c.moves.size() >= (25 if kind == "arena_3d" else 18), "%s has enough moves" % c.name)
	_finds("faster", "jab", {"frames": [8, 2, 15]})
	_finds("too good", "jab", {"adv": [8, 3]})
	_finds("launcher must be punishable", "crane", {"adv": [0, -5]})
	_finds("no attack clip", "jab", {"clip": "sleep"})
	_finds("shows a standing body", "crouch_jab", {"clip": "jab_l"})
	_finds("endless loop", "jab", {"adv": [11, 1]})
	_finds("endless loop", "cross", {"next": [{"cmd": "LP", "to": "cross", "at": 15}]})
	_finds("does not exist", "jab", {"next": [{"cmd": "RP", "to": "nothing"}]})
	_finds("not a known key", "jab", {"dammage": 3})
	_finds("same command", "cross", {"cmd": "LP"})
	_finds("needs a button to break", "grapple_l", {"window": 5})
	_finds("low in 9 steps", "shin", {"frames": [9, 2, 21]})
	_finds("armour needs", "icebreaker", {"frames": [12, 3, 28]})
	_finds("cannot reach", "boot", {"box": [0, 200]})
	_finds("window for", "jab", {"next": [{"cmd": "RP", "to": "jab_cross", "at": 60}]})
	_finds("follows to both sides", "roundhouse", {"track": [200, 200]})
	_finds("outside 1 to 36", "anvil", {"damage": 90})


## Breaks one move of Tove and looks for the right complaint.
func _finds(words: String, move_id: String, change: Dictionary) -> void:
	var raw: Dictionary = FightData.load_id("tove").raw.duplicate(true)
	raw.moves[move_id].merge(change, true)
	var found := FightData.from_dict(raw).problems()
	check(found.any(func(p: String) -> bool: return p.contains(words)), "the checker sees \"%s\" (%s)" % [words, move_id])
