extends TestKit
## The add-on Dialogue Manager with our box: a talk driven by the keys of a player. It brings its own talk, so yours may change.
## The last part reads every .dialogue file of the game for mistakes. Keep it: a mistake in a talk that was good before gives no ERROR at the import,
## and the game goes on with the old talk.

const TALK: String = "res://tests/dialogue_manager/miller.dialogue"


class Story extends RefCounted:
	var hero_name: String = "Ida"
	var coins: int = 4
	var met_miller: bool = false
	var bag: Array[String] = []

	func give(what: String) -> void:
		bag.append(what)


var box: RichTextLabel
var over: int = 0


func run() -> void:
	var story := Story.new()
	await _talk(story)
	await _again(story)
	await _luck(story)
	_mistakes()


func _talk(story: Story) -> void:
	await _open("start", story)
	check(box.text == "Miller: A new face. Mind the wheel.", "he does not know her yet: " + box.text)
	await _key(KEY_ENTER)
	check(story.met_miller and box.answers.size() == 3 and "> Flour, please." in box.text, "the talk changed a variable of the game and gives three answers")
	await _key(KEY_ENTER)
	check(story.coins == 1 and story.bag == (["flour"] as Array[String]), "flour costs 3 of 4 coins and is in the bag")
	check(box.get_parsed_text() == "Miller: Three coins. Here you are, careful, it dusts.", "bold is shown, not read: " + box.get_parsed_text())
	await _key(KEY_ENTER)
	check(box.answers.size() == 2 and not "Flour" in box.text, "back at the question: one coin buys no flour, so that answer is gone")
	await _key(KEY_DOWN)
	check("> Nothing." in box.text, "down chooses the next answer")
	await _key(KEY_ENTER)
	check(box.text == "Miller: Go well." and over == 0, "it jumps to the farewell")
	await _key(KEY_ENTER)
	check(box.text == "" and over == 1, "the talk is over, and says so once")


func _again(story: Story) -> void:
	await _open("start", story)
	check(box.text == "Miller: Back again, Ida?", "now he knows her by name: " + box.text)
	var french := Translation.new()
	french.locale = "fr"
	french.add_message("Go well.", "Bonne route.", "dialogue")
	TranslationServer.add_translation(french)
	var before := TranslationServer.get_locale()
	TranslationServer.set_locale("fr")
	await _open("bye", story)
	check(box.text == "Miller: Bonne route.", "translated: " + box.text)
	TranslationServer.set_locale(before)
	TranslationServer.remove_translation(french)
	await _open("ask", story)
	var words := JSON.stringify(box.line.to_serialized())
	var back: DialogueLine = await DialogueLine.new_from_serialized(JSON.parse_string(words), [story])
	check(back.text == "What do you want?" and not back.responses[0].is_allowed and back.responses[1].is_allowed, "saved in the middle of a talk and taken up again")
	box.queue_free()
	box = null


func _luck(story: Story) -> void:
	var rows: Array[String] = ["", ""]
	for i in 2:
		root.get_node("DialogueManager").reseed_randomizer(7)
		for k in 20:
			rows[i] += (await (load(TALK) as DialogueResource).get_next_dialogue_line("luck", [story])).text.left(1)
	check(rows[0] == rows[1] and "R" in rows[0] and "G" in rows[0] and "B" in rows[0], "chance follows the seed: " + rows[0])


## Every talk of the game, with the line of each mistake.
func _mistakes() -> void:
	check(_wrong("~ start\nMiller: Hello.\n=> nowhere\nMiller: {{coins +}}\n", "a planted one").size() >= 2, "planted mistakes are found")
	for file in _talks("res://"):
		var wrong := _wrong(FileAccess.get_file_as_string(file), file)
		check(wrong.is_empty(), "no mistake in %s%s" % [file, "" if wrong.is_empty() else ": " + "; ".join(wrong)])


func _wrong(text: String, file: String) -> Array:
	return DMCompiler.compile_string(text, file).errors.map(func(one: DMError) -> String: return "line %d, %s" % [one.line_number, DMConstants.get_error_message(one.error)])


func _talks(folder: String) -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".dialogue"):
			out.append(folder.path_join(file))
	for sub in DirAccess.get_directories_at(folder):
		if not folder.path_join(sub) in ["res://addons", "res://.godot"]:
			out.append_array(_talks(folder.path_join(sub)))
	return out


func _open(cue: String, story: Story) -> void:
	if box != null:
		box.queue_free()
	box = load("res://game/dialogue_manager/box.gd").new()
	box.over.connect(func() -> void: over += 1)
	root.add_child(box)
	box.open(TALK, cue, story)
	await frames(3)


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
	await frames(3)
