class_name TalScreen
extends Control
## Base of every screen of TalScreens. A new one overrides build() and, if it needs them, yes(), back(), more(), move().
##   func build() -> void: add_child(look.label("Hello")); focus_first()
## Buttons made with look.button(text, does, id) are chosen with keys, controller, mouse and thumbs; after a rebuild the same id is chosen again.

var host: TalScreens
var g: TalGame
var what: String = ""
var id: String = ""
var look: TalLook: get = _look
var _chosen_id: String = ""


func _look() -> TalLook:
	return host.look


func t(word: String, how: Dictionary = {}) -> String:
	return g.book.t(word, how)


## Makes all of it anew.
func rebuild() -> void:
	remember()
	for c in get_children():
		remove_child(c)
		c.queue_free()
	build()
	choose(_chosen_id)


func build() -> void:
	pass


## true: it went one step back itself; false: the screen is closed.
func back() -> bool:
	return false


func more() -> void:
	pass


func yes() -> void:
	var b := get_viewport().gui_get_focus_owner() as Button
	if b != null and is_ancestor_of(b) and not b.disabled:
		b.pressed.emit()
	else:
		choose("")


func move(side: Side) -> void:
	var now := get_viewport().gui_get_focus_owner()
	if now == null or not is_ancestor_of(now):
		return choose(_chosen_id)
	var next := now.find_valid_focus_neighbor(side)
	if next != null and is_ancestor_of(next) and next != now:
		next.grab_focus()
		SndBox.play("menu")


# --- which button is chosen ------------------------------------------------------------------------------------------------------------------------

func buttons() -> Array[Button]:
	var out: Array[Button] = []
	for b: Button in find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.focus_mode != FOCUS_NONE:
			out.append(b)
	return out


func remember() -> void:
	var now := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if now != null and is_ancestor_of(now) and now.has_meta("id"):
		_chosen_id = now.get_meta("id")


func by_id(which: String) -> Button:
	for b in buttons():
		if b.get_meta("id", "") == which:
			return b
	return null


func choose(which: String) -> void:
	var b := by_id(which)
	if b == null and not buttons().is_empty():
		b = by_id(first()) if by_id(first()) != null else buttons()[0]
	if b != null:
		b.grab_focus()
		_into_view(b)


## A list knows its places only after a frame; then the chosen one is brought into sight.
func _into_view(b: Button) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(b) or not is_ancestor_of(b):
		return
	var up: Node = b.get_parent()
	while up != self and not up is ScrollContainer:
		up = up.get_parent()
	if up is ScrollContainer:
		(up as ScrollContainer).ensure_control_visible(b)


## The id that is chosen first.
func first() -> String:
	return ""
