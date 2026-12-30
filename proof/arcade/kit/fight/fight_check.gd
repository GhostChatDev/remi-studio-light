@warning_ignore_start("integer_division")
class_name FightCheck
extends RefCounted
## Reads a character like a strict tester: every move must be fair, reachable, drawable and part of no endless loop.

const LOOPS: Array[String] = ["idle", "guard_idle", "walk_f", "walk_b", "run", "crouch", "block_high", "block_low", "fall", "wall_slide", "climb", "win", "lie", "dizzy",
	"talk", "aim_f", "aim_up", "aim_down", "crouch_aim"]
const CLIPS: Array[String] = ["jab_l", "jab_r", "hook", "body_blow", "uppercut", "overhead", "elbow", "backfist", "palm", "low_kick", "front_kick", "mid_kick",
	"high_kick", "spin_kick", "sweep", "knee", "axe_kick", "flying_kick", "air_punch", "air_kick", "throw", "projectile", "super_pose", "shoulder", "slide",
	"dash", "backdash", "side_step_l", "side_step_r", "roll", "jump", "land", "get_up", "sword_1", "sword_2", "sword_3", "sword_air", "sword_up", "shoot",
	"shoot_up", "throw_item", "use", "crouch_punch", "crouch_kick", "crouch_upper"]
## The clips of a body that stays down: what is out of reach of high attacks must look like it.
const LOW_CLIPS: Array[String] = ["crouch_punch", "crouch_kick", "crouch_upper", "sweep", "slide"]
const STUNS: Array[String] = ["hit_high", "hit_mid", "hit_low", "hit_crouch", "hit_air", "launched", "knockdown", "wall_splat", "thrown", "ko"]
const K := FightMove.Kind
const L := FightMove.Level
const E := FightMove.Effect


static func problems(c: FightData) -> Array[String]:
	var out: Array[String] = []
	var arena: bool = c.kind == "arena_3d"
	if c.kind != "arena_3d" and c.kind != "classic_2d":
		out.append("%s: kind \"%s\" is not known" % [c.id, c.kind])
	if c.hp < 100 or c.walk_f <= 0 or c.walk_b <= 0:
		out.append("%s: health or walking speed is missing" % c.id)
	var seen: Dictionary = {}
	for m in c.moves:
		_keys(c, m, out)
		_frames(c, m, arena, out)
		_fairness(m, arena, out)
		if m.buttons != 0 and m.from != 0 and m.kind != K.SNUFF:
			for bit: int in FightMove.FROMS.values():
				var key: String = "%d %s" % [bit, m.cmd]
				if m.from & bit:
					if seen.has(key):
						out.append("%s: same command and stance as %s" % [m.id, seen[key]])
					seen[key] = m.id
	_whole_character(c, arena, out)
	_loops(c, out)
	return out


static func _keys(c: FightData, m: FightMove, out: Array[String]) -> void:
	var d: Dictionary = c.raw.moves[m.id]
	for key: String in d:
		if not FightMove.KEYS.has(key):
			out.append("%s: \"%s\" is not a known key" % [m.id, key])
	for pair: Array in [["kind", FightMove.KINDS], ["level", FightMove.LEVELS], ["effect", FightMove.EFFECTS], ["ch", FightMove.EFFECTS]]:
		if d.has(pair[0]) and not pair[1].has(d[pair[0]]):
			out.append("%s: %s \"%s\" is not known" % [m.id, pair[0], d[pair[0]]])
	if not CLIPS.has(m.clip):
		out.append("%s: there is no attack clip \"%s\"" % [m.id, m.clip])
	elif m.low_body and not LOW_CLIPS.has(m.clip):
		out.append("%s: it is done crouching, but \"%s\" shows a standing body" % [m.id, m.clip])
	if String(d.get("from", "")) != "string" and m.buttons == 0:
		out.append("%s: the command \"%s\" cannot be read" % [m.id, m.cmd])
	for word in String(d.get("from", "")).split(",", false):
		if not FightMove.FROMS.has(word):
			out.append("%s: stance \"%s\" is not known" % [m.id, word])
	for word: String in d.get("cancel", []):
		if not FightMove.KINDS.has(word) and c.place(word) < 0:
			out.append("%s: cancels into \"%s\", which does not exist" % [m.id, word])
	for way: Dictionary in d.get("next", []):
		if c.place(way.get("to", "")) < 0:
			out.append("%s: goes on to \"%s\", which does not exist" % [m.id, way.get("to", "")])
		elif FightInput.parse(way.get("cmd", "")).is_empty():
			out.append("%s: the follow-up command \"%s\" cannot be read" % [m.id, way.get("cmd", "")])
	for way in m.next:
		if way[4] < way[3] or way[5] <= m.startup or way[5] > m.total or way[4] > m.total:
			out.append("%s: the window for %s does not fit into the move" % [m.id, c.moves[way[2]].id])


