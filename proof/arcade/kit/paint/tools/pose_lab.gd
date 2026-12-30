extends Control
## The bench for your own movements. Choose a figure and a move, pull at the points of the body, look, save.
##   godot res://kit/paint/tools/pose_lab.tscn -- figure=res://art/kesra move=ferry
## Blue is the pose before, orange the one after. What you change is written into poses.txt of the figure; the poses of the kit stay as they are.
## Keys: left, right a step    up, down the pose before, after    space play    S save    Z take back    G ghosts

const JOINTS: Dictionary = {               # point on the body -> [its bone, the words of the pose that move it]
	"hips": ["hips", ["hips", "yaw", "lean", "bow", "side", "round", "tumble", "rest"]],
	"chest": ["chest", ["bend", "twist", "crunch", "tip"]],
	"head": ["head", ["nod", "look", "tilt"]],
	"near hand": ["hand_r", ["hand_r", "elbow_r", "fist_r", "slide"]],
	"far hand": ["hand_l", ["hand_l", "elbow_l", "fist_l", "press", "both", "grip"]],
	"weapon": ["weapon", ["aim", "deep", "flat", "long", "drop"]],
	"near foot": ["toes_r", ["foot_r"]],
	"far foot": ["toes_l", ["foot_l"]],
}
const PARTS: Array[String] = ["ahead", "up", "near", "heel", "toes"]
const RANGE: Dictionary = {"length": Vector2(-1.2, 1.2), "turn": Vector2(-200, 200), "share": Vector2(0, 1)}
const SHARES: Array[String] = ["both", "fist_r", "fist_l", "rest", "drop", "long", "open"]
const LENGTHS: Array[String] = ["hips", "hand_r", "hand_l", "elbow_r", "elbow_l", "slide", "grip"]
const TURNS_A_BODY: float = 130.0          # degrees, when head or chest are pulled one body height
const BLUE: Color = Color(0.30, 0.62, 1.0, 0.45)
const ORANGE: Color = Color(1.0, 0.55, 0.15, 0.45)
const AIR: Array[String] = ["jump", "spring", "apex", "fall", "launched", "wing", "whirl", "anchor", "lark", "stone", "twist", "open", "wall_slide", "hang", "gather", "pull", "knee", "over"]
const SAID: Dictionary = {"wind": "gathering", "mid": "between", "hit": "contact", "end": "end"}
const HOW: String = "1  choose a move      2  pull at a white point      3  Play      4  Save"
const NEAR: float = 18.0                   # px from a point that still count as it
const LEAD: int = 9                        # steps from standing to the first pose, and back

var words: Dictionary = {}
var fig: PntFigure
var moves: PntMoves
var move: String = ""
var keys: Array[String] = []               # the poses of this move
var at: Array[float] = []                  # the step at which each of them is reached
var step_: float = 0.0
var joint: String = "hips"
var changed: Dictionary = {}               # pose -> {word: true}, not saved yet
var before: Array = []                     # to take back: [pose, numbers, face, changed]
var speed: float = 0.0
var tall: float = 330.0
var told: String = ""
var _now: PntBody
var _ghosts: Array[PntBody] = []
var _stage: Control
var _points: Control
var _list: ItemList
var _line: HSlider
var _names: HBoxContainer
var _panel: VBoxContainer
var _face: OptionButton
var _said: Label
var _pull: String = ""
var _over: String = ""                     # the point the mouse is over: its name is seen
var _undo: Button
var _keep: Button
var _ask: ConfirmationDialog
var _quiet: bool = false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	_build()
	if get_tree().current_scene == self:
		get_tree().auto_accept_quit = false
	if fig == null:
		open(words.get("figure", _first_figure()), words.get("move", ""))


## The first figure that lies in this project.
func _first_figure() -> String:
	for root_: String in ["res://game/art", "res://art"]:
		for one in DirAccess.get_directories_at(root_) if DirAccess.dir_exists_absolute(root_) else PackedStringArray():
			if FileAccess.file_exists("%s/%s/figure.json" % [root_, one]):
				var f := PntFigure.open("%s/%s" % [root_, one])
				if f.is_whole() and f.kind == "person" and f.id.has("weapon"):
					return f.folder
	return "res://kit/paint/cast/kesra"


