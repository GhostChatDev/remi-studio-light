class_name TalPageMap
extends TalPage
## The map: rooms open field by field as one walks, "!" where somebody has a job, a star where something is to be done, the save stones to travel from.
## Travelling is possible while she stands at a stone (screens.travel_from: "stone", or "everywhere").

var _view: TalMapView


func first() -> String:
	return "close"


func build() -> void:
	var halves := HBoxContainer.new()
	halves.set_anchors_preset(PRESET_FULL_RECT)
	halves.add_theme_constant_override("separation", look.px(0.7))
	add_child(halves)
	_view = TalMapView.new()
	_view.g = g
	_view.look = look
	_view.stands = frame.host.stands
	var card := look.card(0.3)
	card.add_child(_view)
	halves.add_child(TalLook.fill(card, 1.75))
	var side := VBoxContainer.new()
	halves.add_child(TalLook.fill(look.scroll(side), 1.0))
	side.add_child(look.label(t("ui.you_are", {"what": t("room." + g.now.room)}), 1.0, look.ink, true))
	side.add_child(look.label(t("ui.day", {"n": g.now.day, "time": t("time." + g.time())}), 0.85, look.soft))
	for area: String in g.book.areas_in_order():
		if g.book.rooms_of(area).any(func(r: String) -> bool: return g.now.seen.has(r)):
			_area(side, area)
	side.add_child(look.label(t("ui.stones"), 0.85, look.gold))
	var may := _may_travel()
	if not may:
		side.add_child(look.label(t("ui.travel_no"), 0.85, look.soft, true))
	for id: String in g.now.stones:
		var b := look.row_button(t("room." + TalBook.spot(id).room), _travel.bind(id), "stone_" + id)
		b.disabled = not may or TalBook.spot(id).room == g.now.room
		b.focus_mode = FOCUS_NONE if b.disabled else FOCUS_ALL
		b.focus_entered.connect(func() -> void: _view.picked = id)
		side.add_child(b)
	side.add_child(_legend())


func _area(side: VBoxContainer, area: String) -> void:
	side.add_child(look.label(t("area." + area), 1.05, look.gold, true))
	side.add_child(look.bar(g.map.percent(area) / 100.0, g.book.areas[area].colour as Color if g.book.areas[area].colour is Color else Color.from_string(g.book.areas[area].colour, look.gold), 0.35))
	var secrets := g.map.secrets(area)
	side.add_child(look.label(t("ui.percent", {"n": g.map.percent(area)}) + ("    " + t("ui.secrets", {"n": secrets[0], "of": secrets[1]}) if secrets[1] > 0 else ""), 0.85, look.soft, true))


## What the signs mean, in words.
func _legend() -> Control:
	var rows := HFlowContainer.new()
	rows.add_theme_constant_override("h_separation", look.px(0.8))
	for word: String in ["you", "job", "aim"]:
		var row := HBoxContainer.new()
		var mark := Control.new()
		mark.custom_minimum_size = Vector2(look.px(1.1), look.px(1.1))
		mark.draw.connect(func() -> void: TalIcon.sign(mark, mark.size * 0.5, word, look.size * 0.42))
		row.add_child(mark)
		row.add_child(look.label(t("ui.%s_here" % word), 0.8, look.soft))
		rows.add_child(row)
	return rows


func _may_travel() -> bool:
	return frame.host.travel_from == "everywhere" or frame.host.at_stone and g.now.stones.any(func(id: String) -> bool: return id.begins_with(g.now.room + "."))


func _travel(id: String) -> void:
	SndBox.play("level_up")
	frame.host.close()
	g.map.travel(id)
