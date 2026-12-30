extends SceneTree
## Every move a figure has, in one picture: a row for each, as a strip of drawings from the wind-up to the end, with its steps.
##   godot --rendering-driver opengl3 --fixed-fps 60 -s res://kit/paint/tools/table.gd -- figure=res://art/kesra out=moves.png
## Words: list=res://kit/combo/data/hero.json (steps of the blows)   only=ferry,run (beginnings of names)   px=96 (how tall he is in it)   cols=2 (rows side by side)   back=#7a8a8c
## It also prints one line for each move:  told: ferry  wind-up 8  contact 4  end 18  steps

const TALL: float = 240.0                  # he is painted so tall and then made smaller: thinner lines than in the game would be a lie
const CELL: Vector2 = Vector2(1.95, 1.72)  # in figures
const FOOT: Vector2 = Vector2(0.45, 0.28)  # where he stands in it: from the left, from below
const SHOTS: int = 8
const AIR: float = 0.20                   # so high he is in a move in the air
const FIRST: Dictionary = {"run": 24, "turn": 24, "walk": 44}      # what he does before the first picture is taken: he already runs
const SMALL: Dictionary = {"moth": 0.34, "nibbler": 0.62, "flitter": 0.62}

class Who:
	extends ActBody
	var attack: ActAttack = null
	var now: Dictionary = {"clip": "idle", "phase": "loop", "attack": "", "state": "stand", "facing": 1, "t": 0.0}

	func _init() -> void:
		super()
		size = Vector2i(60, 240)

	func state() -> Dictionary:
		return now

var words: Dictionary = {}
var fig: PntFigure
var who: Who
var skin: PntSkin
var rows: Array = []                       # [name, [[state, steps, attack or null, word of this part], ...], what else]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	_run.call_deferred()


func _state(clip: String, phase: String = "loop", blow: String = "") -> Dictionary:
	return {"clip": clip, "phase": phase, "attack": blow, "state": "stand", "facing": 1, "t": 0.0}


func _all_rows() -> void:
	var m := PntMoves.new(fig)
	var beast := fig.kind != "person"
	for one: Array in [["idle", 96], ["walk_f", 44], ["run", 24]]:
		rows.append([one[0].trim_suffix("_f"), [[_state(one[0]), one[1], null, "goes on"]], ""])
	if m.has("wall_slide") and not beast:
		rows.append(["turn", [[_state("run"), 8, null, "run"], [_state("run"), 20, null, "on the heel"]], "turn"])
		rows.append(["jump", [[_state("jump"), 18, null, "up"], [_state("fall"), 14, null, "down"], [_state("land", "recovery"), 16, null, "landing"]], "air"])
		rows.append(["jump again", [[_state("jump"), 22, null, "once round"], [_state("fall"), 14, null, "down"]], "twirl"])
		rows.append(["roll", [[_state("roll"), 24, null, "over"], [_state("idle"), 8, null, "up"]], ""])
		rows.append(["wall slide", [[_state("wall_slide"), 48, null, "goes on"]], "air"])
		rows.append(["climb", [[_state("climb"), 14, null, "hangs"], [_state("climb"), 26, null, "goes over"]], "climb"])
	var list: Dictionary = {}
	if fig.marks.get("holds", "") == "oar" and m.has("rise.hit"):      # the others only know their one blow
		list = JSON.parse_string(FileAccess.get_file_as_string(words.get("list", "res://kit/combo/data/hero.json"))).moves
	for name: String in list:
		if m.has(name + ".hit"):
			var d: Dictionary = list[name]
			rows.append([name, _blow(d.clip, name, int(d.startup), mini(int(d.active), 12), int(d.recovery)), "air" if name in ["wing_1", "wing_2", "wing_3", "whirl", "lark", "anchor", "stone"] else ""])
	if not list.is_empty():
		rows.append(["spin", [[_state("spin", "loop"), 44, null, "goes on"]], "spin"])
	if list.is_empty() and (m.has("blow.hit") and fig.id.has("weapon") or beast and fig.kind != "moth"):
		rows.append(["blow", _blow("sword_1", "", 34, 5, 30), ""])
	if fig.kind != "moth" and (beast or fig.id.has("weapon")):
		rows.append(["hurt", [[_state("hurt"), 22, null, "from ahead"]], "hit"])
		if not beast:
			rows.append(["hurt low", [[_state("hurt"), 22, null, "from ahead, low"]], "low"])
			rows.append(["hurt behind", [[_state("hurt"), 22, null, "from behind"]], "back"])
			rows.append(["dizzy", [[_state("dizzy"), 90, null, "his guard is broken"]], "hit"])
		rows.append(["end", [[_state("ko"), 60, null, "falls"]], ""])
	if not beast:
		for act: String in m.acts():
			var steps := 0
			var i := 1
			while m.has("%s.%d" % [act, i]):
				steps += int(m.book["%s.%d" % [act, i]].steps) + clampi(int(m.book["%s.%d" % [act, i]].hold), 0, 40)
				i += 1
			rows.append([act, [[_state("idle"), steps + (30 if act in ["sit", "win"] else 0), null, "play(\"%s\")" % act]], "act"])
		if not fig.id.has("weapon"):
			rows.append(["talk", [[_state("talk"), 200, null, "talk(true)"]], ""])
	var begin: Array = Array(String(words.get("only", "")).split(",", false))
	if not begin.is_empty():
		rows = rows.filter(func(r: Array) -> bool: return begin.any(func(b: String) -> bool: return String(r[0]).begins_with(b)))