func open(folder: String, which: String = "") -> bool:
	var f := PntFigure.open(folder)
	if not f.is_whole() or f.kind != "person":
		_tell("%s: %s" % [folder, "only people have poses, animals move by themselves" if f.is_whole() else f.problems[0]])
		return false
	fig = f
	moves = PntMoves.new(fig)
	for b: PntBody in [_now] + _ghosts:
		if b != null:
			b.free()
	_ghosts.clear()
	for c: Color in [BLUE, ORANGE]:
		var g := PntBody.new()
		g.fine = false
		g.blinks = false
		g.modulate.a = c.a
		_stage.add_child(g)
		g.dress(fig, tall)
		g.flash(Color(c, 1.0))
		_ghosts.append(g)
	_now = PntBody.new()
	_now.blinks = false
	_stage.add_child(_now)
	_now.dress(fig, tall)
	_stage.move_child(_points, -1)
	_list.clear()
	for m in all_moves():
		_list.add_item(m)
	choose(which if which in all_moves() else ("ferry" if moves.has("ferry.hit") else all_moves()[0]))
	return true


## Names before the dot, each once, in the order of the texts.
func all_moves() -> Array[String]:
	var out: Array[String] = []
	for n: String in moves.book:
		var m := n.get_slice(".", 0)
		if not m in out:
			out.append(m)
	return out


func choose(which: String) -> void:
	move = which
	keys.clear()
	at.clear()
	for part: String in [".wind", ".mid", ".hit", ".end"]:
		if moves.has(which + part):
			keys.append(which + part)
	if keys.is_empty():
		for n: String in moves.book:
			if n == which or n.begins_with(which + "."):
				keys.append(n)
	var t := 0.0
	for k in keys:
		var goes := int(moves.book[k].steps)
		t += goes if goes > 0 else {"wind": LEAD, "mid": 3, "hit": 3, "end": 8}.get(k.get_slice(".", 1), LEAD)
		at.append(t)
		t += maxi(int(moves.book[k].hold), 0)
	_quiet = true
	_line.max_value = t + LEAD
	for i in _list.item_count:
		if _list.get_item_text(i) == which:
			_list.select(i)
			_list.ensure_current_is_visible()
	_quiet = false
	for c in _names.get_children():
		c.free()
	for i in keys.size():
		var b := Button.new()
		var part := keys[i].get_slice(".", 1) if "." in keys[i] else keys[i]
		b.text = SAID.get(part, part)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(go.bind(at[i]))
		_names.add_child(b)
	go(at[keys.find(which + ".hit")] if which + ".hit" in keys else at[0])


## The pose of the move that is nearest to this moment.
func key() -> int:
	var best := 0
	for i in at.size():
		if absf(at[i] - step_) < absf(at[best] - step_):
			best = i
	return best


func go(to: float) -> void:
	step_ = clampf(to, 0.0, _line.max_value)
	_quiet = true
	_line.value = step_
	_quiet = false
	_show()


## Is this a move in the air? There the weapon may be lower than the feet.
func flies() -> bool:
	return AIR.any(func(a: String) -> bool: return move.begins_with(a))


## What he does in this moment of the move.
func pose_at(t: float) -> PackedFloat32Array:
	var stand := moves.get_pose("stand")
	var last := stand
	var from := 0.0
	for i in keys.size():
		var to := moves.get_pose(keys[i])
		if t <= at[i]:
			return _between(last, to, (t - from) / maxf(at[i] - from, 0.001))
		from = at[i] + maxi(int(moves.book[keys[i]].hold), 0)
		if t <= from:
			return to
		last = to
	return _between(last, stand, (t - from) / maxf(_line.max_value - from, 0.001))


