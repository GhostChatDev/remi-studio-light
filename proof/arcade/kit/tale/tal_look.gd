class_name TalLook
extends RefCounted
## One theme for all screens, made from theme.json: colours now, painted frames later. Sizes come from the window, so letters are as large on a phone.
##   var look := TalLook.open("res://game/data", viewport)       look.theme       look.px(1.0) = the usual letters in px       look.ink, look.gold ...

const OWN: String = "res://kit/tale/data/theme.json"
const LETTERS: float = 0.0345            # of the height of the picture
const LEAST_POINTS: float = 14.5         # but never smaller for a finger's eye: points, a px of a web page
const THUMB: float = 36.0                # points a button is high at least when fingers are used

var data: Dictionary
var theme: Theme
var ink: Color
var soft: Color
var gold: Color
var good: Color
var bad: Color
var dark: Color
var size: float = 24.0                   # px of the usual letters
var view: Vector2
var finger: float = 0.0                  # least height of a button for a thumb, 0 without fingers


static func open(folder: String, at: Viewport) -> TalLook:
	var l := TalLook.new()
	var told: Array[String] = []
	l.data = TalReader.json(OWN, told)
	if FileAccess.file_exists(folder.path_join("theme.json")):
		l.data.merge(TalReader.json(folder.path_join("theme.json"), told), true)
	for t in told:
		push_warning(t)
	l.measure(at)
	return l


## Again after the window or the size of the letters changed.
func measure(at: Viewport) -> void:
	view = at.get_visible_rect().size
	var window := Vector2(at.get_window().size) if at.get_window() != null else view
	var point := TchPad.point_of(view, window, DisplayServer.screen_get_scale())
	finger = THUMB * point if TchPad.on() else 0.0
	size = clampf(maxf(view.y * LETTERS, LEAST_POINTS * point), 8.0, view.y * 0.062) * TalSettings.letters()
	for word: String in ["ink", "soft", "gold", "good", "bad", "dark"]:
		set(word, colour(word))
	_make()


func colour(word: String) -> Color:
	return Color.from_string(str(data.get(word, "")), Color("#f7ecd6"))


func px(times: float) -> int:
	return maxi(roundi(size * times), 6)


## A frame: flat, or the painted picture of that name.
func box(word: String, fill: Color, edge: Color = Color.TRANSPARENT, line: float = 0.0, pad: float = 0.5) -> StyleBox:
	var picture: String = str(data.get(word + "_picture", ""))
	var out: StyleBox
	if picture != "" and ResourceLoader.exists(picture):
		var t := StyleBoxTexture.new()
		t.texture = load(picture)
		t.set_texture_margin_all(float(data.get("edge", 24)))
		out = t
	else:
		var f := StyleBoxFlat.new()
		f.bg_color = fill
		f.set_corner_radius_all(int(float(data.get("round", 10)) * size / 24.0))
		f.border_color = edge
		f.set_border_width_all(ceili(line * size / 24.0))
		out = f
	out.set_content_margin_all(pad * size)
	return out


func _make() -> void:
	theme = Theme.new()
	var font := FontVariation.new()
	font.base_font = load(data.font) if str(data.get("font", "")) != "" and ResourceLoader.exists(data.font) else ThemeDB.fallback_font
	theme.default_font = font
	theme.default_font_size = px(1.0)
	theme.set_color("font_color", "Label", ink)
	theme.set_color("font_outline_color", "Label", dark)
	theme.set_constant("line_spacing", "Label", px(0.12))
	theme.set_stylebox("panel", "PanelContainer", box("panel", colour("panel"), colour("card_edge"), 2.0, 0.8))
	theme.set_stylebox("normal", "Button", _wide(box("button", colour("button"), colour("card_edge"), 1.0, 0.4)))
	theme.set_stylebox("hover", "Button", _wide(box("button", colour("button_down"), colour("card_edge"), 1.0, 0.4)))
	theme.set_stylebox("pressed", "Button", _wide(box("button", colour("button_down"), gold, 1.0, 0.4)))
	theme.set_stylebox("disabled", "Button", _wide(box("button", Color(colour("button"), 0.45), Color(colour("card_edge"), 0.5), 1.0, 0.4)))
	theme.set_stylebox("focus", "Button", _wide(box("focus", Color(gold, 0.16), gold, 3.0, 0.4)))
	for word: String in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
		theme.set_color(word, "Button", ink)
	theme.set_color("font_pressed_color", "Button", gold)
	theme.set_color("font_disabled_color", "Button", Color(soft, 0.6))
	for word: String in ["separation", "h_separation", "v_separation"]:
		for kind: String in ["VBoxContainer", "HBoxContainer", "GridContainer", "HFlowContainer"]:
			theme.set_constant(word, kind, px(0.35))
	var bar := StyleBoxFlat.new()
	bar.bg_color = Color(soft, 0.55)
	bar.set_corner_radius_all(px(0.2))
	bar.set_content_margin_all(px(0.16))
	for word: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		theme.set_stylebox(word, "VScrollBar", bar)
	theme.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())


func _wide(b: StyleBox) -> StyleBox:
	b.content_margin_left = 0.7 * size
	b.content_margin_right = 0.7 * size
	return b


# --- small parts of a screen -----------------------------------------------------------------------------------------------------------------------

func label(text: String, times: float = 1.0, colour_: Color = ink, wraps: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", px(times))
	l.add_theme_color_override("font_color", colour_)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wraps:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## Only to be looked at: a click and a finger go through it to what lies below.
static func untouched(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for one: Control in c.find_children("*", "Control", true, false):
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE


## A label as wide as its words, but never wider than `most` px: then it goes on in the next line.
func fitting(text: String, most: float, times: float = 1.0, colour_: Color = ink) -> Label:
	var l := label(text, times, colour_)
	if theme.default_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px(times)).x > most:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = most
	return l


## A label that gets three dots when there is no room, instead of pushing the others away.
func short(text: String, times: float = 1.0, colour_: Color = ink) -> Label:
	var l := label(text, times, colour_)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func button(text: String, does: Callable, id: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = maxf(px(1.75), finger)
	b.mouse_filter = Control.MOUSE_FILTER_PASS       # a finger that drags a list may begin on a button
	b.set_meta("id", id if id != "" else text)
	b.pressed.connect(does)
	return b


## The same for a column: words that are too long go on in a second line instead of making the screen wider.
func row_button(text: String, does: Callable, id: String = "") -> Button:
	var b := button(text, does, id)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


func card(pad: float = 0.6) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box("card", colour("card"), colour("card_edge"), 1.0, pad))
	return p


static func fill(c: Control, part: float = 1.0) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = part
	return c


## A list that can be longer than the screen; it follows the chosen button.
func scroll(inside: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	s.add_child(inside)
	inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return fill(s) as ScrollContainer


## A bar: part 0 to 1.
func bar(part: float, colour_: Color, high: float = 0.4) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px(4), px(high))
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), dark)
		c.draw_rect(Rect2(Vector2(2, 2), Vector2((c.size.x - 4) * clampf(part, 0, 1), c.size.y - 4)), colour_))
	return c
