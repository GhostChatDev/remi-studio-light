class_name CmbLabPanel
extends CanvasLayer
## What stands round the picture of the lab: the moves on the left, the dials on the right, time and foes below, and the bar of steps.
## Made and filled by CmbLab. A dial is made for every number of a move; what it means stands in CmbWords and shows under the mouse.

const DARK := Color("#12141d")
const INK := Color("#dfe6f2")
const DIM := Color("#8b95ab")
const HOT := Color("#ffc65c")
const PARTS: Dictionary = {"startup": Color("#f09a2c"), "active": Color("#ef4b43"), "recovery": Color("#4b8ee6"), "loop": Color("#3a4154"), "hurt": Color("#b15bd6")}
const FOE_PARTS: Dictionary = {"stun": Color("#ffd75e"), "fly": Color("#ffef9f"), "down": Color("#9a8a4e"), "rise": Color("#6d6645"), "dizzy": Color("#ff9ff0"), "warn": Color("#f09a2c"), "attack": Color("#ef4b43"), "free": Color("#8effd0"), "dead": Color("#22252f")}

var lab: CmbLab
var dials: VBoxContainer
var moves: VBoxContainer
var bar: Control
var words: Label
var facts: Label
var _of: String = ""
var _picked: Dictionary = {}


static func colour_of(step: Dictionary) -> Color:
	return Color.WHITE if not step.ran else PARTS.get(step.hero, PARTS.loop)


func _ready() -> void:
	layer = 30
	var theme := _theme()
	var left := _side(theme, Control.PRESET_LEFT_WIDE, 226)
	_title(left, "MOVES")
	moves = _scroll(left)
	var right := _side(theme, Control.PRESET_RIGHT_WIDE, 268)
	_title(right, "NUMBERS")
	dials = _scroll(right)
	_below(theme)
	_fill_moves()
	show_dials(lab.move)


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 13
	t.set_color("font_color", "Label", INK)
	t.set_constant("separation", "VBoxContainer", 3)
	for state: Array in [["normal", Color("#232838")], ["hover", Color("#313850")], ["pressed", Color("#5a4a22")], ["focus", Color(0, 0, 0, 0)]]:
		var box := StyleBoxFlat.new()
		box.bg_color = state[1]
		box.set_corner_radius_all(4)
		box.content_margin_left = 8
		box.content_margin_right = 8
		box.content_margin_top = 3
		box.content_margin_bottom = 3
		t.set_stylebox(state[0], "Button", box)
	t.set_color("font_color", "Button", INK)
	t.set_color("font_pressed_color", "Button", HOT)
	return t


func _side(theme: Theme, where: int, wide: int) -> VBoxContainer:
	var back := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(DARK, 0.93)
	box.set_content_margin_all(8)
	back.add_theme_stylebox_override("panel", box)
	back.theme = theme
	add_child(back)
	back.set_anchors_and_offsets_preset(where)
	if where == Control.PRESET_LEFT_WIDE:
		back.offset_right = wide
	else:
		back.offset_left = -wide
	back.offset_bottom = -132
	var inside := VBoxContainer.new()
	back.add_child(inside)
	return inside