func _blow(clip: String, name: String, a: int, b: int, c: int) -> Array:
	var hit := ActAttack.new()
	hit.startup = a
	hit.active = b
	hit.recovery = c
	hit.weight = 3
	return [[_state(clip, "startup", name), a, hit, "wind-up"], [_state(clip, "active", name), b, hit, "contact"], [_state(clip, "recovery", name), c, hit, "end"]]


func _run() -> void:
	fig = PntFigure.open(words.get("figure", "res://art/kesra"))
	if not fig.is_whole():
		print("told: ", fig.problems[0])
		quit(1)
		return
	_all_rows()
	var px := float(words.get("px", "96"))
	var cell := (CELL * TALL).ceil()
	root.size = Vector2i(cell)
	root.content_scale_size = Vector2i(cell)
	var back := ColorRect.new()
	back.color = Color(words.get("back", "#7a8a8c"))
	back.size = cell
	root.add_child(back)
	var floor_ := ColorRect.new()
	floor_.color = Color(0, 0, 0, 0.28)
	floor_.position = Vector2(0, cell.y - FOOT.y * TALL)
	floor_.size = Vector2(cell.x, FOOT.y * TALL)
	root.add_child(floor_)
	var small := Vector2i((cell * px / TALL).ceil())
	var head := 24
	var cols := mini(int(words.get("cols", "2")), rows.size())
	var name_wide := 150
	var wide := name_wide + small.x * SHOTS + 14
	var deep := ceili(rows.size() / float(cols))
	var all := Image.create(wide * cols, (small.y + head) * deep, false, Image.FORMAT_RGB8)
	all.fill(Color("#262d2e"))
	for i in rows.size():
		var corner := Vector2i(i / deep * wide, i % deep * (small.y + head))
		var shots: Array = await _film(rows[i])
		for n in shots.size():
			var img: Image = shots[n][0]
			img.convert(Image.FORMAT_RGB8)
			img.resize(small.x, small.y, Image.INTERPOLATE_LANCZOS)
			all.blit_rect(img, Rect2i(Vector2i.ZERO, small), corner + Vector2i(name_wide + n * small.x, head))
		rows[i].append(shots.map(func(s: Array) -> String: return s[1]))
		rows[i].append(corner)
	await _write(all, small, head, name_wide)
	var out: String = words.get("out", "res://moves.png")
	all.save_png(out)
	for r: Array in rows:
		var said := ""
		for part: Array in r[1]:
			said += "  %s %d" % [part[3], part[1]]
		print("told: ", r[0], said, "  steps")
	print("table: %s, %d moves" % [out, rows.size()])
	quit()


