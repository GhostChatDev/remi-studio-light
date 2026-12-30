class_name TalRemark
extends Control
## What the companion says on the way: a small box with her face, the game goes on. Never over a fight or an open screen; then it is said again later.
## Which remark and when: remarks.json. It counts as said only when it was heard to its end.

const LOOKS: int = 45                                # steps between two looks
const REST: int = 420                                # steps of silence after a remark
const LETTER: float = 3.2                            # steps to read one letter
const LEAST: int = 110

var host: TalScreens
var talk: TalTalk = null
var id: String = ""
var says: String = ""
var _t: int = 0
var _left: int = 0
var _silent: int = 90
var _box: Control = null
var _line: Dictionary = {}
var _room: String = ""                               # she speaks of this one; elsewhere it makes no sense


func relook() -> void:
	if _box != null and talk != null:
		_build(_line)


func _physics_process(_delta: float) -> void:
	if _may_not() or talk != null and host.tale.now.room != _room:
		return _stop()
	_t += 1
	if talk != null:
		_stand()
		_left -= 1
		if _left <= 0:
			_go_on()
		return
	_silent -= int(_silent > 0)
	if _silent == 0 and _t % LOOKS == 0:
		var r := _that_fits()
		if not r.is_empty():
			id = r.talk
			_room = host.tale.now.room
			talk = TalTalk.new(host.tale, id)
			_go_on()


func _may_not() -> bool:
	return host.top != null or host.tale.now.room == "" or host.is_fighting()


func _that_fits() -> Dictionary:
	var now := host.tale.now
	for r: Dictionary in host.tale.book.remarks:
		if r.room != "" and r.room != now.room or not TalAsk.yes(r.when, host.tale):
			continue
		if not now.remarks.has(r.talk) or r.again > 0.0 and now.steps - now.remarks[r.talk] > r.again * 3600.0:
			return r
	return {}


func _go_on() -> void:
	_line = talk.next()
	if _line.has("say"):
		says = _line.say
		_left = maxi(roundi(says.length() * LETTER), LEAST)
		return _build(_line)
	if _line.is_empty():
		host.tale.now.remarks[id] = host.tale.now.steps
	_stop()
	_silent = REST


func _stop() -> void:
	if talk == null:
		return
	talk = null
	says = ""
	_silent = maxi(_silent, 120)
	_box.queue_free()
	_box = null


func _build(line: Dictionary) -> void:
	if _box != null:
		_box.queue_free()
	var look := host.look
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", look.box("card", Color(look.colour("panel"), 0.92), look.colour("card_edge"), 1.0, 0.4))
	var row := HBoxContainer.new()
	var face := TalFace.of(host.tale.book.people[line.who] if host.tale.book.people.has(line.who) else TalForm.usual("person"), look.px(2.6))
	face.mood = line.mood
	face.talks = true
	row.add_child(face)
	var wide := minf(look.size * 19.0, look.view.x * 0.42)
	var words := look.label(line.say, 1.0, look.ink, true)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.custom_minimum_size.x = wide
	row.add_child(words)
	panel.add_child(row)
	TalLook.untouched(panel)
	add_child(panel)
	_box = panel
	_stand()


## Low in the middle, on the ground below the feet; the words for the button go above it. No thumb is there.
func _stand() -> void:
	_box.reset_size()
	_box.position = Vector2((host.look.view.x - _box.size.x) * 0.5, host.look.view.y - _box.size.y - host.look.size * 0.6)


## So much room it takes at the lower edge.
func high() -> float:
	return _box.size.y if _box != null else 0.0
