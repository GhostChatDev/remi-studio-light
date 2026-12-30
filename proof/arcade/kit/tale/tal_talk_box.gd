class_name TalTalkBox
extends TalScreen
## The box for talk: portrait, name, words that appear letter by letter with a soft voice, answers as buttons, a log and a way to skip.
##   screens.talk(tale.talk_to("dorrit"))
## A press shows the rest of the words, the next press goes on. Read by tests: shown (words), whole (all letters are there), choices.

const PAUSE: Dictionary = {".": 12, "!": 12, "?": 12, ",": 6, ":": 8, ";": 6}      # steps the voice waits after these

var talk: TalTalk
var shown: String = ""
var choices: Array = []
var _now: Dictionary = {}
var _letters: float = 0.0
var _wait: int = 0
var _words: Label
var _face: TalFace
var _more: Control
var _panel: PanelContainer
var _tight: bool = false                 # long words, many answers, large letters: then it can be scrolled
var _t: int = 0


func build() -> void:
	if _now.is_empty() and choices.is_empty():
		_next()
		if talk.over:
			return
	mouse_filter = MOUSE_FILTER_STOP
	var room := MarginContainer.new()
	room.set_anchors_preset(PRESET_FULL_RECT)
	room.mouse_filter = MOUSE_FILTER_IGNORE
	var side := maxi(roundi(look.size * 0.8), roundi((look.view.x - look.size * 46.0) * 0.5))
	for word: String in ["left", "right"]:
		room.add_theme_constant_override("margin_" + word, side)
	room.add_theme_constant_override("margin_top" if host.talk_above else "margin_bottom", roundi(minf(look.size * 0.9, look.view.y * 0.035)))
	add_child(room)
	var panel := PanelContainer.new()
	panel.size_flags_vertical = SIZE_SHRINK_BEGIN if host.talk_above else SIZE_SHRINK_END
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	room.add_child(panel)
	_panel = panel
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", look.px(0.9))
	panel.add_child(row)
	var all := VBoxContainer.new()
	all.mouse_filter = MOUSE_FILTER_IGNORE
	all.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(all)
	_portrait(row)
	all.add_child(_head())
	if _tight:
		var inside := VBoxContainer.new()
		var list := look.scroll(inside)
		list.custom_minimum_size.y = look.view.y * 0.9 - look.px(4.2)
		all.add_child(list)
		all = inside
	_words = look.label(shown, 1.12, look.ink, true)
	_words.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_words.custom_minimum_size.y = look.px(1.12) * (3.3 if choices.is_empty() else 1.4)
	all.add_child(_words)
	for i in choices.size():
		var b := look.button(choices[i], _answer.bind(i), "answer_%d" % i)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		all.add_child(b)
	_show_letters()
	_fit()


## How high it is, is known a frame later.
func _fit() -> void:
	await get_tree().process_frame
	if not _tight and is_instance_valid(_panel) and _panel.size.y > look.view.y * 0.95:
		_tight = true
		rebuild()


func _portrait(row: HBoxContainer) -> void:
	var who: String = _now.get("who", "")
	if not g.book.people.has(who):
		return
	var mine: bool = who == g.book.book.hero or who == g.book.book.companion
	var card := look.card(0.15)
	card.size_flags_vertical = SIZE_SHRINK_BEGIN
	card.mouse_filter = MOUSE_FILTER_IGNORE
	_face = TalFace.of(g.book.people[who], look.px(6.4))
	_face.mood = _now.get("mood", "calm")
	_face.flip = mine
	card.add_child(_face)
	row.add_child(card)
	if not mine:
		row.move_child(card, 0)


func _head() -> Control:
	var head := HBoxContainer.new()
	head.mouse_filter = MOUSE_FILTER_IGNORE
	var who: String = _now.get("who", "")
	head.add_child(look.short(t("person." + who) if who != "" else "", 1.1, look.gold))
	_more = Control.new()
	_more.custom_minimum_size = Vector2(look.px(1.2), look.px(1.0))
	_more.mouse_filter = MOUSE_FILTER_IGNORE
	_more.draw.connect(_draw_more)
	head.add_child(_more)
	for spec: Array in [["ui.log", func() -> void: host.open("log")], ["ui.skip", more]]:
		var b := look.button(t(spec[0]), spec[1], spec[0])
		b.focus_mode = FOCUS_NONE
		b.custom_minimum_size.y = maxf(look.px(1.55), look.finger * 0.9)
		b.custom_minimum_size.x = look.finger * 1.5
		b.add_theme_font_size_override("font_size", look.px(0.8))
		if not TchPad.on() and spec[0] == "ui.skip":
			b.text += "  " + host.button_name("act_shoot")
		head.add_child(b)
	return head


## A small mark that says: press, there is more. It only moves if motion is wanted.
func _draw_more() -> void:
	if not whole() or not choices.is_empty():
		return
	var s := _more.size
	var y := 0.0 if ActJuice.calm else s.y * 0.08 * sin(_t * 0.12)
	_more.draw_colored_polygon([Vector2(s.x * 0.2, s.y * 0.35 + y), Vector2(s.x * 0.8, s.y * 0.35 + y), Vector2(s.x * 0.5, s.y * 0.8 + y)], look.gold)


func whole() -> bool:
	return _letters >= shown.length()


func _next() -> void:
	_take(talk.next())


func _take(what_now: Dictionary) -> void:
	_tight = false
	if what_now.has("choose"):
		choices = what_now.choose
		_letters = shown.length()
	elif what_now.has("say"):
		choices = []
		_now = what_now
		shown = what_now.say
		_letters = 0.0
		_wait = 0
	else:
		host.close.call_deferred()


func yes() -> void:
	if not choices.is_empty():
		return super()
	if not whole():
		_letters = shown.length()
		return _show_letters()
	_next()
	if not talk.over:
		rebuild()


func _answer(i: int) -> void:
	SndBox.play("select")
	talk.answer(i)
	choices = []
	_chosen_id = ""
	_next()
	if not talk.over:
		rebuild()


## Runs to the next answers or to the end.
func more() -> void:
	if not choices.is_empty():
		return
	var last := talk.skip()
	if not g.said.is_empty() and last.has("choose"):
		var said: Dictionary = g.said[-1]
		_now = said
		shown = said.say
	_take(last)
	if not talk.over:
		rebuild()


## Going back goes on: a talk is never cut off in the middle.
func back() -> bool:
	if choices.is_empty():
		yes()
	return true


func move(side: Side) -> void:
	if not choices.is_empty():
		super(side)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and choices.is_empty():
		yes()


func _physics_process(_delta: float) -> void:
	_t += 1
	if talk.over or not is_instance_valid(_words) or not is_visible_in_tree():
		return
	_more.queue_redraw()
	if whole():
		if is_instance_valid(_face):
			_face.talks = false
		return
	if _wait > 0:
		_wait -= 1
		return
	var before := int(_letters)
	_letters = minf(_letters + TalSettings.speed(), shown.length())
	if int(_letters) > before:
		var c := shown[int(_letters) - 1]
		if TalSettings.now.speed < TalSettings.MOST.speed:
			_wait = PAUSE.get(c, 0) if int(_letters) < shown.length() else 0
		if int(_letters) % 3 == 1:
			TalVoice.letter(c, g.book.people.get(_now.get("who", ""), {"voice": 1.0}).voice)
	if is_instance_valid(_face):
		_face.talks = _wait == 0
	_show_letters()


func _show_letters() -> void:
	_words.visible_characters = -1 if whole() else int(_letters)
