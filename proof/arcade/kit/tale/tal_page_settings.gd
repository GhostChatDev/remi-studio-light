class_name TalPageSettings
extends TalPage
## Volumes, less motion, size of the letters, speed of the talk, voices; and the way out. Each line has a button for less and one for more.


func first() -> String:
	return "resume"


func build() -> void:
	var all := VBoxContainer.new()
	add_child(look.scroll(all))
	(get_child(0) as Control).set_anchors_preset(PRESET_FULL_RECT)
	if frame.what == "settings" and g.now.room != "":
		all.add_child(look.button(t("set.resume"), frame.host.close, "resume"))
	for word: String in ["sound", "music", "big", "speed", "blips", "calm"]:
		all.add_child(_row(word))
	if g.now.room != "":
		all.add_child(look.button(t("set.leave"), func() -> void: frame.host.chosen.emit("leave", 0), "leave"))


func _row(word: String) -> Control:
	var row := HBoxContainer.new()
	row.add_child(look.short(t("set." + word)))
	var least: int = TalSettings.LEAST.get(word, 0)
	var most: int = TalSettings.MOST[word]
	var now: int = TalSettings.now[word]
	if most - least == 1:
		var b := look.button(t("set.on") if now > 0 else t("set.off"), func() -> void: _turn(word, 1 if now == 0 else -1), "turn_" + word)
		b.custom_minimum_size.x = look.px(15.0)
		row.add_child(b)
		return row
	var less := _small("-", _turn.bind(word, -1), "less_" + word, now > least)
	row.add_child(less)
	if most == 10:
		var b := look.bar(now / 10.0, look.gold, 0.6)
		b.custom_minimum_size.x = look.px(9.0)
		b.size_flags_horizontal = SIZE_SHRINK_CENTER
		row.add_child(b)
	else:
		var l := look.label(t("set.%s.%d" % [word, now]), 1.0, look.gold)
		l.custom_minimum_size.x = look.px(9.0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(l)
	var more_ := _small("+", _turn.bind(word, 1), "more_" + word, now < most)
	row.add_child(more_)
	less.focus_neighbor_right = less.get_path_to(more_)          # the engine would rather take the wide button below
	more_.focus_neighbor_left = more_.get_path_to(less)
	return row


func _small(text: String, does: Callable, id: String, on: bool) -> Button:
	var b := look.button(text, does, id)
	b.custom_minimum_size.x = look.px(2.65)
	b.modulate.a = 1.0 if on else 0.4           # still there, so the chosen one does not jump away
	return b


func _turn(word: String, by: int) -> void:
	TalSettings.turn(word, by)
	SndBox.play("coin" if word == "sound" else "menu")
	if word == "big":
		frame.host.relook()
	else:
		frame.rebuild()
