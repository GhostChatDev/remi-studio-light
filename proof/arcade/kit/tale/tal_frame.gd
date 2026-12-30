class_name TalFrame
extends TalScreen
## The big frame round a page: tabs or a title above, money at the right, a line of help below. The page itself is a TalPage.
##   screens.open("bag")          the pages by name: PAGES

const PAGES: Dictionary = {"bag": "tal_page_bag.gd", "jobs": "tal_page_jobs.gd", "map": "tal_page_map.gd", "level": "tal_page_level.gd", "settings": "tal_page_settings.gd",
	"shop": "tal_page_shop.gd", "craft": "tal_page_craft.gd", "log": "tal_page_log.gd"}

var page: TalPage
var _coins: Label


func build() -> void:
	var dim := ColorRect.new()
	dim.color = look.colour("back")
	dim.set_anchors_preset(PRESET_FULL_RECT)
	add_child(dim)
	var edge := MarginContainer.new()
	edge.set_anchors_preset(PRESET_FULL_RECT)
	var small := minf(look.view.y * 0.035, look.size)
	for side: String in ["left", "right"]:
		edge.add_theme_constant_override("margin_" + side, maxi(roundi(small), roundi((look.view.x - look.size * 62.0) * 0.5)))
	for side: String in ["top", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, roundi(small))
	add_child(edge)
	var panel := PanelContainer.new()
	edge.add_child(panel)
	var all := VBoxContainer.new()
	panel.add_child(all)
	all.add_child(_head())
	var old := page
	page = load("res://kit/tale/" + PAGES[what]).new()
	page.frame = self
	page.keep(old)
	TalLook.fill(page)
	all.add_child(page)
	page.build()
	g.changed.connect(_money)
	_money()


func _exit_tree() -> void:
	if g != null and g.changed.is_connected(_money):
		g.changed.disconnect(_money)


func rebuild() -> void:
	if g.changed.is_connected(_money):
		g.changed.disconnect(_money)
	super()


func _head() -> Control:
	var head := HBoxContainer.new()
	if what in TalScreens.TABS and g.now.room != "":
		var small := _tab_letters()
		for tab in TalScreens.TABS:
			var b := look.button(t("ui." + tab), func() -> void: host.open(tab), "tab_" + tab)
			b.toggle_mode = true
			b.button_pressed = tab == what
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.clip_text = true
			b.add_theme_font_size_override("font_size", small)
			head.add_child(b)
			if tab == "level" and g.now.free > 0 or tab == "jobs" and _news("quest.") or tab == "bag" and _news("item."):
				_dot(b)
	else:
		var keeper := _who()
		if keeper != "":
			var face := TalFace.of(g.book.people[keeper], look.px(2.4))
			face.mood = "glad"
			head.add_child(face.snap())
		var title := look.short(_title(), 1.3, look.gold)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.add_child(title)
	_coins = look.label("", 1.0, look.gold)
	head.add_child(_coins)
	head.add_child(look.button(t("ui.close"), host.close, "close"))
	return head


## Large letters may be too wide for five tabs: then those are as large as fits.
func _tab_letters() -> int:
	var widest := 1.0
	for tab in TalScreens.TABS:
		widest = maxf(widest, look.theme.default_font.get_string_size(t("ui." + tab), HORIZONTAL_ALIGNMENT_LEFT, -1, look.px(1.0)).x)
	var room := (minf(look.view.x, look.size * 62.0) - look.size * 13.5) / TalScreens.TABS.size() - look.size * 1.75
	return mini(look.px(1.0), floori(look.px(1.0) * room / widest))


func _news(kind: String) -> bool:
	return g.now.fresh.any(func(id_: String) -> bool: return id_.begins_with(kind))


func _dot(b: Button) -> void:
	b.draw.connect(func() -> void: b.draw_circle(Vector2(b.size.x - look.size * 0.45, look.size * 0.45), look.size * 0.2, look.gold))


func _who() -> String:
	if what == "shop":
		return g.book.shops[id].keeper
	return id if what == "craft" and g.book.people.has(id) else ""


func _title() -> String:
	return t("shop." + id) if what == "shop" else t("ui.craft") if what == "craft" else t("ui." + ("talk_log" if what == "log" else what))


func _money() -> void:
	if is_instance_valid(_coins):
		_coins.text = t("ui.coins", {"n": g.now.coins})


func first() -> String:
	return page.first() if page != null else ""


func choose(which: String) -> void:
	super("" if which == "" or which.begins_with("tab_") and which != "tab_" + what else which)


func back() -> bool:
	return page.back()


func more() -> void:
	page.more()


func move(side: Side) -> void:
	if not page.move(side):
		super(side)