func _between(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array:
	var from := a.duplicate()
	PntPose.unwind(from, b)
	return PntPose.mix(from, b, k)


func _show() -> void:
	if _now == null:
		return
	var k := key()
	var here := absf(at[k] - step_) < 0.5
	var p := pose_at(step_)
	_now.solve.ground = not flies()
	_now.show_pose(p, moves.book[keys[k]].face, 1.0)
	for i in 2:
		var n := k + (-1 if i == 0 else 1)
		_ghosts[i].visible = _ghosts_on and speed == 0.0 and n >= 0 and n < keys.size()
		if _ghosts[i].visible:
			var q := moves.get_pose(keys[n])
			_ghosts[i].solve.ground = not flies()
			_ghosts[i].show_pose(q, "calm", 1.0)
	for i in _names.get_child_count():
		(_names.get_child(i) as Button).modulate = Color("#ffd27a") if i == k and here else Color.WHITE
	_points.queue_redraw()
	_undo.disabled = before.is_empty()
	_keep.disabled = changed.is_empty()
	if speed == 0.0:
		_fill()
		_judge(p)


var _ghosts_on: bool = true


## Plain words about what is wrong with this pose.
func _judge(p: PackedFloat32Array) -> void:
	var open_ := PntCheck.joint(fig, _now.solve, p[PntPose.LONG])
	var floor_ := PntCheck.against_floor(fig, _now.solve)
	var out: Array[String] = []
	if open_ != "":
		out.append("Too far away for the arm or the leg: " + open_)
	if _now.solve.ground and floor_.x < -0.03:
		out.append("He is %d hundredths of his height in the floor." % roundi(-floor_.x * 100))
	_said.text = "\n".join(out + ([told] if told != "" else []))
	_said.modulate = Color("#ffb08a") if not out.is_empty() else Color("#bfe3c4")


func _tell(what: String) -> void:
	told = what
	if _said != null:
		_said.text = what


# --- changing -------------------------------------------------------------------------------------------------------------------------

func _remember(pose: String) -> void:
	before.append([pose, moves.get_pose(pose), moves.book[pose].face, (changed.get(pose, {}) as Dictionary).duplicate()])
	if before.size() > 200:
		before.pop_front()


## One number of the pose that is shown. nth: which one of the word.
func change(word: String, nth: int, to: float, remember: bool = true) -> void:
	var pose := keys[key()]
	if remember:
		_remember(pose)
	var p := moves.get_pose(pose)
	p[PntPose.at[word] + nth] = to
	moves.book[pose].p = p
	if not changed.has(pose):
		changed[pose] = {}
	changed[pose][word] = true
	told = "%s is changed, not saved yet." % pose
	_show()


func change_face(to: String) -> void:
	var pose := keys[key()]
	_remember(pose)
	moves.book[pose].face = to
	if not changed.has(pose):
		changed[pose] = {}
	changed[pose]["face"] = true
	_show()


## Pulls at a point: d in body heights, x ahead, y up.
func pull(which: String, d: Vector2) -> void:
	var pose := keys[key()]
	if absf(at[key()] - step_) > 0.01:
		go(at[key()])
	var p: PackedFloat32Array = moves.book[pose].p
	match which:
		"hips", "near hand", "far hand", "near foot", "far foot":
			var word: String = JOINTS[which][1][0]
			if "foot" in word:
				d.y = maxf(d.y, -p[PntPose.at[word] + 1])
			var was := p.duplicate()
			var from := point(which)
			change(word, 0, p[PntPose.at[word]] + d.x, false)
			change(word, 1, maxf(p[PntPose.at[word] + 1] + d.y, 0.0) if "foot" in word else p[PntPose.at[word] + 1] + d.y, false)
			if which != "hips" and from != Vector2.INF and d.length() > 0.0005:
				var went := (point(which) - from) / tall
				went.y = -went.y
				if went.dot(d) < d.length_squared() * 0.75:      # the number stops where the limb stops
					was[PntPose.at[word]] += clampf(went.x, -absf(d.x), absf(d.x))
					was[PntPose.at[word] + 1] += clampf(went.y, -absf(d.y), absf(d.y))
					moves.book[pose].p = was
					if went.dot(d) < d.length_squared() * 0.4:
						told = "The %s is not longer than this. Pull the hips along, or the chest." % ("leg" if "foot" in word else "arm")
					_show()
		"chest":
			change("bend", 0, p[PntPose.BEND] + d.x * TURNS_A_BODY, false)
		"head":
			_head_to(pose, _crown() + Vector2(d.x, -d.y))
		"weapon":
			var goal := _tip() + Vector2(d.x, -d.y)
			if not flies():
				goal.y = minf(goal.y, 0.0)
			for i in 16:                          # the floor holds the weapon higher than the pose says: go on until it is seen where it was pulled to
				var hand := PntSolve.seen(_now.solve.place("hand_r"))
				var off := rad_to_deg((_tip() - hand).angle_to(goal - hand))
				if absf(off) < 0.5:
					break
				change("aim", 0, moves.book[pose].p[PntPose.AIM] - off, false)


## Nods and turns the head until its crown is where it was pulled to, as far as a neck goes.
func _head_to(pose: String, goal: Vector2) -> void:
	for i in 6:
		var off := goal - _crown()
		if off.length() < 0.002:
			break
		var p: PackedFloat32Array = moves.book[pose].p
		var ways: Array[Vector2] = []            # where the crown goes with two degrees of each
		for word: int in [PntPose.NOD, PntPose.TILT]:
			var q := p.duplicate()
			q[word] += 2.0
			var here := _crown()
			_now.solve.pose(q)
			ways.append((_crown() - here) / 2.0)
			_now.solve.pose(p)
		var by: Array[float] = []
		for n in 2:
			by.append(clampf(off.dot(ways[n]) / (ways[0].length_squared() + ways[1].length_squared() + 1e-6), -12.0, 12.0))
		change("nod", 0, clampf(p[PntPose.NOD] + by[0], -60.0, 60.0), false)
		change("tilt", 0, clampf(p[PntPose.TILT] + by[1], -45.0, 45.0), false)


func _crown() -> Vector2:
	return PntSolve.seen(_now.solve.carried("head", Vector3(0, float(fig.marks.get("crown", 1.0)) - 0.03, 0)))


func take_back() -> void:
	if before.is_empty():
		return
	var one: Array = before.pop_back()
	moves.book[one[0]].p = one[1]
	moves.book[one[0]].face = one[2]
	changed[one[0]] = one[3]
	if (one[3] as Dictionary).is_empty():
		changed.erase(one[0])
	_show()


## Into poses.txt of the figure. "" or what went wrong.
func save() -> String:
	var file := fig.folder.path_join("poses.txt")
	var text := FileAccess.get_file_as_string(file) if FileAccess.file_exists(file) else ""
	for pose: String in changed:
		var own := text.contains("pose %s\n" % pose)
		var one: Dictionary = moves.book[pose]
		var new_ := {}
		if not own:                               # "like" takes numbers and face along, these three it does not
			for w: String in ["steps", "hold", "with"]:
				if str(one[w]) not in ["0", ""]:
					new_[w] = one[w]
		for w: String in changed[pose]:
			new_[w] = one.face if w == "face" else Array((one.p as PackedFloat32Array).slice(PntPose.at[w], PntPose.at[w] + int(PntPose.WORDS[w][0])))
		text = PntPen.change(text, pose, new_)
	if changed.is_empty():
		_tell("Nothing is changed, so there is nothing to save.")
		return ""
	var f := FileAccess.open(file, FileAccess.WRITE)
	if f == null:
		_tell("%s can't be written: %s" % [file, error_string(FileAccess.get_open_error())])
		return told
	f.store_string(text)
	f.close()
	var n := changed.size()
	changed.clear()
	PntMoves.forget()                            # the next one who opens this figure reads it anew
	_keep.disabled = true
	_tell("Saved: %d pose%s in %s" % [n, "" if n == 1 else "s", file])
	return ""


# --- the window ------------------------------------------------------------------------------------------------------------------------

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color("#33413f")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 0)
	add_child(row)
	_list = ItemList.new()
	_list.custom_minimum_size = Vector2(150, 0)
	_list.focus_mode = Control.FOCUS_NONE
	_list.item_selected.connect(func(i: int) -> void:
		if not _quiet:
			choose(_list.get_item_text(i)))
	row.add_child(_list)
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(mid)
	var how := Label.new()
	how.text = HOW
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	how.add_theme_font_size_override("font_size", 15)
	how.modulate = Color("#ffe2a6")
	mid.add_child(how)
	_stage = Control.new()
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.clip_contents = true
	_stage.gui_input.connect(_on_stage)
	_stage.resized.connect(_place)
	mid.add_child(_stage)
	_points = Control.new()
	_points.set_anchors_preset(Control.PRESET_FULL_RECT)
	_points.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_points.draw.connect(_draw_points)
	_stage.add_child(_points)
	_said = Label.new()
	_said.custom_minimum_size = Vector2(0, 44)
	_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_said.add_theme_font_size_override("font_size", 14)
	mid.add_child(_said)
	_names = HBoxContainer.new()
	mid.add_child(_names)
	_line = HSlider.new()
	_line.step = 0.25
	_line.focus_mode = Control.FOCUS_NONE
	_line.custom_minimum_size = Vector2(0, 26)
	_line.value_changed.connect(func(v: float) -> void:
		if not _quiet:
			speed = 0.0
			go(v))
	mid.add_child(_line)
	var bar := HBoxContainer.new()
	mid.add_child(bar)
	for one: Array in [["Play", func() -> void: play(1.0)], ["Slow", func() -> void: play(0.25)], ["Stop", func() -> void: play(0.0)], ["Ghosts", ghosts], ["Take back", take_back], ["Save", save]]:
		var b := Button.new()
		b.text = one[0]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(one[1])
		bar.add_child(b)
		if one[0] == "Take back":
			_undo = b
		elif one[0] == "Save":
			_keep = b
	var side := ScrollContainer.new()
	side.custom_minimum_size = Vector2(300, 0)
	side.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(side)
	_panel = VBoxContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_child(_panel)
	_ask = ConfirmationDialog.new()
	_ask.title = "Not saved yet"
	_ask.dialog_text = "You changed something and did not save it."
	_ask.ok_button_text = "Save and close"
	_ask.cancel_button_text = "Stay here"
	_ask.add_button("Close without saving", false, "leave")
	_ask.confirmed.connect(func() -> void:
		if save() == "":
			get_tree().quit())
	_ask.custom_action.connect(func(_a: StringName) -> void: get_tree().quit())
	add_child(_ask)


