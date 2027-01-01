extends RichTextLabel
## The start for talks with Dialogue Manager: a box with a name, the words and the answers. ui_accept goes on, ui_up and ui_down choose. Yours now: change it.
##   var box = load("res://game/dialogue_manager/box.gd").new(); hud.add_child(box); box.open("res://game/dialogue_manager/first.dialogue", "start", self)
## `state` is the object whose variables and functions the talk reads and changes: `if coins < 3`, `do coins -= 3`, `do give("lamp")`.

signal over

var talk: DialogueResource
var state: Object
var line: DialogueLine                                 # what is said now; null when nobody speaks
var answers: Array = []
var at: int = 0


func _init() -> void:
	bbcode_enabled = true
	size = Vector2(600, 120)


func open(file: String, cue: String, with: Object) -> void:
	talk = load(file)
	state = with
	_go(cue)


func _go(id: String) -> void:
	line = await talk.get_next_dialogue_line(id, [state])      # does the ifs, changes and jumps on the way to the next words
	at = 0
	answers = line.responses.filter(func(one: DialogueResponse) -> bool: return one.is_allowed) if line != null else []
	_show()
	if line == null:
		over.emit()


func _show() -> void:
	text = "" if line == null else ("%s: %s" % [line.character, line.text] if line.character != "" else line.text)
	for i in answers.size():
		text += "\n%s %s" % [">" if i == at else "  ", answers[i].text]


func _unhandled_input(event: InputEvent) -> void:
	if line == null or not event.is_pressed() or event.is_echo():
		return
	at = clampi(at + int(event.is_action("ui_down")) - int(event.is_action("ui_up")), 0, maxi(answers.size() - 1, 0))
	_show()
	if event.is_action("ui_accept"):
		_go(answers[at].next_id if not answers.is_empty() else line.next_id)
