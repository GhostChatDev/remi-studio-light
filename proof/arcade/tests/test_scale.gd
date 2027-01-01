extends TestKit
## One scale in the handbook and in the kit: the painted hero of recipe 3 (chapter 18), style 23 (chapter 03), the sizes of
## chapter 19 section 3 and ActFeel.preset("painted") are the same hero, and the table of chapter 36 tells the truth.

const One = preload("res://tests/test_one_table.gd")
const TILE: float = 64.0


func run() -> void:
	var f := ActFeel.preset("painted")
	var body := f.in_bodies()
	var recipe := part("18-GAME-RECIPES.md", "## Recipe 03.", "\n## ")
	var style := part("03-ART-STYLES.md", "### 23. Painted HD action", "\n### ")
	var sizes := part("19-CHARACTER-AND-ANIMATION-SHEETS.md", "## 3. Sizes per style", "\n## ")
	for text: Array in [["recipe 3", recipe], ["style 23", style], ["chapter 19 section 3", sizes]]:
		var tall := number(text[1], "hero (?:about )?(\\d+) px")
		near(tall, f.size.y, 0.5, "%s: its hero is as tall as the painted preset" % text[0])
	near(number(recipe, "run ([\\d.]+) body heights a second"), body.run, 0.05, "recipe 3: the run in body heights a second")
	near(number(recipe, "run [^;]*?\\(([\\d.]+) T/s"), f.run_speed * 60.0 / TILE, 0.1, "recipe 3: the same run in tiles of 64 px")
	near(number(recipe, "jump ([\\d.]+) body heights"), body.jump, 0.05, "recipe 3: the jump in body heights")
	near(number(recipe, "jump [^;]*?\\(([\\d.]+) T\\)"), f.jump_height / TILE, 0.1, "recipe 3: the same jump in tiles")
	near(number(recipe, "apex ([\\d.]+) s"), f.rise_steps / 60.0, 0.01, "recipe 3: the time to the top")
	near(number(recipe, "reach ([\\d.]+) body heights"), body.reach, 0.05, "recipe 3: the reach of the first blow")
	var i := 0
	var health: Array = []
	for blow: String in f.chain:
		var a: ActAttack = f.attacks[blow]
		health.append(str(a.damage))
		check("%d/%d/%d" % [a.startup, a.active, a.recovery] in recipe, "recipe 3 names blow %d as the kit plays it: %d/%d/%d" % [i + 1, a.startup, a.active, a.recovery])
		i += 1
	check("damage " + ", ".join(health) in recipe, "and the same damage: %s" % ", ".join(health))
	check("36 §3" in recipe and not "50 ms per hit" in recipe, "the hit pause of recipe 3 is the one table")
	check("36 §3" in style, "and that of style 23")
	check(not "cheapest good way is a cut-out" in recipe and "drawn key poses" in recipe, "the hero of recipe 3 gets drawn key poses, not only a cut-out")
	_table()
	_windows()


## Chapter 36: how fast, how high and how far each preset is, in body heights.
func _table() -> void:
	var text := part("36-2D-ACTION-KIT.md", "## 1. ", "\n## ")
	for which: String in ActFeel.names() + ["painted"]:
		var is_so := ActFeel.preset(which).in_bodies()
		var said: Array = []
		for line in text.split("\n"):
			if line.begins_with("| %s |" % which):
				said = Array(line.split("|").slice(2, 6)).map(func(c: String) -> float: return float(c))
		var real: Array = [ActFeel.preset(which).size.y, snappedf(is_so.run, 0.1), snappedf(is_so.jump, 0.1), snappedf(is_so.reach, 0.1)]
		var same := said.size() == 4
		for k in said.size():
			same = same and absf(said[k] - real[k]) < 0.051
		check(same, "chapter 36 says of %s: %s, the kit %s" % [which, said, real])


## The window that chapter 36 names for each picture is filled by it: no frame of darkness around the game.
func _windows() -> void:
	var text := part("36-2D-ACTION-KIT.md", "## 6. Camera", "\n## ")
	var rows := 0
	for line in text.split("\n"):
		var found := RegEx.create_from_string("^\\| (\\d+) x (\\d+) .*\\| (\\d+) x (\\d+) \\|$").search(line)
		if found == null:
			continue
		rows += 1
		var picture := Vector2i(int(found.get_string(1)), int(found.get_string(2)))
		var window := Vector2i(int(found.get_string(3)), int(found.get_string(4)))
		var filled := float(mini(window.x * picture.y, window.y * picture.x)) / maxi(window.x * picture.y, window.y * picture.x) if picture.y >= ActPixelView.SMOOTH_LINES else Vector2(picture * ActPixelView.scale_for(window, picture)).x / window.x
		check(filled == 1.0, "%s fills the window %s that the chapter names (%d %%)" % [picture, window, filled * 100])
	check(rows == 3, "chapter 36 names a window for %d sizes of the picture" % rows)
	var part_of: float = pow(480.0 * ActPixelView.scale_for(Vector2i(1280, 720), Vector2i(480, 270)) / 1280.0, 2)
	check("%d %%" % roundi(part_of * 100) in text, "and says that 480 x 270 takes only %d %% of 1280 x 720" % roundi(part_of * 100))


static func part(file: String, from: String, to: String) -> String:
	var text: String = One.chapter(file)
	var at := text.find(from)
	return text.substr(at, text.find(to, at + from.length()) - at) if at >= 0 else ""


## The first number behind these words; -1 when they are not there.
static func number(text: String, words: String) -> float:
	var found := RegEx.create_from_string(words).search(text)
	return float(found.get_string(1)) if found != null else -1.0
