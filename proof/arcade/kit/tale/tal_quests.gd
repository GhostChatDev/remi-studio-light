class_name TalQuests
extends RefCounted
## Jobs from quests.json: steps with aims, rewards, what follows, a small surprise. All of it looks at what has happened, so nothing is counted twice.
##   tale.quests.start("nets")                  tale.quests.tell("hunt", "nibbler")            the other aims look by themselves
##   tale.quests.log() -> [{id, kind, title, says, aims: [{text, n, of, done}], done}]          for a screen
##   tale.quests.markers() -> [{room, letter, quest, kind}]                                     for the map

var _g: TalGame
var _looks: bool = false


func _init(tale: TalGame) -> void:
	_g = tale


## "new", "on", "done", or "at 2".
func is_in(id: String, state: String) -> bool:
	var q: Dictionary = _g.now.quests.get(id, {})
	match state.get_slice(" ", 0):
		"new": return q.is_empty()
		"on": return not q.is_empty() and not q.done
		"done": return not q.is_empty() and q.done
		"at": return not q.is_empty() and not q.done and q.at == int(state.get_slice(" ", 1)) - 1
	return false


func may_start(id: String) -> bool:
	return _g.book.quests.has(id) and is_in(id, "new") and TalAsk.yes(_g.book.quests[id].needs, _g)


func start(id: String) -> bool:
	if not _g.book.quests.has(id) or not is_in(id, "new"):
		return false
	_g.now.quests[id] = {"at": 0, "n": _zeros(id, 0), "done": false}
	_fresh(id)
	_g.told.emit("quest_new", {"id": id, "what": _g.book.t("quest." + id)})
	look()
	return true


func _zeros(id: String, step: int) -> Array:
	var out := []
	var steps: Array = _g.book.quests[id].steps
	if step < steps.size():
		out.resize(steps[step].aims.size())
		out.fill(0)
	return out


## The log shows a dot beside what one has not read yet.
func _fresh(id: String) -> void:
	if not "quest." + id in _g.now.fresh:
		_g.now.fresh.append("quest." + id)


## Something happened that is only counted while a job is on: a foe is beaten (hunt), somebody was spoken to (talk; it also hands over what to bring).
func tell(what: String, id: String) -> void:
	for q: String in on():
		var s: Dictionary = _g.now.quests[q]
		var aims: Array = _g.book.quests[q].steps[s.at].aims
		for i in aims.size():
			var a: Dictionary = aims[i]
			if a.do == what and str(a.what) == id:
				s.n[i] = mini(s.n[i] + 1, a.n)
			elif what == "talk" and a.do == "bring" and a.to == id and s.n[i] < a.n and _g.bag.count(str(a.what)) >= a.n and _others_done(s, aims, i):
				_g.bag.take(str(a.what), a.n)
				s.n[i] = a.n
	look()


## Things are only handed over when everything else of the step is there too: nothing is given away for nothing.
func _others_done(s: Dictionary, aims: Array, but: int) -> bool:
	for i in aims.size():
		var a: Dictionary = aims[i]
		if i == but or s.n[i] >= a.n:
			continue
		if a.do == "bring" and a.to == aims[but].to:
			if _g.bag.count(str(a.what)) < a.n:
				return false
		elif count(a, s.n[i]) < a.n:
			return false
	return true


func on() -> Array:
	return _g.now.quests.keys().filter(func(id: String) -> bool: return _g.book.quests.has(id) and is_in(id, "on"))


## How much of an aim is done. `kept`: what was counted for it.
func count(a: Dictionary, kept: int) -> int:
	var what := str(a.what)
	match a.do:
		"find": return clampi(maxi(_g.now.found.get(what, 0), _g.bag.count(what)), 0, a.n)
		"craft": return clampi(_g.now.made.get(what, 0), 0, a.n)
		"reach": return a.n if _g.now.seen.has(what) else 0
		"clear": return a.n if what in _g.now.cleared else 0
	return kept


