class_name GameCast
extends RefCounted
## Who was added to this game, from game/cast.json (written by: godot --headless -s tools/studio.gd -- foe <name> [kind]  or  -- hero <name> [weapon]).
##   {"foes": {"bat": {"kind": "flyer", "at": [40, 21], "data": {"hp": 6}}}, "heroes": {"nia": {"weapon": "spear", "data": {"max_hp": 10}}}}
## A foe: at is a tile of ROOM, data any name of ActFoe.REST (or of GameData.FOE). A hero: weapon from game/arms.json, data any name of ActFeel;
## who plays is chosen on the title with up and down; "first": "nia" in the file: she plays when the game begins. "holds": true: his pictures show his weapon already
## (a hero of Comet Kit, tools/comet.gd), so none is laid into his hand; "weapon" says how far and how fast it strikes. Its pictures are art/<name>.png and .json: those of the first foe or hero in other colours ("palette" lists them).

const FILE: String = "res://game/cast.json"

static var alone: bool = false                       # a test or a film that sets up its own scene: no added foe comes into it
static var playing: String = first()                 # the added hero who plays; "": the one of hero_body.gd


static func of(list: String) -> Dictionary:
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else null
	if alone and list == "foes":
		return {}
	return all.get(list, {}) if all is Dictionary else {}


static func first() -> String:
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else null
	return all.get("first", "") if all is Dictionary and all.get("heroes", {}).has(all.get("first", "")) else ""


## Is his weapon a part of his pictures?
static func holds() -> bool:
	return of("heroes").get(playing, {}).get("holds", false)


## The sheet of whoever plays.
static func sheet() -> String:
	return "res://art/hero" if playing == "" else "res://art/" + playing


static func weapon() -> String:
	return of("heroes").get(playing, {}).get("weapon", GameData.WEAPON)


## On the title: the next or the one before.
static func turn(by: int) -> void:
	var names: Array = [""] + of("heroes").keys()
	playing = names[posmod(names.find(playing) + by, names.size())]


## JSON knows no whole numbers and no sizes: these names of a foe or a hero are whole, "size" is two numbers.
static func typed(data: Dictionary) -> Dictionary:
	var out := {}
	for key: String in data:
		var v: Variant = data[key]
		out[key] = Vector2i(int(v[0]), int(v[1])) if key == "size" else (int(v) if v is float and v == roundf(v) and not key in ["speed", "run_speed", "jump_height"] else v)
	return out