## Closing the window with something unsaved asks first.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		if asks():
			_ask.popup_centered()
		else:
			get_tree().quit()


func asks() -> bool:
	return not changed.is_empty()


func _place() -> void:
	for b: PntBody in [_now] + _ghosts:
		if b != null:
			b.position = feet()
	_points.queue_redraw()


func feet() -> Vector2:
	return Vector2(_stage.size.x * 0.46, _stage.size.y - 46.0)


func ghosts() -> void:
	_ghosts_on = not _ghosts_on
	_show()


func play(how_fast: float) -> void:
	speed = how_fast
	if speed > 0.0 and step_ >= _line.max_value - 0.5:
		step_ = 0.0
	_show()


func _physics_process(_delta: float) -> void:
	if _now == null:
		return
	if _now.position != feet():
		_place()
	for b: PntBody in [_now] + _ghosts:
		if b.visible:
			b.live(b.position, Vector2(-0.0006, 0))
	if speed > 0.0:
		go(step_ + speed if step_ + speed < _line.max_value else 0.0)
	else:
		for b: PntBody in [_now] + _ghosts:
			if b.visible:
				b.solve.pose(pose_at(step_) if b == _now else moves.get_pose(keys[clampi(key() + (-1 if b == _ghosts[0] else 1), 0, keys.size() - 1)]))
				b.redraw(1.0)


