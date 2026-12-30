class_name TalPageCraft
extends TalPage
## The workbench: patterns she knows, what they need and what is missing, and how the finished piece compares with what is worn.


func fill() -> void:
	for id: String in g.trade.patterns(frame.id):
		var ready := g.trade.missing(id).is_empty()
		var makes: String = g.book.patterns[id].makes
		line(id, TalIcon.of(g.book.items[makes], look.px(1.5)), t("item." + makes), t("ui.done") if g.now.made.has(makes) else "", false, not ready)


func detail(id: String) -> void:
	var p: Dictionary = g.book.patterns[id]
	item_head(p.makes, t("slot." + g.book.items[p.makes].slot) if g.book.items[p.makes].kind == "gear" else "")
	if g.book.items[p.makes].kind == "gear":
		comparison(p.makes)
	_detail.add_child(look.label(t("ui.needs"), 0.85, look.gold))
	var rows := GridContainer.new()
	rows.columns = 4
	rows.add_theme_constant_override("h_separation", look.px(0.6))
	for item: String in p.of:
		_need(rows, TalIcon.of(g.book.items[item], look.px(1.3)), t("item." + item), g.bag.count(item), p.of[item])
	if p.coins > 0:
		_need(rows, Control.new(), t("ui.coins", {"n": p.coins}), g.now.coins, p.coins)
	_detail.add_child(rows)
	action(t("ui.make"), act.bind(id), "act", g.trade.missing(id).is_empty())


## Picture, name, have / need, and a tick or a cross: not by colour alone.
func _need(rows: GridContainer, icon: Control, name_: String, has_: int, n: int) -> void:
	var ok := has_ >= n
	rows.add_child(icon)
	rows.add_child(look.fitting(name_, look.view.x * 0.2))
	rows.add_child(look.label("%d / %d" % [mini(has_, n) if n > 20 else has_, n], 1.0, look.good if ok else look.bad))
	var mark := Control.new()
	mark.custom_minimum_size = Vector2(look.px(0.9), look.px(0.9))
	mark.size_flags_vertical = SIZE_SHRINK_CENTER
	mark.draw.connect(func() -> void:
		var s := mark.size
		if ok:
			mark.draw_polyline([s * Vector2(0.1, 0.55), s * Vector2(0.4, 0.85), s * Vector2(0.9, 0.15)], look.good, s.x * 0.16)
		else:
			mark.draw_line(s * 0.15, s * 0.85, look.bad, s.x * 0.16)
			mark.draw_line(s * Vector2(0.85, 0.15), s * Vector2(0.15, 0.85), look.bad, s.x * 0.16))
	rows.add_child(mark)


func act(id: String) -> void:
	var why := g.trade.make(id)
	did(why, "level_up")
	var makes: String = g.book.patterns[id].makes
	if why == "" and g.book.items[makes].kind == "gear" and g.bag.count(makes) > 0:
		var bag := g.bag                              # this page may be made anew before the answer comes
		frame.host.ask(t("ui.wear_now", {"what": t("item." + makes)}), [[t("ui.wear"), func() -> void: bag.wear(makes)], [t("ui.no"), Callable()]])
