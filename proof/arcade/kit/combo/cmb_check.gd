class_name CmbCheck
extends RefCounted
## Reads a combo list and tells what it is worth: each move measured in the engine, loops, moves nobody reaches, blows that do not hold the foe.
##   var got := await CmbCheck.run(tree, CmbList.open("res://game/hero.json"))        {moves, juggle, problems, hints}
##   print("\n".join(CmbCheck.told(got)))                                             a table in plain words; the command is tools/check.gd

const TRIES: int = 6                   # players who hit without end, to find the longest juggle
const JUGGLE_STEPS: int = 420


static func run(tree: SceneTree, list: CmbList, foe: String = "grunt") -> Dictionary:
	var got := {"moves": [], "juggle": {"blows": 0, "steps": 0, "row": []}, "problems": list.problems(), "hints": [], "foe": foe}
	if not got.problems.is_empty():
		return got
	var foes := CmbFoe.kinds(list.foes_file())
	got.problems.append_array(endless(list, foes.get(foe, foes.dummy)))
	got.hints = loose(list) + no_picture(list)
	var seen := {}
	for r in list.rows():
		if not seen.has(r.move):
			seen[r.move] = true
			got.moves.append(await _measure(tree, list, r))
			if got.moves[-1].contact == 0:
				got.problems.append("%s: it meets nobody, not even a foe right before her: look at its reach and high" % r.move)
	got.juggle = await longest_juggle(tree, list, foe)
	var most := int(foes[foe].juggle)
	if most > 0 and got.juggle.blows > most * 2:
		got.problems.append("a juggle of %d blows on a %s, more than twice its limit of %d: some blows cost too little" % [got.juggle.blows, foe, most])
	return got


# --- each move -------------------------------------------------------------------------------------------------------------------------------------

## Presses the row that leads to it, against a dummy in the best place, and looks what happens.
static func _measure(tree: SceneTree, list: CmbList, r: Dictionary) -> Dictionary:
	var m: Dictionary = list.moves[r.move]
	var hall := Node2D.new()
	tree.root.add_child(hall)
	var s := CmbScene.make(hall, CmbScene.yard(40), {"list": list, "camera": false, "feel": false})
	var floor_y := s.hero.position.y
	var air: bool = r.book == "air"
	var foe := s.foe("dummy", Vector2(s.hero.position.x + 0.75 * s.tall, floor_y), {"patience": 0, "juggle": 0})
	var hands := CmbHands.new(s.hero)
	s.hero.control = hands.bits
	hands.press(CmbHands.row(list, r.book, r.path))
	var out := {"id": r.move, "row": r.path if not air else "in the air: " + r.path, "damage": int(m.damage) * int(m.get("hits", 1)), "startup": int(m.startup), "reach": float(m.reach[1]) + float(m.get("steps_in", 0.0)), "contact": 0, "launch": 0.0, "dealt": 0, "from": 0}
	var began := [-1]
	var n := [0]
	s.hero.attacked.connect(func(id: String) -> void:
		if id == r.move:
			began[0] = n[0])
	foe.struck.connect(func(f: CmbFoe, hit: Dictionary, _g: bool) -> void:
		if hit.get("name", "") == r.move and began[0] >= 0:
			out.dealt += int(hit.damage)
			if out.contact == 0:
				out.contact = n[0] - began[0] + 1
				out.from = f.position.y)
	var dives: bool = m.has("dive")
	if dives:
		foe.place(Vector2(s.hero.position.x + 0.3 * s.tall, floor_y))
	for i in 420:
		if air and not dives and out.contact == 0:         # hangs before her until the blow comes
			foe.place(s.hero.position + Vector2(0.75 * s.tall, -0.05 * s.tall))
			foe.vel = Vector2.ZERO
			foe.on_floor = false
			foe.st = "fly"
		await tree.physics_frame
		n[0] += int(ActStep.running())
		if out.contact > 0:
			out.launch = maxf(out.launch, (out.from - foe.position.y) / s.tall)
		if began[0] >= 0 and not hands.busy() and s.hero.st == "stand" and foe.st != "fly":
			break
	var over := int(m.get("go_on", int(m.startup) + int(m.active) + int(m.recovery)))
	out.steps = over
	out.per_second = out.damage * 60.0 / over
	s.clear()
	hall.free()
	return out


