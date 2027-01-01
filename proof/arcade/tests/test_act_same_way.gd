extends TestKit
## Games that exist must play as before: the same buttons end at the same place, step by step. Here buttons by dice go through
## walls, a ladder, spikes and foes, for each hero of the kit, and must go the way that is written down. A new number in
## ActFeel, a new event or a new picture leaves it alone.
## Changed on purpose? Run it, look at what it prints, and put the new lines in WAYS, with a word why in the pull request.

const LEVEL: Array = [
	"##################################################",
	"#................................................#",
	"#................................................#",
	"#..............#...............|.................#",
	"#..............#..........-----|----.............#",
	"#..............#...............|.................#",
	"#....----......#...............|........-----....#",
	"#........##........##..........|.................#",
	"#..P.....##w.......####..^^....|...j......s......#",
	"##################################################",
]
const STEPS: int = 2400
const EVERY: int = 240                  # a place is written down
## preset -> [places on the way, all steps together]
const WAYS: Dictionary = {
	"blade": [[[214, 143], [374, 135], [569, 110], [694, 96], [771, 125], [778, 134], [743, 70], [696, 144], [650, 144], [676, 143]], 617052172],
	"gunner": [[[156, 112], [237, 144], [273, 97], [314, 112], [397, 127], [401, 115], [517, 115], [672, 89], [773, 144], [758, 135]], 1383194798],
	"hunter": [[[140, 112], [108, 144], [149, 105], [217, 144], [186, 144], [238, 144], [306, 86], [348, 128], [412, 144], [474, 139]], 1616242367],
	"runner": [[[157, 112], [296, 144], [311, 112], [392, 144], [375, 144], [635, 139], [752, 96], [681, 54], [770, 144], [703, 144]], 2534734492],
	"painted": [[[1607, 1029], [2741, 1323], [2820, 1029], [3173, 1176], [4916, 1323], [5900, 1323], [6971, 926], [6623, 1323], [6631, 1269], [6778, 1323]], 3026744185],
}
const SEEN: Array[String] = ["stand", "crouch", "air", "wall", "dash", "roll", "backdash", "ladder", "ledge", "climb_up", "attack", "parry", "hurt"]   # or the way proves little
const BITS: Array[int] = [ActInput.LEFT, ActInput.RIGHT, ActInput.RIGHT, ActInput.UP, ActInput.DOWN, ActInput.JUMP, ActInput.JUMP, ActInput.ATTACK, ActInput.ATTACK, ActInput.DASH, ActInput.SHOOT, ActInput.SPECIAL]

var seen: Dictionary = {}


func run() -> void:
	await frames(2)
	for which: String in ["blade", "gunner", "hunter", "runner", "painted"]:
		var got := await _play(which)
		var ok: bool = got == WAYS.get(which, [])
		check(ok, "%s: %d steps of buttons by dice go the way that is written down" % [which, STEPS])
		if not ok:
			print("\t\"%s\": %s," % [which, got])
	var missing := SEEN.filter(func(st: String) -> bool: return not seen.has(st))
	check(missing.is_empty(), "on the way they did all they can, but not: %s" % [missing])


func _play(which: String) -> Array:
	ActStep.reset()
	var f := ActFeel.preset(which)
	var tile := roundi(16 * f.grown)
	var map := ActMap.make(LEVEL, tile)
	var shots := ActShots.new()
	var hero := ActHero.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var keys := [0, 0]                   # buttons, steps they are still held
	hero.set_feel(f)
	hero.god = true
	hero.control = func() -> int:
		keys[1] -= 1
		if keys[1] < 0:
			keys[0] = BITS[dice.randi_range(0, BITS.size() - 1)] | BITS[dice.randi_range(0, BITS.size() - 1)] | BITS[dice.randi_range(0, 2)]
			keys[1] = dice.randi_range(1, 14)
		return keys[0]
	for n: Node in [map, shots, hero]:
		root.add_child(n)
	hero.place(map.spawn("P"))
	var foes: Array[ActFoe] = []
	for spec: Array in [["w", "walker"], ["j", "jumper"], ["s", "shield"]]:
		var foe := ActFoe.make(spec[1], {"hp": 9999}).scaled(f.grown)
		root.add_child(foe)
		foe.place(map.spawn(spec[0]))
		foes.append(foe)
	var places: Array = []
	var all: PackedStringArray = []
	for i in STEPS:
		await physics_frame
		for a: ActBody in [hero] + foes:
			all.append("%d %d %s" % [a.position.x, a.position.y, a.get("st")])
		seen[hero.st] = true
		if i % EVERY == EVERY - 1:
			places.append([int(hero.position.x), int(hero.position.y)])
	for n: Node in [hero, map, shots] + foes:
		n.free()
	await frames(1)
	return [places, "|".join(all).hash()]
