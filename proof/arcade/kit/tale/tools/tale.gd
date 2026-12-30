extends SceneTree
## Reads all data of an adventure and tells in plain words what is wrong. Exit code 1 when something is.
##   godot --headless -s kit/tale/tools/tale.gd -- data=res://game/data                   the check, with money and levels by area
##   godot --headless -s kit/tale/tools/tale.gd -- data=... talk=dorrit_first             a talk as text;  talk=all  every one
##   godot --headless -s kit/tale/tools/tale.gd -- data=... quest=nets                    a quest as text;  quest=all
##   godot --headless -s kit/tale/tools/tale.gd -- data=... pull=1                        moves words out of talks.txt into the language file
##   godot --headless -s kit/tale/tools/tale.gd -- words=1                                all words of the data files, conditions and orders


func _initialize() -> void:
	var words := {}
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.substr(word.find("=") + 1)
	if words.has("words"):
		_words()
		return quit(0)
	if not words.has("data"):
		print("Which game? Add  -- data=res://game/data")
		return quit(1)
	if words.has("pull"):
		print("%d lines moved into the language file" % TalCheck.pull(words.data, words.get("language", "")))
	var book := TalBook.open(words.data)
	if words.has("talk"):
		for id: String in book.talks.talks if words.talk == "all" else [words.talk]:
			print("\n".join(TalCheck.talk(book, id)), "\n")
	elif words.has("quest"):
		for id: String in book.quests if words.quest == "all" else [words.quest]:
			print("\n".join(TalCheck.quest(book, id)), "\n")
	else:
		return quit(_check(book))
	quit(0)


func _check(book: TalBook) -> int:
	var got := TalCheck.run(book)
	print("\n", book.t("title"), "   ", book.folder, "\n  ", got.counts)
	print("\nMONEY AND LEVELS, area by area, on the average")
	print("\n".join(got.purse))
	for h: String in got.hints:
		print("LOOK:  ", h)
	for p: String in got.problems:
		print("WRONG: ", p)
	print("\n", "Nothing is wrong." if got.problems.is_empty() else "%d things are wrong." % got.problems.size())
	return 0 if got.problems.is_empty() else 1


func _words() -> void:
	for part: String in TalForm.PARTS:
		print("\n", part.to_upper(), "   (%s.json)" % part if TalForm.FILES.has(part) else "")
		for word: String in TalForm.PARTS[part]:
			var row: Array = TalForm.PARTS[part][word]
			var usual := "" if str(row[1]) in ["", "{  }", "[]", "{}"] else "   (usual: %s)" % str(row[1])
			print("  %-14s %-14s %s%s" % [word, row[0], row[2], usual])
	for pair: Array in [["CONDITIONS (when, needs, if, [ ])", TalAsk.WORDS], ["ORDERS (does, * in a talk)", TalDo.WORDS]]:
		print("\n", pair[0])
		for word: String in pair[1]:
			print("  %-10s %-18s %s" % [word, " ".join(pair[1][word][0]), pair[1][word][1]])