func _tip() -> Vector2:
	if not fig.id.has("weapon"):
		return PntSolve.seen(_now.solve.place("hand_r"))
	var w: int = fig.id.weapon
	return PntSolve.seen(_now.solve.spot[w] + _now.solve.turn[w] * Vector3(0, float(fig.marks.blade.to) * _now.solve.size[w] if fig.marks.has("blade") else 0.8, 0))


## Where a point is on the stage, px. INF: he has none, or it follows the other hand.
func point(which: String) -> Vector2:
	if which == "weapon":
		return feet() + _tip() * tall if fig.id.has("weapon") else Vector2.INF
	if which == "far hand" and fig.id.has("weapon") and pose_at(step_)[PntPose.BOTH] > 0.5:
		return Vector2.INF
	if which == "head":
		return feet() + _crown() * tall
	var bone: String = JOINTS[which][0]
	return feet() + PntSolve.seen(_now.solve.place(bone)) * tall if fig.id.has(bone) else Vector2.INF


func _draw_points() -> void:
	_points.draw_line(Vector2(0, feet().y), Vector2(_stage.size.x, feet().y), Color(1, 1, 1, 0.22), 2.0)
	if _now == null or speed > 0.0:
		return
	for j: String in JOINTS:
		var p := point(j)
		if p == Vector2.INF:
			continue
		_points.draw_circle(p, 8.0, Color(0.05, 0.05, 0.08, 0.75))
		_points.draw_circle(p, 5.5, Color("#ffd27a") if j == joint else Color("#f4f1e4"))
		if j == _over:
			var font := get_theme_default_font()
			var wide := font.get_string_size(j, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			_points.draw_rect(Rect2(p + Vector2(13, -25), Vector2(wide + 12, 22)), Color(0.05, 0.05, 0.08, 0.85))
			_points.draw_string(font, p + Vector2(19, -9), j, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffd27a"))


func _on_stage(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_pull = ""
		if event.pressed and speed == 0.0:
			_pull = near_to(event.position)
			if _pull != "":
				joint = _pull
				go(at[key()])
				_remember(keys[key()])
	elif event is InputEventMouseMotion and _pull == "":
		var now_over := near_to(event.position) if speed == 0.0 else ""
		if now_over != _over:
			_over = now_over
			_points.queue_redraw()
	elif event is InputEventMouseMotion:
		var z := _now.solve.place(JOINTS[_pull][0]).z
		var near := PntSolve.NEAR / (PntSolve.NEAR - minf(z, PntSolve.NEAR - 0.5))
		pull(_pull, Vector2(event.relative.x, -event.relative.y) / tall / near)


## The point under this place of the stage, or "".
func near_to(place: Vector2) -> String:
	var best := NEAR
	var out := ""
	for j: String in JOINTS:
		var p := point(j)
		if p != Vector2.INF and p.distance_to(place) < best:
			best = p.distance_to(place)
			out = j
	return out


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed():
		return
	match (event as InputEventKey).keycode:
		KEY_LEFT: go(step_ - 1.0)
		KEY_RIGHT: go(step_ + 1.0)
		KEY_UP: go(at[maxi(key() - 1, 0)])
		KEY_DOWN: go(at[mini(key() + 1, at.size() - 1)])
		KEY_SPACE: play(1.0 if speed == 0.0 else 0.0)
		KEY_S: save()
		KEY_Z: take_back()
		KEY_G: ghosts()


var _filled: String = ""


## The numbers of the chosen joint, each with a slider and its meaning.
func _fill() -> void:
	var pose := keys[key()]
	var p: PackedFloat32Array = moves.book[pose].p
	var now_ := pose + joint
	if now_ != _filled:
		_filled = now_
		for c in _panel.get_children():
			c.free()
		var top := Label.new()
		top.text = "%s: %s" % [pose, joint]
		_panel.add_child(top)
		_face = OptionButton.new()
		_face.focus_mode = Control.FOCUS_NONE
		for f: String in PntBody.FACES:
			_face.add_item(f)
		_face.item_selected.connect(func(i: int) -> void: change_face(_face.get_item_text(i)))
		if joint == "head":
			_panel.add_child(_face)
		else:
			_face.free()
		for w: String in JOINTS[joint][1]:
			var about := Label.new()
			about.text = "%s: %s" % [w, PntPose.WORDS[w][2]]
			about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			about.add_theme_font_size_override("font_size", 12)
			about.modulate = Color(1, 1, 1, 0.75)
			_panel.add_child(about)
			for n in int(PntPose.WORDS[w][0]):
				_panel.add_child(_slider(w, n))
	_quiet = true
	for c in _panel.get_children():
		if c.has_meta("word"):
			var v := p[PntPose.at[c.get_meta("word")] + int(c.get_meta("nth"))]
			(c.get_child(1) as HSlider).set_value_no_signal(v)
			(c.get_child(2) as Label).text = PntPen.short(v)
	if joint == "head":
		_face.select(PntBody.FACES.keys().find(moves.book[pose].face))
	_quiet = false


func _slider(w: String, n: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.set_meta("word", w)
	row.set_meta("nth", n)
	var name_ := Label.new()
	name_.custom_minimum_size = Vector2(52, 0)
	name_.text = PARTS[n] if int(PntPose.WORDS[w][0]) > 1 else ""
	name_.add_theme_font_size_override("font_size", 12)
	row.add_child(name_)
	var s := HSlider.new()
	var kind := "share" if w in SHARES else ("length" if w in LENGTHS or "foot" in w and n < 3 else "turn")
	s.min_value = RANGE[kind].x
	s.max_value = RANGE[kind].y
	s.step = 0.5 if kind == "turn" else 0.005
	s.allow_greater = true
	s.allow_lesser = true
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.drag_started.connect(func() -> void: _remember(keys[key()]))
	s.value_changed.connect(func(v: float) -> void:
		if not _quiet:
			change(w, n, v, false))
	row.add_child(s)
	var v := Label.new()
	v.custom_minimum_size = Vector2(48, 0)
	v.add_theme_font_size_override("font_size", 12)
	row.add_child(v)
	return row
