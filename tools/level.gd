extends RefCounted
## A room from words, for a side-action game: `godot --headless -s tools/studio.gd -- level foe gap up foes down wide`.
## The room keeps its frame: the start below the light, the climb at the far end and the way back over the top to the light, so the goal is seen
## from the start. The words are what lies on the way out, piece by piece, left to right. plan(words) draws it, put() writes it into game/data.gd;
## the studio then bakes the place and sends the test player through: a room that nobody can finish is told as such.

const PIECES: Dictionary = {
	"flat": "a stretch of floor",
	"foe": "one foe",
	"foes": "two foes",
	"gap": "a pit to jump",
	"wide": "a wide pit: jump and dash",
	"spikes": "spikes to hop",
	"up": "a step up",
	"down": "a step down",
	"planks": "planks to climb, with coins",
	"coins": "coins in the air",
}
const ROWS: int = 24
const GROUND: int = 22                 # the top row of the floor
const STEP: int = 3                    # tiles a step goes up
const AT: int = 31                     # the column of FRAME before which the pieces are put
const WALK: int = 10                   # and the rows from here, two thick: the way back over the top goes on above them
const WIDEST: int = 60                 # tiles of pieces: longer than this and the test player has no minute left
const FRAME: Array[String] = [
	"############################################################",
	"#..........................................................#",
	"#..........................................................#",
	"#..........................................................#",
	"#..........................................................#",
	"#.....................................d....................#",
	"#..........................................................#",
	"#..........................................................#",
	"#..........................................................#",
	"#..............................7...........f.......6.......#",
	"#..............................########################....#",
	"#..............................########################....#",
	"#................................w...l.......w...l....#....#",
	"#............G........................................#....#",
	"#..........------.....................................#....#",
	"#...........l.........................................#....#",
	"#.....................................................#....#",
	"#.....a....................b..........c......h.......e...5.#",
	"#........................................................--#",
	"#..........................................................#",
	"#..............................###.........................#",
	"#...P........1.................###..2....f...3....f....4...#",
	"############################################################",
	"############################################################",
]


## {"room": Array[String]} or {"error": String}. "start" and "goal" may be said or left out.
static func plan(words: PackedStringArray) -> Dictionary:
	var pieces: Array = Array(words).filter(func(w: String) -> bool: return not w in ["start", "goal"])
	var unknown := pieces.filter(func(w: String) -> bool: return not PIECES.has(w))
	if pieces.is_empty() or not unknown.is_empty():
		return {"error": "there is no piece %s. There is: %s" % [", ".join(unknown), ", ".join(PIECES.keys().map(func(k: String) -> String: return "%s (%s)" % [k, PIECES[k]]))]}
	var floor_of: Array[int] = []      # one for each new column: the top row of its floor
	var signs: Dictionary = {}         # Vector2i -> letter, of the new columns
	var level: Array[int] = [GROUND]   # in a list: the helpers below read it as it is then, not as it was when they were made
	var lay := func(n: int) -> void:
		for i in n:
			floor_of.append(level[0])
	var put_at := func(x: int, above: int, letter: String) -> void: signs[Vector2i(x, level[0] - above)] = letter
	for word: String in pieces:
		var at := floor_of.size()
		match word:
			"flat": lay.call(6)
			"coins":
				lay.call(8)
				for i in 4:
					put_at.call(at + 2 + i, 2, "o")
			"foe", "foes":
				lay.call(8 if word == "foe" else 14)
				put_at.call(at + 5, 1, "f")
				if word == "foes":
					put_at.call(at + 10, 1, "f")
			"gap", "wide":
				lay.call(2)
				for i in (4 if word == "gap" else 8):       # the pit: the floor is gone for two rows, spikes at the bottom
					floor_of.append(ROWS - 1)
					signs[Vector2i(floor_of.size() - 1, ROWS - 2)] = "^"
				lay.call(3)
			"spikes":
				lay.call(8)
				for i in 3:
					put_at.call(at + 3 + i, 1, "^")
			"up":
				lay.call(2)
				level[0] = GROUND - STEP
				lay.call(5)
			"down":
				lay.call(2)
				level[0] = GROUND
				lay.call(3)
			"planks":
				lay.call(14)
				for p in 2:
					for i in 4:
						signs[Vector2i(at + 2 + p * 6 + i, level[0] - 3 - p)] = "-"
					signs[Vector2i(at + 4 + p * 6, level[0] - 4 - p)] = "o"
	level[0] = GROUND                  # the frame goes on at its own height
	lay.call(3)
	if floor_of.size() > WIDEST:
		return {"error": "that is %d tiles of way, %d is the most: fewer pieces" % [floor_of.size(), WIDEST]}
	var n := floor_of.size()
	var half := n / 2                  # one more mark on the way out and one on the way home, so that the bot never takes a long way for a wrong one
	while floor_of[half] == ROWS - 1:
		half += 1
	signs[Vector2i(half, floor_of[half] - 1)] = "2"
	signs[Vector2i(half, WALK - 1)] = "8"
	var room: Array[String] = []
	for y in ROWS:
		var middle := ""
		for x in n:
			middle += "#" if y == 0 or y >= floor_of[x] or y in [WALK, WALK + 1] else signs.get(Vector2i(x, y), ".")
		var line := FRAME[y].replace("7", "9")      # the marks of the frame: 1, then 3 to 7, and 9 where the leap home begins
		for mark: int in range(6, 1, -1):
			line = line.replace(str(mark), str(mark + 1))
		var cut := AT + 1 if FRAME[y][AT] == "7" else AT      # that last one stays at its ledge
		room.append(line.substr(0, cut) + middle + line.substr(cut))
	return {"room": room}


## Writes the drawing into game/data.gd. "" when done, else why not.
static func put(folder: String, made: Dictionary) -> String:
	var path := folder.path_join("game/data.gd")
	var text := FileAccess.get_file_as_string(path)
	var room := RegEx.create_from_string("(?s)const ROOM: Array\\[String\\] = \\[.*?\n\\]").search(text)
	if room == null or not FileAccess.file_exists(folder.path_join("game/place.gd")) or FileAccess.file_exists(folder.path_join("game/arena.gd")):
		return "`level` draws the room of a side-action game: this one has no ROOM of that kind in game/data.gd"
	var drawn := "const ROOM: Array[String] = [\n%s\n]" % ",\n".join(made.room.map(func(l: String) -> String: return "\t\"%s\"" % l))
	FileAccess.open(path, FileAccess.WRITE).store_string(text.replace(room.get_string(), drawn))
	return ""