static func _frames(c: FightData, m: FightMove, arena: bool, out: Array[String]) -> void:
	if m.startup < 3 or m.active < 1 or m.recovery < 1:
		out.append("%s: startup, active and recovery need at least 3, 1 and 1 steps" % m.id)
	if m.total > 120:
		out.append("%s: %d steps is too long for one move" % [m.id, m.total])
	if m.far <= m.near or m.high_y <= m.low_y or m.wide <= 0:
		out.append("%s: the box is empty" % m.id)
	if m.damage <= 0 or m.damage * 100 > c.hp * 36:
		out.append("%s: damage %d is outside 1 to 36 percent of a full bar" % [m.id, m.damage])
	if m.from == FightMove.From.AIR:
		return
	if m.reach(330) < 660:
		out.append("%s: cannot reach anyone (%d mm)" % [m.id, m.reach(330)])
	if m.level != L.THROW and (m.blockstun < 1 or m.hitstun < 1 and m.keeps_standing()):
		out.append("%s: no time in stun is left with these numbers" % m.id)
	if arena and m.shot_speed > 0:
		out.append("%s: shots belong to the 2D rules" % m.id)
	if m.rise_to > m.total:
		out.append("%s: it ends before it is back on the floor" % m.id)


static func _fairness(m: FightMove, arena: bool, out: Array[String]) -> void:
	var fastest: int = 10 if arena else 4
	if m.kind != K.STRING and m.level != L.THROW and m.from != FightMove.From.AIR and m.kind != K.SPECIAL and m.kind != K.SUPER and m.startup < fastest:
		out.append("%s: hits after %d steps; nothing may be faster than %d" % [m.id, m.startup, fastest])
	if m.from == FightMove.From.AIR:
		return
	if m.level == L.THROW:
		if arena and (m.break_window < 14 or m.break_window > 20 or m.break_buttons == 0):
			out.append("%s: a throw needs a button to break it and 14 to 20 steps for it" % m.id)
		if m.hold_steps < m.break_window + 24:
			out.append("%s: the throw is over before it can be broken" % m.id)
		if m.recovery < 18:
			out.append("%s: a missed throw must be punishable" % m.id)
		return
	var best: int = 1 if m.startup <= (12 if arena else 5) else (4 if m.startup < 20 else 8)
	if m.adv_block > best and m.shot_speed == 0:
		out.append("%s: %+d on block is too good for a move that starts in %d" % [m.id, m.adv_block, m.startup])
	if arena and m.effect == E.LAUNCH and m.kind != K.STRING and m.kind != K.SNUFF and m.adv_block > -10:
		out.append("%s: a launcher must be punishable (%+d on block, -10 or worse is wanted)" % [m.id, m.adv_block])
	if not arena and m.effect == E.LAUNCH and m.adv_block > -8:
		out.append("%s: a launcher must be punishable (%+d on block)" % [m.id, m.adv_block])
	if m.level == L.LOW:
		if arena and m.startup < 13:
			out.append("%s: a low in %d steps cannot be seen or guessed" % [m.id, m.startup])
		if arena and not m.keeps_standing() and m.adv_block > -13:
			out.append("%s: a low that knocks down must cost more when guarded" % m.id)
	if m.level == L.OVERHEAD and not arena and m.startup < 18:
		out.append("%s: an overhead in %d steps cannot be seen" % [m.id, m.startup])
	if m.armor_hits > 0 and (m.startup < 16 or m.adv_block > -8):
		out.append("%s: armour needs 16 steps or more before the hit and must be punishable" % m.id)
	if m.safe_to >= m.safe_from and m.safe_to > 0 and m.adv_block > -15 and m.kind != K.SUPER:
		out.append("%s: a move that nothing can hit must be punishable on block" % m.id)
	if arena and mini(m.track_left, m.track_right) >= 120 and m.startup < 15:
		out.append("%s: it follows to both sides and is too fast for that" % m.id)
	if m.kind == K.SUPER and m.meter_cost < 500:
		out.append("%s: a super must cost meter" % m.id)


