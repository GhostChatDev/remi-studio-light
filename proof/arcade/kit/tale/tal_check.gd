class_name TalCheck
extends RefCounted
## Reads all data of a game and tells in plain sentences what is wrong and what is worth a look. The command: kit/tale/tools/tale.gd
##   var got := TalCheck.run(TalBook.open("res://game/data"))        got.problems, got.hints (sentences), got.purse (the table of money and levels)


static func run(book: TalBook) -> Dictionary:
	var problems: Array[String] = book.told + book.wrong_names
	var hints: Array[String] = TalNames.hints(book)
	var reach := TalReach.new(book)
	problems.append_array(reach.problems())
	hints.append_array(reach.hints())
	var purse := TalPurse.new(book, reach)
	problems.append_array(purse.problems())
	hints.append_array(purse.hints())
	return {"problems": problems, "hints": hints, "purse": purse.told(), "reach": reach, "counts": counts(book)}


static func counts(book: TalBook) -> String:
	var lines := [0]
	for id: String in book.talks.talks:
		TalScript.each(book.talks.talks[id], func(l: Dictionary) -> void: lines[0] += int(l.k == "say"))
	return "%d people, %d talks with %d lines, %d quests, %d items, %d patterns, %d rooms in %d areas, %d words" % [book.people.size(), book.talks.talks.size(), lines[0], book.quests.size(), book.items.size(),
		book.patterns.size(), book.rooms.size(), book.areas.size(), book.words.all.size()]


# --- previews as text ------------------------------------------------------------------------------------------------------------------------------

## A talk as a reader sees it, with all its answers.
static func talk(book: TalBook, id: String) -> Array[String]:
	if not book.talks.talks.has(id):
		return [book.unknown("talk", id)]
	var out: Array[String] = ["== %s   (talks.txt, line %d)" % [id, book.talks.at[id]]]
	_lines(book, book.talks.talks[id], "  ", out)
	return out


static func _lines(book: TalBook, lines: Array, tab: String, out: Array[String]) -> void:
	for l: Dictionary in lines:
		match l.k:
			"say": out.append("%s%s%s: %s" % [tab, book.words.t("person." + l.who), "" if l.mood == "calm" else " (%s)" % l.mood, _words(book, l.text)])
			"do": out.append("%s* %s" % [tab, l.order])
			"go": out.append("%s-> %s" % [tab, l.to])
			"if":
				out.append("%sif %s" % [tab, l.ask])
				_lines(book, l.lines, tab + "    ", out)
				if not l.other.is_empty():
					out.append(tab + "else")
					_lines(book, l.other, tab + "    ", out)
			"choose":
				for a: Dictionary in l.of:
					out.append("%s> %s%s" % [tab, "[%s] " % a.ask if a.ask != "" else "", _words(book, a.text)])
					_lines(book, a.lines, tab + "    ", out)


static func _words(book: TalBook, text: String) -> String:
	return book.t(text) if TalTalk._is_id(text) else text


static func quest(book: TalBook, id: String) -> Array[String]:
	if not book.quests.has(id):
		return [book.unknown("quest", id)]
	var q: Dictionary = book.quests[id]
	var out: Array[String] = ["%s   (%s, %s%s)" % [book.t("quest." + id), id, q.kind, ", from " + book.t("person." + q.giver) if q.giver != "" else ""]]
	if q.needs != "":
		out.append("  only when %s" % q.needs)
	for i in q.steps.size():
		out.append("  %d. %s" % [i + 1, book.t("quest.%s.%d" % [id, i + 1])])
		for a: Dictionary in q.steps[i].aims:
			var n := " x %d" % a.n if a.n > 1 else ""
			out.append("       %s %s%s%s" % [a.do, book.t("%s.%s" % [TalForm.AIMS.get(a.do, "item"), a.what]), n, " to " + book.t("person." + a.to) if a.to != "" else ""])
		if q.surprise.after == i + 1 and (q.surprise.talk != "" or not q.surprise.does.is_empty()):
			out.append("     surprise: %s" % "  ".join(([q.surprise.talk] + q.surprise.does).filter(func(x: String) -> bool: return x != "")))
	out.append("  done: %s" % book.t("quest.%s.done" % id))
	var g: Dictionary = q.gives
	var gives: Array[String] = ["%d xp" % g.xp, "%d coins" % g.coins]
	for item: String in g.items:
		gives.append("%d %s" % [g.items[item], book.t("item." + item)])
	for part: String in ["patterns", "skills", "does"]:
		for x: String in g[part]:
			gives.append(x)
	out.append("  gives: " + ", ".join(gives) + ("   then: " + q.then if q.then != "" else ""))
	var no := TalReach.new(book).why_no_quest(id)
	out.append("  can be finished" if no == "" else "  CAN'T BE FINISHED: " + no)
	return out


# --- words out of the talks ------------------------------------------------------------------------------------------------------------------------

## Moves plain words out of talks.txt into the language file and leaves a name there: dorrit_first.1. -> how many. Order and notes of the file stay.
## Behind each name it writes the words as a note, # "Good morning.", so the talk can still be read; the note is written afresh each time.
static func pull(folder: String, language: String = "") -> int:
	var path := folder.path_join("talks.txt")
	var file := folder.path_join("words%s.json" % ("" if language == "" else "_" + language))
	var told: Array[String] = []
	var words := TalReader.json(file, told) if FileAccess.file_exists(file) else {}
	if not told.is_empty():
		return -1
	var known := TalWords.flat(words)
	var lines := FileAccess.get_file_as_string(path).split("\n")
	var before := "\n".join(lines)
	var talk_ := ""
	var moved := 0
	for i in lines.size():
		var plain := TalScript._without_note(lines[i])
		var body := plain.strip_edges()
		if body.begins_with("=="):
			talk_ = body.trim_prefix("==").trim_suffix("==").strip_edges().replace(" ", "_")
		var text := "" if body.begins_with("==") else _text_in(body)
		if text == "" or talk_ == "":
			continue
		var note := lines[i].substr(plain.length()).strip_edges()
		if not TalTalk._is_id(text):
			var id := _free_name(talk_, known)
			known[id] = text
			words[id] = text
			var at := plain.find(text, 0 if body.begins_with(">") else plain.find(":"))
			plain = plain.left(at) + id + plain.substr(at + text.length())
			text = id
			moved += 1
		if note == "" or note.begins_with("# \""):
			note = "# \"%s\"" % str(known.get(text, "?")).replace("\n", " ")
		lines[i] = plain.rstrip(" \t") + "    " + note
	if moved > 0:
		FileAccess.open(file, FileAccess.WRITE).store_string(JSON.stringify(words, "\t", false) + "\n")
	if "\n".join(lines) != before:
		FileAccess.open(path, FileAccess.WRITE).store_string("\n".join(lines))
	return moved


static func _free_name(talk_: String, known: Dictionary) -> String:
	var n := 1
	while known.has("%s.%d" % [talk_, n]):
		n += 1
	return "%s.%d" % [talk_, n]


## The words of a line that a player reads, or "".
static func _text_in(body: String) -> String:
	if body.begins_with("*") or body.begins_with("->") or body.begins_with("if ") or body == "else" or body.begins_with("else "):
		return ""
	if body.begins_with(">"):
		var text := body.trim_prefix(">").strip_edges()
		if text.begins_with("[") and "]" in text:
			text = text.substr(text.find("]") + 1)
		return text.get_slice("->", 0).strip_edges()
	return body.substr(body.find(":") + 1).strip_edges() if ":" in body else ""
