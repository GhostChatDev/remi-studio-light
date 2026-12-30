class_name TalPageLog
extends TalPage
## What was said last, newest below. Up and down turn it.


func first() -> String:
	return "close"


func build() -> void:
	var all := VBoxContainer.new()
	for l: Dictionary in g.said:
		var row := HBoxContainer.new()
		var who := look.short(t("person." + l.who) if l.who != "" else t("ui.you"), 0.9, look.gold)
		who.size_flags_horizontal = SIZE_FILL
		who.size_flags_vertical = SIZE_SHRINK_BEGIN
		who.custom_minimum_size.x = look.px(6.0)
		row.add_child(who)
		row.add_child(look.label(("> " if l.has("chosen") else "") + l.say, 1.0, look.soft if l.has("chosen") else look.ink, true))
		all.add_child(row)
	if g.said.is_empty():
		all.add_child(look.label(t("ui.empty"), 1.0, look.soft))
	_scroll = look.scroll(all)
	_scroll.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_scroll)
	_to_the_end.call_deferred()


func _to_the_end() -> void:
	if is_inside_tree():
		await get_tree().process_frame
		_scroll.scroll_vertical = 999999


func move(side: Side) -> bool:
	if side in [SIDE_TOP, SIDE_BOTTOM]:
		_scroll.scroll_vertical += look.px(3.0) * (1 if side == SIDE_BOTTOM else -1)
		return true
	return false