func _title(on: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", DIM)
	on.add_child(l)


func _scroll(on: Control) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	on.add_child(s)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(v)
	return v


func _button(on: Control, text: String, what: Callable, hint: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = hint
	b.focus_mode = Control.FOCUS_NONE          # or the space bar would press it instead of jumping
	b.pressed.connect(what)
	on.add_child(b)
	return b


# --- the moves -------------------------------------------------------------------------------------------------------------------------------------

func _fill_moves() -> void:
	var seen := {}
	for r in lab.list.rows():
		if seen.has(r.move):
			continue
		seen[r.move] = true
		var how: String = r.path if r.book == "ground" else "air: " + r.path
		var b := _button(moves, "%s\n%s" % [r.move, how], pick.bind(r.move), lab.list.moves.get(r.move, {}).get("say", ""))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 12)
		_picked[r.move] = b
	_picked[CmbLab.SPIN] = _button(moves, "%s\nhold the button of the spin" % CmbLab.SPIN, pick.bind(CmbLab.SPIN), "gathers who is marked and bursts the marks")
	_picked[CmbLab.SPIN].alignment = HORIZONTAL_ALIGNMENT_LEFT
	_picked[CmbLab.SPIN].add_theme_font_size_override("font_size", 12)


func pick(id: String) -> void:
	lab.try_move(id)
	show_dials(id)


# --- the dials -------------------------------------------------------------------------------------------------------------------------------------

func show_dials(id: String) -> void:
	_of = id
	for c in dials.get_children():
		c.free()
	for name_: String in _picked:
		(_picked[name_] as Button).modulate = HOT if name_ == id else Color.WHITE
	if id == CmbLab.SPIN:
		_group("spin", id)
		_group("sparks", "sparks")
		_group(lab.s.hero.spark_kind, "spark " + lab.s.hero.spark_kind)
	else:
		_group(id, "%s   %s" % [id, lab.numbers_of(id).get("weight", "")])
	_group("timing", "all rows")


## A dial for every number that stands there.
func _group(of: String, title: String) -> void:
	if dials.get_child_count() > 0:
		_title(dials, "")
	_title(dials, title)
	var now := lab.numbers_of(of)
	var table := lab.table_of(of)
	for word: String in now:
		if table.has(word) and (now[word] is float or now[word] is int):
			_dial(of, word, now[word], table[word])


func _dial(of: String, word: String, value: float, about: Array) -> void:
	var row := HBoxContainer.new()
	row.tooltip_text = about[3]
	dials.add_child(row)
	var l := Label.new()
	l.text = word
	l.custom_minimum_size.x = 88
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(l)
	var number := Label.new()
	var slide := HSlider.new()
	slide.focus_mode = Control.FOCUS_NONE
	slide.min_value = about[1]
	slide.max_value = maxf(about[2], value)
	slide.step = 1.0 if CmbWords.whole(about) or about[2] > 30.0 else 0.05
	slide.value = value
	slide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slide.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slide.value_changed.connect(func(v: float) -> void:
		number.text = _short(v)
		lab.changed(of, word, v))
	row.add_child(slide)
	number.text = _short(value)
	number.custom_minimum_size.x = 38
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(number)


static func _short(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, roundf(v)) else "%.2f" % v


# --- below: time, foes, the bar --------------------------------------------------------------------------------------------------------------------

func _below(theme: Theme) -> void:
	var back := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = DARK
	box.set_content_margin_all(8)
	back.add_theme_stylebox_override("panel", box)
	back.theme = theme
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	back.offset_top = -132
	var v := VBoxContainer.new()
	back.add_child(v)
	var row := HBoxContainer.new()
	v.add_child(row)
	_title(row, "TIME")
	var times := ButtonGroup.new()
	for name_: String in CmbLab.SPEEDS:
		_choice(row, name_, times, func() -> void: lab.hold.every = CmbLab.SPEEDS[name_], name_ == "1/1")
	_button(row, "ONE STEP", func() -> void:
		lab.hold.every = 0
		times.get_buttons()[-1].button_pressed = true
		lab.hold.once(), "one sixtieth of a second")
	_title(row, "  FOE")
	var foes := ButtonGroup.new()
	for name_ in CmbLab.FOES:
		_choice(row, name_, foes, func() -> void:
			lab.foe_kind = name_
			lab.build(), name_ == lab.foe_kind)
	_title(row, "  ")
	_switch(row, "BOXES", true, func(on: bool) -> void: lab.boxes.visible = on)
	_switch(row, "HOLD", false, func(on: bool) -> void: CmbHero.easy = on).tooltip_text = "hold the button instead of pressing it again and again"
	_button(row, "FILM", lab.film, "every step of this move as pictures in one file")
	_button(row, "SAVE", lab.save, "write the numbers into the list")
	bar = Control.new()
	bar.custom_minimum_size.y = 46
	bar.draw.connect(_draw_bar)
	v.add_child(bar)
	var last := HBoxContainer.new()
	v.add_child(last)
	facts = Label.new()
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	last.add_child(facts)
	words = Label.new()
	words.add_theme_color_override("font_color", HOT)
	words.clip_text = true
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	last.add_child(words)


func _choice(on: Control, text: String, group: ButtonGroup, what: Callable, now: bool) -> void:
	var b := _button(on, text, what)
	b.toggle_mode = true
	b.button_group = group
	b.button_pressed = now


func _switch(on: Control, text: String, now: bool, what: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = true
	b.button_pressed = now
	b.focus_mode = Control.FOCUS_NONE
	b.toggled.connect(what)
	on.add_child(b)
	return b


func _process(_delta: float) -> void:
	bar.queue_redraw()
	words.text = lab.said
	var b := lab.last_blow()
	facts.text = "%s   startup %d   active %d   recovery %d   frozen %d      hits %d" % [b.move, b.startup, b.active, b.recovery, b.frozen, lab.s.counter.count] if b.move != "" else "X blade   Z jump   V sparks   F spin   C roll   G other sparks"


## One cell for each step: above the hero, below the nearest foe. White edge: the hit holds the time. A light dot: from here the next blow may come.
func _draw_bar() -> void:
	var wide := 9.0
	var many := int(bar.size.x / wide)
	var from := maxi(lab.line.size() - many, 0)
	for i in range(from, lab.line.size()):
		var l := lab.line[i]
		var x := (i - from) * wide
		bar.draw_rect(Rect2(x, 2, wide - 1, 20), PARTS.get(l.hero, PARTS.loop))
		bar.draw_rect(Rect2(x, 24, wide - 1, 14), FOE_PARTS.get(l.foe, PARTS.loop))
		if not l.ran:
			bar.draw_rect(Rect2(x, 2, wide - 1, 5), Color.WHITE)
		elif l.opens:
			bar.draw_rect(Rect2(x + 2, 15, 4, 4), Color.WHITE)
	bar.draw_string(ThemeDB.fallback_font, Vector2(0, 45), "above: she   below: the foe   orange before it hits, red it hits, blue after   yellow: the foe is helpless   white: the hit holds the time   dot: the next blow may come", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DIM)
