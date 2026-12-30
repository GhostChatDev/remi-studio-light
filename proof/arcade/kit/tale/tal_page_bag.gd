class_name TalPageBag
extends TalPage
## The bag: what is worn, gear with its comparison, food, materials, things for quests. Yes puts on, takes off or eats.


func fill() -> void:
	heading(t("ui.worn"))
	for slot: String in g.book.slots:
		var on := g.bag.worn(slot)
		line("slot_" + slot, TalIcon.of(g.book.items[on], look.px(1.5)) if on != "" else null, "%s: %s" % [t("slot." + slot), t("item." + on) if on != "" else t("ui.nothing_worn")], "", false, on == "")
	for kind in ["gear", "food", "material", "key", "thing"]:
		var all := g.bag.list(kind)
		if not all.is_empty():
			heading(t("ui." + kind))
		for id: String in all:
			line(id, TalIcon.of(g.book.items[id], look.px(1.5)), t("item." + id), "x%d" % g.bag.count(id) if g.bag.count(id) > 1 else "", seen("item." + id))


func _item(id: String) -> String:
	return g.bag.worn(id.trim_prefix("slot_")) if id.begins_with("slot_") else id


func detail(id: String) -> void:
	var item := _item(id)
	if item != "":
		var it: Dictionary = g.book.items[item]
		item_head(item, t("ui." + it.kind) if it.kind != "gear" else t("slot." + it.slot))
		if id.begins_with("slot_"):
			_numbers_of(it)
			action(t("ui.take_off"), act.bind(id), "act")
		elif it.kind == "gear":
			comparison(item)
			action(t("ui.wear"), act.bind(id), "act")
		elif it.kind == "food":
			_detail.add_child(look.label(t("ui.gives", {"n": it.heals}), 1.0, look.good))
			action(t("ui.eat"), act.bind(id), "act", g.now.health < g.most_health())
	_all_numbers()


func _numbers_of(it: Dictionary) -> void:
	for stat in TalForm.STATS:
		if it[stat] != 0:
			_detail.add_child(look.label("%s %+d" % [t("stat." + stat), it[stat]], 1.0, look.good if it[stat] > 0 else look.bad))


## Her own numbers, always in sight.
func _all_numbers() -> void:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", look.px(1.0))
	var n := g.levels.numbers()
	for stat in TalForm.STATS:
		var words: String = "%d/%d" % [g.now.health, n.health] if stat == "health" else str(n[stat])
		row.add_child(look.label("%s %s" % [t("stat." + stat), words], 0.9, look.soft))
	_detail.add_child(row)


func act(id: String) -> void:
	var item := _item(id)
	if item == "":
		return
	if id.begins_with("slot_"):
		g.bag.take_off(id.trim_prefix("slot_"))
		return did("")
	match g.book.items[item].kind:
		"gear":
			g.bag.wear(item)
			picked = "slot_" + g.book.items[item].slot
			did("")
		"food":
			var n := g.bag.eat(item)
			if n > 0:
				frame.host.ate.emit(n)
			did("" if n > 0 else "no.whole", "heal")