# --- rows as a graph -------------------------------------------------------------------------------------------------------------------------------

## Every press that may follow: [{from, to, move, next, gap, way}]. gap: steps from the contact of one blow to the contact of the next.
static func steps_of(list: CmbList, book: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in list.rows():
		if r.book != book or list.why_not(book, r.path) != "":
			continue
		var a: Dictionary = list.moves[r.move]
		var contact := int(a.startup) + 1
		for way: String in CmbList.WAYS:
			for late: bool in [false, true]:
				var to := list.next(book, r.path, way, late)
				var wait := int(list.time("pause")) if late else 0
				var opens := int(a.get("go_on", 9999)) + wait
				if to.is_empty() or not a.has("go_on"):
					if late:
						continue
					to = list.next(book, "", way, false)
					opens = int(a.startup) + int(a.active) + int(a.recovery)
				if not to.is_empty():
					out.append({"from": r.path, "to": to.path, "move": r.move, "next": to.move, "gap": opens - contact + int(list.moves[to.move].startup) + 1, "way": way, "late": late})
	return out


## Rows in which the foe gets away between two blows: allowed, but one should know.
static func loose(list: CmbList) -> Array[String]:
	var out: Array[String] = []
	var told := {}
	for e in steps_of(list, "ground"):
		var a: Dictionary = list.moves[e.move]
		var stun := int(a.get("stun", 12))
		if a.get("lifts", 0.0) > 0.0 or e.late or not e.to.begins_with(e.from) or e.gap <= stun or told.has(e.move + e.next):
			continue
		told[e.move + e.next] = true
		out.append("%s, then %s: %d steps between the two, but the foe is helpless for %d only: it can guard or strike in between" % [e.move, e.next, e.gap, stun])
	return out


## Clips that the gray people do not know: a slip, or a picture of your own.
static func no_picture(list: CmbList) -> Array[String]:
	var out: Array[String] = []
	for id: String in list.moves:
		var clip: String = list.moves[id].clip
		if not ActDoll.MOVES.has(clip) and not ActClips.INSTEAD.has(clip):
			out.append("%s: the gray people have no picture \"%s\", they stand still in it. Your own pictures must have it" % [id, clip])
	return out


## Rows that hold a foe for ever. On the ground patience ends them, in the air the juggle; both only if the blows cost something.
static func endless(list: CmbList, foe: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for book: String in ["ground", "air"]:
		var limit := float(foe.get("patience" if book == "ground" else "juggle", 0))
		var ways := {}
		for e in steps_of(list, book):
			var a: Dictionary = list.moves[e.move]
			if limit > 0.0 and float(a.get("cost", 1.0)) > 0.0:
				continue                       # costs something: it ends
			if book == "ground" and (float(a.get("lifts", 0.0)) > 0.0 or e.gap > int(a.get("stun", 12))):
				continue
			if book == "air" and (float(a.get("pop", 0.0)) <= 0.0 or float(a.get("down", 0.0)) > 0.0):
				continue
			(ways.get_or_add(e.from, []) as Array).append(e)
		var round_ := _circle(ways)
		if not round_.is_empty():
			out.append("%s: %s goes on for ever: %s" % ["on the ground" if book == "ground" else "in the air", " > ".join(round_),
				"give the foe a %s" % ("patience" if book == "ground" else "juggle limit") if limit <= 0.0 else "its blows cost nothing, give them a cost"])
	return out


## The moves of one circle in these steps, or empty.
static func _circle(ways: Dictionary) -> Array[String]:
	for start: String in ways:
		var before := {start: null}
		var todo: Array = [start]
		while not todo.is_empty():
			var at: String = todo.pop_front()
			for e: Dictionary in ways.get(at, []):
				if e.to == start:
					var out: Array[String] = [e.move]
					var back: Variant = before[at]
					while back != null:
						out.push_front(back.move)
						back = before[back.from]
					return out
				if not before.has(e.to) and ways.has(e.to):
					before[e.to] = e
					todo.append(e.to)
	return []


# --- the longest juggle ----------------------------------------------------------------------------------------------------------------------------

## Players who never stop hitting, each in another way. {"blows", "steps", "row"} of the best of them.
static func longest_juggle(tree: SceneTree, list: CmbList, foe_kind: String, tries: int = TRIES) -> Dictionary:
	var best := {"blows": 0, "steps": 0, "row": []}
	for i in tries:
		var one := await _juggle(tree, list, foe_kind, i)
		if one.blows > best.blows:
			best = one
	return best


static func _juggle(tree: SceneTree, list: CmbList, kind: String, way: int) -> Dictionary:
	var hall := Node2D.new()
	tree.root.add_child(hall)
	var s := CmbScene.make(hall, CmbScene.yard(60), {"list": list, "camera": false, "feel": false})
	var foe := s.foe("dummy", s.hero.position + Vector2(0.7 * s.tall, 0), {"juggle": CmbFoe.kinds(list.foes_file())[kind].juggle, "patience": 0})
	var dice := RandomNumberGenerator.new()
	dice.seed = 90 + way
	var now := {"blows": 0, "steps": 0, "row": []}
	var best := [now.duplicate(true)]
	foe.struck.connect(func(f: CmbFoe, hit: Dictionary, _g: bool) -> void:
		if f.st != "fly" and float(hit.get("lifts", 0.0)) <= 0.0:
			return
		now.blows += 1
		now.row.append(hit.name)
		if now.blows > best[0].blows:
			best[0] = now.duplicate(true))
	var rise := ""
	for id: String in list.moves:
		if list.moves[id].has("follow") and rise == "":
			rise = id
	s.hero.control = func() -> int: return _greedy(s, foe, dice, way)
	for i in JUGGLE_STEPS:
		await tree.physics_frame
		if foe.st == "fly":
			now.steps += int(ActStep.running())
		elif foe.st in ["down", "rise", "move"] and now.blows > 0:
			now.merge({"blows": 0, "steps": 0, "row": []}, true)
	s.clear()
	hall.free()
	return best[0]


static func _greedy(s: CmbScene, foe: CmbFoe, dice: RandomNumberGenerator, way: int) -> int:
	var h := s.hero
	var side := ActInput.RIGHT if foe.position.x > h.position.x else ActInput.LEFT
	if foe.st in ["down", "rise"]:
		return 0
	if absf(foe.position.x - h.position.x) > 0.95 * s.tall:
		return side | (ActInput.JUMP if h.st == "air" and h.vel.y < 0.0 else 0)
	if h.st == "attack":
		if h.attack.follow > 0.0 and h.connected:
			return ActInput.JUMP
		if not h.attack.allows("next", h.t + 1, h.connected):
			return 0
	if h.st == "air" and h.vel.y < -5.0:
		return ActInput.JUMP
	if Engine.get_physics_frames() % 4 < 2:
		return 0
	if h.on_floor:
		return ActInput.ATTACK | ActInput.UP
	var roll := dice.randf()
	return ActInput.ATTACK | (ActInput.UP if roll < 0.12 * (way % 3) else 0) | (ActInput.JUMP if roll > 0.9 and way > 2 else 0)


# --- in words --------------------------------------------------------------------------------------------------------------------------------------

static func told(got: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not got.moves.is_empty():
		out.append("%-10s %-32s %7s %8s %8s %7s %8s %9s" % ["move", "how", "startup", "contact", "reach", "damage", "damage/s", "throws up"])
		for m: Dictionary in got.moves:
			out.append("%-10s %-32s %7d %8s %8.2f %7d %8.0f %9s" % [m.id, m.row, m.startup, str(m.contact) if m.contact > 0 else "never", m.reach, m.damage, m.per_second, "%.2f" % m.launch if m.launch > 0.02 else "-"])
		out.append("startup, contact: steps of 1/60 s. reach, throws up: body heights of the hero. damage/s: until the next blow may come.")
		out.append("Longest juggle found on a %s: %d blows in %.1f s (%s)." % [got.foe, got.juggle.blows, got.juggle.steps / 60.0, ", ".join(got.juggle.row)])
	for h: String in got.hints:
		out.append("know: " + h)
	for p: String in got.problems:
		out.append("WRONG: " + p)
	out.append("Nothing is wrong with this list." if got.problems.is_empty() else "%d wrong." % got.problems.size())
	return out
