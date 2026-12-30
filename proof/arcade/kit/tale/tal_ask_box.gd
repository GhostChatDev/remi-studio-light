class_name TalAskBox
extends TalScreen
## A question with a few answers. Use it through the screens:  screens.ask("Begin anew?", [["Yes", func() -> void: ...], ["No", Callable()]])

var question: String = ""
var answers: Array = []


func build() -> void:
	var dim := ColorRect.new()
	dim.color = look.colour("back")
	dim.set_anchors_preset(PRESET_FULL_RECT)
	add_child(dim)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(PRESET_FULL_RECT)
	add_child(middle)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(look.size * 22.0, look.view.x * 0.9)
	middle.add_child(panel)
	var all := VBoxContainer.new()
	panel.add_child(all)
	var words := look.label(question, 1.1, look.ink, true)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	all.add_child(words)
	for i in answers.size():
		all.add_child(look.row_button(answers[i][0], _answer.bind(i), "answer_%d" % i))


func _answer(i: int) -> void:
	var does: Callable = answers[i][1]
	host.close()
	if does.is_valid():
		does.call()


func back() -> bool:
	for i in answers.size():
		if not (answers[i][1] as Callable).is_valid():          # the answer that does nothing
			_answer(i)
			return true
	_answer(answers.size() - 1)
	return true