## A character needs an answer to everything the rules can ask.
static func _whole_character(c: FightData, arena: bool, out: Array[String]) -> void:
	var has: Dictionary = {}
	for m in c.moves:
		has[FightMove.KINDS[m.kind]] = true
		has[FightMove.LEVELS[m.level]] = true
		has[FightMove.EFFECTS[m.effect]] = true
		if m.startup <= (10 if arena else 5) and m.kind == K.NORMAL:
			has["fast normal"] = true
		if m.armor_hits > 0:
			has["armour"] = true
		if mini(m.track_left, m.track_right) >= 120:
			has["homing"] = true
		if m.from == FightMove.From.AIR:
			has["air attack"] = true
		if m.from == FightMove.From.DOWN:
			has["get-up attack"] = true
	var wanted: Array = ["normal", "super", "throw", "lantern", "snuff", "low", "launch", "fast normal", "air attack"]
	wanted.append_array(["string", "splat", "armour", "homing", "get-up attack"] if arena else ["special", "command", "overhead", "knockdown"])
	for word: String in wanted:
		if not has.has(word):
			out.append("%s: has no %s" % [c.id, word])
	for combo: Dictionary in c.combos:
		for move_id: String in combo.get("start", []) + combo.get("then", []):
			if move_id != "dash" and c.place(move_id) < 0:
				out.append("%s: a combo uses \"%s\", which does not exist" % [c.id, move_id])


## Follows every way one hit leads into the next while the other one still cannot act. Such a way must never come back to its start.
static func _loops(c: FightData, out: Array[String]) -> void:
	var ways: Dictionary = {}
	for m in c.moves:
		var to: Array[int] = []
		if m.keeps_standing() and m.from != FightMove.From.AIR:
			for n in c.moves:
				if n.from & (FightMove.From.STAND | FightMove.From.CROUCH) and n.level != L.THROW and n.meter_cost == 0 and n.motion & 192 == 0 and n.kind != K.LANTERN and n.kind != K.SNUFF:
					if m.adv_hit >= n.startup or m.cancel_ids.has(n.index) or (m.cancel_kinds >> n.kind) & 1:
						to.append(n.index)
			for way in m.next:
				to.append(way[2])
		ways[m.index] = to
	var state: Dictionary = {}
	for m in c.moves:
		if not state.has(m.index):
			_visit(c, ways, state, m.index, [], out)


static func _visit(c: FightData, ways: Dictionary, state: Dictionary, at: int, path: Array, out: Array[String]) -> void:
	state[at] = 1
	path.append(at)
	for to: int in ways[at]:
		if state.get(to, 0) == 1:
			var names: Array = path.slice(path.find(to)).map(func(i: int) -> String: return c.moves[i].id)
			out.append("endless loop: %s and again" % ", ".join(names))
		elif not state.has(to):
			_visit(c, ways, state, to, path, out)
	path.pop_back()
	state[at] = 2
