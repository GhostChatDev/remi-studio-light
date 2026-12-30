class_name TalPageJobs
extends TalPage
## The log of jobs: open ones with their aims and numbers, done ones. Yes: this one is shown while one plays.


func modes() -> Array[String]:
	return ["open_jobs", "done_jobs"]


func _all() -> Array:
	return g.quests.log().filter(func(q: Dictionary) -> bool: return q.done == (mode == "done_jobs"))


func fill() -> void:
	var before := ""
	for q: Dictionary in _all():
		if q.kind != before:
			heading(t("ui." + q.kind))
			before = q.kind
		line(q.id, null, q.title, "*" if g.now.follows == q.id else "", seen("quest." + q.id), q.done)


func detail(id: String) -> void:
	for q: Dictionary in _all():
		if q.id != id:
			continue
		_detail.add_child(look.label(q.title, 1.2, look.gold, true))
		_detail.add_child(look.label(q.says, 1.0, look.ink, true))
		for a: Dictionary in q.aims:
			var row := HBoxContainer.new()
			var mark := Control.new()
			mark.custom_minimum_size = Vector2(look.px(1.2), look.px(1.2))
			mark.draw.connect(func() -> void: TalIcon.sign(mark, mark.size * 0.5, "done" if a.done else "aim", look.size * 0.5))
			row.add_child(mark)
			row.add_child(look.label(a.text + ("   %d / %d" % [a.n, a.of] if a.of > 1 else ""), 1.0, look.good if a.done else look.ink, true))
			_detail.add_child(row)
		var giver: String = g.book.quests[id].giver
		if giver != "":
			var by := HBoxContainer.new()
			by.add_child(TalFace.of(g.book.people[giver], look.px(2.6)).snap())
			by.add_child(look.label(t("person." + giver), 0.9, look.soft))
			_detail.add_child(by)


func act(id: String) -> void:
	if mode == "open_jobs":
		g.now.follows = id
		did("")