## Plays one move on a fresh figure and takes SHOTS pictures of it, more of them where more happens.
func _film(row: Array) -> Array:
	who = Who.new()
	root.add_child(who)
	who.on_floor = not row[2] in ["air", "twirl", "climb"] and fig.kind != "flitter"
	var cell := CELL * TALL
	who.position = Vector2(FOOT.x * cell.x, cell.y - FOOT.y * TALL - (0.0 if who.on_floor else TALL * AIR))
	skin = PntSkin.wear(who, fig.folder, TALL * float(SMALL.get(fig.kind, 1.0)))
	skin.set_physics_process(false)
	skin.by_itself = false
	skin.body.blinks = false
	skin.light(Color("#fff0de"), Color("#ffd9a0"))
	for i in 40:                              # until the cloth hangs
		who.now = _state("idle" if who.on_floor else "fall")
		skin.show_state(who.now)
	for i in int(FIRST.get(row[0], 0)) * 2:
		var ready: Dictionary = row[1][0][0].duplicate()
		ready.t = fmod(i / float(FIRST[row[0]]), 1.0)
		skin.show_state(ready)
	var total := 0
	for part: Array in row[1]:
		total += int(part[1])
	var when := _moments(row[1], total)
	var got := []
	match row[2]:
		"act": skin.play(row[0])
		"hit": skin._feels(Vector2(-1, 0), who.position - Vector2(0, TALL * 0.8), 3)
		"low": skin._feels(Vector2(-1, 0), who.position - Vector2(0, TALL * 0.3), 3)
		"back": skin._feels(Vector2(1, 0), who.position - Vector2(0, TALL * 0.75), 3)
	var step := 0
	for part: Array in row[1]:
		who.attack = part[2]
		if row[0] == "jump" and part[3] == "landing":
			who.position.y += TALL * AIR
			who.on_floor = true
		if row[2] == "twirl" and step == 0:
			skin.moves.jump_again()
		for i in int(part[1]):
			var state: Dictionary = part[0].duplicate()
			state.t = i / float(part[1])
			if state.clip == "run":
				state.t = fmod(step / 24.0, 1.0)
			elif state.clip in ["walk_f"]:
				state.t = fmod(step / 44.0, 1.0)
			if row[2] == "turn" and step >= 8:
				state.facing = -1
			if row[2] == "climb":
				state.t = 0.0 if part[3] == "hangs" else i / float(part[1])
			if state.clip == "ko":
				state.t = minf(i / 48.0, 1.0)
			if row[2] == "spin":
				state.state = "spin"
				skin.show_state(state) if step < 0 else _spin(state, step)
			else:
				who.now = state
				skin.show_state(state)
			step += 1
			while got.size() < when.size() and when[got.size()] == step:
				await process_frame
				await RenderingServer.frame_post_draw
				got.append([root.get_texture().get_image(), "%s %d" % [String(part[3]).get_slice(",", 0) if row[2] in ["", "air"] and part[2] != null else "", step] if part[2] != null else str(step)])
	who.free()
	return got


## The spin is a state of kit combo; here only what the figure does in it.
func _spin(state: Dictionary, step: int) -> void:
	skin.moves.calm = false
	var p := skin.moves.step(state, {"facing": 1.0, "steps": 8, "spin": step + 1, "wind": 7})
	skin.body.solve.ground = true
	skin.body.solve.pose(p)
	skin.body.live(who.position, PntSkin.wind)
	skin._smears({"steps": 8})
	skin.under.step()
	skin.over.step()
	skin.body.mood = skin.moves.face
	skin.body.redraw(0.5)


func _moments(parts: Array, total: int) -> Array:
	var out := []
	if parts[0][2] != null:                    # a blow: three of the wind-up, two of the contact, three of the end
		var a: int = parts[0][1]
		var b: int = parts[1][1]
		var c: int = parts[2][1]
		out = [maxi(roundi(a * 0.4), 1), maxi(roundi(a * 0.75), 2), a, a + 1, a + maxi(b, 2), a + b + maxi(roundi(c * 0.25), 1), a + b + roundi(c * 0.6), a + b + c]
	else:
		for i in SHOTS:
			out.append(maxi(roundi(total * (i + 1.0) / SHOTS), i + 1))
	return out


## Names and steps over the strips.
func _write(all: Image, small: Vector2i, head: int, name_wide: int) -> void:
	var view := SubViewport.new()
	view.size = all.get_size()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(view)
	var pic := TextureRect.new()
	pic.texture = ImageTexture.create_from_image(all)
	view.add_child(pic)
	for r: Array in rows:
		var corner := Vector2(r[-1])
		_label(view, r[0], corner + Vector2(8, head + 6), 16, Color("#ffe2ae"))
		var y := head + 30.0
		for part: Array in r[1]:
			_label(view, "%s %d" % [part[3], part[1]] if part[2] != null or r[1].size() > 1 else "%s\n%d steps" % [part[3], part[1]], corner + Vector2(8, y), 11, Color("#c9d4d2"), name_wide - 12)
			y += 18
		for n in (r[-2] as Array).size():
			var word: String = r[-2][n]
			_label(view, word, corner + Vector2(name_wide + n * small.x + 6, 4), 12, Color("#ff9c6a") if word.begins_with("contact") else Color("#c9d4d2"))
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var done := view.get_texture().get_image()
	done.convert(Image.FORMAT_RGB8)
	all.blit_rect(done, Rect2i(Vector2i.ZERO, all.get_size()), Vector2i.ZERO)


func _label(on: Node, text: String, at: Vector2, size: int, c: Color, wide: float = 0.0) -> void:
	var l := Label.new()
	l.text = text
	l.position = at
	l.add_theme_font_size_override("font_size", size)
	l.modulate = c
	if wide > 0.0:
		l.size = Vector2(wide, 20)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	on.add_child(l)
