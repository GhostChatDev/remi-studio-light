class_name TalPeople
extends RefCounted
## Who is where now, what they say now, and the sign over their head.
##   tale.people.here("street") -> {"A": "dorrit", "B": "ada"}       letter of the map -> person
##   tale.people.where("dorrit") -> {"room", "letter"} or {}         tale.people.talk_of("dorrit") -> a talk or ""
##   tale.people.sign("dorrit")                                       "job", "done", "news" or "": a new job, something to hand over, a new word

var _g: TalGame


func _init(tale: TalGame) -> void:
	_g = tale


func where(person: String) -> Dictionary:
	for p: Dictionary in _g.book.people.get(person, {"places": []}).places:
		if TalAsk.yes(p.when, _g):
			return {"room": p.room, "letter": p.letter} if p.room != "" else {}
	return {}


func here(room: String) -> Dictionary:
	var out := {}
	for person: String in _g.book.people:
		var at := where(person)
		if at.get("room", "") == room:
			out[at.letter] = person
	return out


## The first line that fits and has not been used up.
func talk_of(person: String) -> String:
	for l: Dictionary in _g.book.people.get(person, {"talks": []}).talks:
		if TalAsk.yes(l.when, _g) and not (l.once and _g.now.heard.has(l.talk)):
			return l.talk
	return ""


func sign(person: String) -> String:
	if _hands_over(person):
		return "done"
	var talk := talk_of(person)
	if talk == "":
		return ""
	for q: String in starts(talk):
		if _g.quests.may_start(q):
			return "job"
	return "news" if not _g.now.heard.has(talk) else ""


## A step waits for a word with this person, and all else in it is done.
func _hands_over(person: String) -> bool:
	for id in _g.quests.on():
		var s: Dictionary = _g.now.quests[id]
		var aims: Array = _g.book.quests[id].steps[s.at].aims
		var waits := false
		var ready := true
		for i in aims.size():
			var a: Dictionary = aims[i]
			var is_open: bool = _g.quests.count(a, s.n[i]) < a.n
			if is_open and (a.do == "talk" and str(a.what) == person or a.do == "bring" and a.to == person and _g.bag.count(str(a.what)) >= a.n):
				waits = true
			elif is_open:
				ready = false
		if waits and ready:
			return true
	return false


## The jobs a talk can begin, also behind answers and in talks it leads to.
func starts(talk: String) -> Array[String]:
	var out: Array[String] = []
	var seen := {}
	var open := [talk]
	while not open.is_empty():
		var id: String = open.pop_back()
		if seen.has(id) or not _g.book.talks.talks.has(id):
			continue
		seen[id] = true
		TalScript.each(_g.book.talks.talks[id], func(l: Dictionary) -> void:
			if l.k == "go":
				open.append(l.to)
			elif l.k == "do" and (l.order as String).begins_with("start "):
				out.append(l.order.get_slice(" ", 1)))
	return out
