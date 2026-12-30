class_name NetSetup
extends RefCounted
## What two machines must know to start the same match, as a small dictionary:
##   {"rules": "arena_3d", "a": "tove", "b": "idris", "seed": 7}      optional: "rounds" (to win), "clock" (steps of a round), "intro" (steps)
## A fighter is a name of the kit, or a path to a .json file of the game's own. "a_more" / "b_more" change it: a dictionary laid
## over its data, move by move. Only for matches made on this machine (a rival of a tour) and their replays, never from outside.

const PROTOCOL: int = 1              # goes up when the packets change

static var _print: int = 0


static func make_sim(setup: Dictionary) -> FightSim:
	var rules := FightRules.of_kind(setup.rules)
	rules.rounds_to_win = setup.get("rounds", rules.rounds_to_win)
	rules.round_steps = setup.get("clock", rules.round_steps)
	rules.intro_steps = setup.get("intro", rules.intro_steps)
	return FightSim.new(rules, fighter(setup.a, setup.get("a_more", {})), fighter(setup.b, setup.get("b_more", {})), setup.seed)


static func fighter(which: String, more: Dictionary = {}) -> FightData:
	if not more.is_empty():
		return FightData.from_dict(laid_over(fighter(which).raw, more))
	if which.ends_with(".json"):
		return FightData.from_dict(JSON.parse_string(FileAccess.get_file_as_string(which)))
	return FightData.load_id(which)


## A copy of `base` with everything in `more` in its place, also inside of inner dictionaries.
static func laid_over(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate(true)
	for key: Variant in more:
		out[key] = laid_over(out[key], more[key]) if out.get(key) is Dictionary and more[key] is Dictionary else more[key]
	return out


## Faults of a setup that came from outside, in plain words; empty = fine. `known` lists the fighters by kind of rules.
static func problems(setup: Variant, known: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not setup is Dictionary:
		return ["the setup cannot be read"]
	var s: Dictionary = setup
	if not s.get("rules") is String or not known.has(s.rules):
		return ["unknown rules"]
	for side: String in ["a", "b"]:
		if not s.get(side) is String or not (known[s.rules] as Array).has(s[side]):
			out.append("unknown fighter")
	if s.has("a_more") or s.has("b_more"):
		out.append("changed fighters are not allowed over a line")
	for key: String in ["seed", "rounds", "clock", "intro"]:
		if (key == "seed" or s.has(key)) and (not s.get(key) is int or s[key] < 0 or s[key] > 0x7fffffff):
			out.append("%s is not a number that can be used" % key)
	if s.get("rounds", 1) is int and (s.get("rounds", 1) < 1 or s.get("rounds", 1) > 9):
		out.append("rounds must be 1 to 9")
	return out


static func known_fighters() -> Dictionary:
	return {"arena_3d": FightData.ids("arena_3d"), "classic_2d": FightData.ids("classic_2d")}


## A number that differs as soon as rules or fighters differ in any way that shows: a short fixed match of every pair is
## played and its end is the fingerprint. Two machines compare it before a match, a replay before it is shown.
static func fingerprint() -> int:
	if _print == 0:
		var h: PackedInt64Array = [PROTOCOL]
		var known := known_fighters()
		for kind: String in known:
			for id: String in known[kind]:
				var sim := make_sim({"rules": kind, "a": id, "b": known[kind][0], "seed": 5, "intro": 0})
				var n: int = 12345
				for i in 600:
					if i % 7 == 0:
						n = (n * 1103515245 + 12345) & 0x7fffffff
					sim.step((n >> 9) & 0x3ff, (n >> 17) & 0x3ff)
				h.append(sim.checksum())
		_print = FightMath.check_number(h)
	return _print
