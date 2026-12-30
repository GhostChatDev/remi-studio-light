class_name TalPageLevel
extends TalPage
## Level, experience and four numbers; a point goes where the player puts it. The numbers are small and say what they do.


func first() -> String:
	return "add_health"


func build() -> void:
	var all := VBoxContainer.new()
	all.set_anchors_preset(PRESET_FULL_RECT)
	all.add_theme_constant_override("separation", look.px(0.3))
	add_child(all)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", look.px(1.0))
	top.add_child(look.label("%s %d" % [t("ui.level"), g.now.level], 1.5, look.gold))
	var xp := VBoxContainer.new()
	xp.size_flags_horizontal = SIZE_EXPAND_FILL
	xp.size_flags_vertical = SIZE_SHRINK_CENTER
	xp.add_theme_constant_override("separation", look.px(0.1))
	xp.add_child(look.label(t("ui.at_top") if g.levels.at_the_top() else t("ui.to_next", {"n": g.now.xp, "of": g.levels.to_next(), "next": g.now.level + 1}), 0.85, look.soft))
	xp.add_child(look.bar(1.0 if g.levels.at_the_top() else float(g.now.xp) / g.levels.to_next(), look.gold))
	top.add_child(xp)
	all.add_child(top)
	all.add_child(look.label(t("ui.free_points", {"n": g.now.free}) if g.now.free > 0 else t("ui.no_points", {"n": g.now.level + 1}), 1.0, look.ink if g.now.free > 0 else look.soft))
	var rows := VBoxContainer.new()
	var numbers := g.levels.numbers()
	for stat in TalForm.STATS:
		rows.add_child(_row(stat, numbers[stat]))
	all.add_child(look.scroll(rows))


func _row(stat: String, value: int) -> Control:
	var card := look.card(0.35)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", look.px(0.8))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	words.add_child(look.label(t("stat." + stat), 1.1))
	words.add_child(look.label(t("stat.%s.says" % stat), 0.85, look.soft, true))
	row.add_child(words)
	var number := look.label(str(value), 1.4, look.gold)
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(number)
	var by: int = g.book.levels.stats[stat].point
	var b := look.button("+%d" % by, func() -> void: _give(stat), "add_" + stat)
	b.custom_minimum_size.x = look.px(3.6)
	b.disabled = g.now.free <= 0
	row.add_child(b)
	card.add_child(row)
	return card


func _give(stat: String) -> void:
	if g.levels.spend(stat):
		did("", "level_up")