## Goes through all jobs that are on: whose step is done goes on, as far as it can.
func look() -> void:
	if _looks:
		return
	_looks = true
	var again := true
	while again:
		again = false
		for id: String in on():
			var s: Dictionary = _g.now.quests[id]
			var steps: Array = _g.book.quests[id].steps
			var aims: Array = steps[s.at].aims if s.at < steps.size() else []
			var ready := true
			for i in aims.size():
				ready = ready and count(aims[i], s.n[i]) >= aims[i].n
			if ready:
				_step_done(id)
				again = true
	_looks = false
	_g.changed.emit()


func _step_done(id: String) -> void:
	var quest: Dictionary = _g.book.quests[id]
	var s: Dictionary = _g.now.quests[id]
	var step: int = s.at
	s.at += 1
	s.n = _zeros(id, s.at)
	_fresh(id)
	var last: bool = s.at >= quest.steps.size()
	s.done = last
	if not last:
		_g.told.emit("quest_step", {"id": id, "what": _g.book.t("quest." + id), "says": says(id)})
	if step < quest.steps.size():
		_g.do(quest.steps[step].does)
	if quest.surprise.after == step + 1:
		if quest.surprise.talk != "":
			_g.ask_for("talk", quest.surprise.talk)
		_g.do(quest.surprise.does)
	if last:
		_reward(id, quest)


func _reward(id: String, quest: Dictionary) -> void:
	var gives: Dictionary = quest.gives
	_g.told.emit("quest_done", {"id": id, "what": _g.book.t("quest." + id)})
	_g.levels.add(gives.xp)
	_g.bag.pay_in(gives.coins)
	for item: String in gives.items:
		_g.bag.add(item, gives.items[item])
	for p: String in gives.patterns:
		_g.learn_pattern(p)
	for skill: String in gives.skills:
		_g.learn(skill)
	_g.do(gives.does)
	if quest.then != "":
		start(quest.then)


# --- for the screens -------------------------------------------------------------------------------------------------------------------------------

## What to do now, in the words of the file: quest.nets.1 for the first step.
func says(id: String) -> String:
	var s: Dictionary = _g.now.quests.get(id, {"at": 0, "done": false})
	return _g.book.t("quest.%s.%s" % [id, "done" if s.done else str(s.at + 1)])


func log() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in _g.now.quests:
		if not _g.book.quests.has(id):
			continue
		var s: Dictionary = _g.now.quests[id]
		var quest: Dictionary = _g.book.quests[id]
		var aims := []
		if not s.done:
			var all: Array = quest.steps[s.at].aims
			for i in all.size():
				var n := count(all[i], s.n[i])
				if all[i].do == "bring" and n < all[i].n:
					n = mini(_g.bag.count(str(all[i].what)), all[i].n)
				aims.append({"text": aim_text(all[i]), "n": n, "of": all[i].n, "done": n >= all[i].n})
		out.append({"id": id, "kind": quest.kind, "title": _g.book.t("quest." + id), "says": says(id), "aims": aims, "done": s.done, "fresh": "quest." + id in _g.now.fresh})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [a.done, a.kind != "main", a.id] < [b.done, b.kind != "main", b.id])
	return out


func aim_text(a: Dictionary) -> String:
	var what := _g.book.t("%s.%s" % [TalForm.AIMS.get(a.do, "item"), a.what])
	return _g.book.t("aim." + a.do, {"what": what, "to": _g.book.t("person." + a.to) if a.to != "" else ""})


## Where something is to be done now, and who has a job to give. Only rooms that were seen.
func markers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in on():
		var s: Dictionary = _g.now.quests[id]
		var aims: Array = _g.book.quests[id].steps[s.at].aims
		for i in aims.size():
			if count(aims[i], s.n[i]) < aims[i].n:
				for place: Dictionary in _g.map.places_of(aims[i]):
					out.append(place.merged({"quest": id, "kind": "aim"}))
	for id: String in _g.book.quests:
		var giver: String = _g.book.quests[id].giver
		if giver != "" and may_start(id):
			var at := _g.people.where(giver)
			if not at.is_empty() and _g.now.seen.has(at.room):
				out.append(at.merged({"quest": id, "kind": "job"}))
	return out
