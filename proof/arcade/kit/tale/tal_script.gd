class_name TalScript
extends RefCounted
## Talks as a readable text file, talks.txt. Read here into lists that TalTalk plays; every mistake is told with its line.
##   == dorrit_first                          a talk begins, with its name
##   dorrit worried: The nets are torn again.      who, a mood (or none), what is said: words, or a name of words.json
##   > I will look for them. -> dorrit_yes    an answer to choose, and the talk it leads to
##   > What is it worth to you?               an answer without -> has its lines below, one tab further in
##   	* coins 5                              an order (TalDo)
##   > [has rope] Here, a rope.               an answer that is only there when that is true (TalAsk)
##   if quest nets done                       lines below, one tab further in, only then;  else  is the other case
##   -> dorrit_day                            goes on in another talk;  -> end  is the end.     # after a space begins a note

const MOODS: Array[String] = ["calm", "glad", "sad", "angry", "worried", "surprised"]
const END: String = "end"

var talks: Dictionary = {}              # name -> list of lines
var at: Dictionary = {}                 # name -> number of its line in the file
var told: Array[String] = []
var file: String = "talks.txt"
var _rows: Array[Dictionary] = []       # {n, deep, text}


static func open(path: String) -> TalScript:
	if not FileAccess.file_exists(path):
		var empty := TalScript.new()
		empty.told.append("%s: this file is missing, it holds the talks" % path.get_file())
		return empty
	return read(FileAccess.get_file_as_string(path), path.get_file())


static func read(text: String, name_: String = "talks.txt") -> TalScript:
	var s := TalScript.new()
	s.file = name_
	s._split(text)
	var i := 0
	while i < s._rows.size():
		var r := s._rows[i]
		if not (r.text as String).begins_with("=="):
			s._wrong(r.n, "before the first talk stands \"%s\". A talk begins with == and its name" % (r.text as String).left(30))
			i += 1
			continue
		var id := (r.text as String).trim_prefix("==").trim_suffix("==").strip_edges()
		if id == "" or " " in id:
			s._wrong(r.n, "== needs a name of one word, for example == dorrit_first")
			id = id.replace(" ", "_")
		if s.talks.has(id):
			s._wrong(r.n, "the talk \"%s\" is already there, in line %d" % [id, s.at[id]])
		s.at[id] = r.n
		var got: Array = s._block(i + 1, 0)
		s.talks[id] = got[0]
		if (got[0] as Array).is_empty():
			s._wrong(r.n, "the talk \"%s\" has no lines" % id)
		i = got[1]
	return s


func _wrong(n: int, says: String) -> void:
	told.append("%s, line %d: %s" % [file, n, says])


func _split(text: String) -> void:
	var lines := text.replace("\r", "").split("\n")
	for i in lines.size():
		var line := _without_note(lines[i])
		if line.strip_edges() == "":
			continue
		var deep := 0.0
		for c in line:
			if c == "\t":
				deep = floorf(deep) + 1.0
			elif c == " ":
				deep += 0.25
			else:
				break
		_rows.append({"n": i + 1, "deep": roundi(deep), "text": line.strip_edges()})


## A # at the beginning or after a space begins a note.
static func _without_note(line: String) -> String:
	if line.strip_edges().begins_with("#"):
		return ""
	var at_ := line.find(" #")
	return line if at_ < 0 else line.left(at_)


## The lines from row i that stand at least so deep: [list, next row].
func _block(i: int, deep: int) -> Array:
	var out := []
	while i < _rows.size():
		var r := _rows[i]
		var text: String = r.text
		if text.begins_with("==") or r.deep < deep:
			break
		if r.deep > deep:
			_wrong(r.n, "stands too far to the right: only below an answer, \"if\" or \"else\" do lines go one tab in")
			r.deep = deep
		if text.begins_with(">"):
			i = _answer(i, deep, out)
		elif text == "else" or text.begins_with("else "):
			i = _else(i, deep, out)
		elif text.begins_with("if "):
			var got: Array = _block(i + 1, deep + 1)
			out.append({"k": "if", "ask": text.trim_prefix("if ").strip_edges(), "lines": got[0], "other": [], "n": r.n})
			if (got[0] as Array).is_empty():
				_wrong(r.n, "below \"if\" there have to be lines, one tab further in")
			i = got[1]
		else:
			_plain(r, out)
			i += 1
	return [out, i]


func _answer(i: int, deep: int, out: Array) -> int:
	var r := _rows[i]
	var text := (r.text as String).trim_prefix(">").strip_edges()
	var one := {"text": text, "ask": "", "lines": [], "n": r.n}
	if text.begins_with("["):
		if not "]" in text:
			_wrong(r.n, "the condition of this answer is not closed, a ] is missing")
		one.ask = text.get_slice("]", 0).trim_prefix("[").trim_prefix("if ").strip_edges()
		text = text.get_slice("]", 1).strip_edges() if "]" in text else text
	var goes := ""
	if "->" in text:
		goes = text.get_slice("->", 1).strip_edges()
		text = text.get_slice("->", 0).strip_edges()
	one.text = text
	if text == "":
		_wrong(r.n, "an answer without words")
	var got: Array = _block(i + 1, deep + 1)
	one.lines = got[0]
	if goes != "":
		one.lines.append({"k": "go", "to": goes, "n": r.n})
	if out.is_empty() or out[-1].k != "choose":
		out.append({"k": "choose", "of": [], "n": r.n})
	out[-1].of.append(one)
	return got[1]


func _else(i: int, deep: int, out: Array) -> int:
	var r := _rows[i]
	var got: Array = _block(i + 1, deep + 1)
	var last: Dictionary = out[-1] if not out.is_empty() else {}
	while last.get("k", "") == "if" and not (last.other as Array).is_empty() and last.other[0].get("chain", false):
		last = last.other[0]
	if last.get("k", "") != "if" or not (last.other as Array).is_empty():
		_wrong(r.n, "\"else\" without an \"if\" right before it")
		return got[1]
	var ask := (r.text as String).trim_prefix("else").strip_edges().trim_prefix("if ").strip_edges()
	last.other = got[0] if ask == "" else [{"k": "if", "ask": ask, "lines": got[0], "other": [], "chain": true, "n": r.n}]
	return got[1]


func _plain(r: Dictionary, out: Array) -> void:
	var text: String = r.text
	if text.begins_with("*"):
		out.append({"k": "do", "order": text.trim_prefix("*").strip_edges(), "n": r.n})
	elif text.begins_with("->"):
		out.append({"k": "go", "to": text.trim_prefix("->").strip_edges(), "n": r.n})
	elif ":" in text:
		var who := text.get_slice(":", 0).strip_edges().split(" ", false)
		var says := text.substr(text.find(":") + 1).strip_edges()
		if who.is_empty() or who.size() > 2:
			return _wrong(r.n, "before the : stands who speaks and, if you like, one mood: dorrit glad: Good morning.")
		if says == "":
			_wrong(r.n, "%s says nothing here" % who[0])
		var mood := who[1] if who.size() > 1 else "calm"
		if not mood in MOODS:
			_wrong(r.n, "nobody knows the mood \"%s\", only %s.%s" % [mood, ", ".join(MOODS), TalForm.mean(mood, MOODS)])
			mood = "calm"
		out.append({"k": "say", "who": who[0], "mood": mood, "text": says, "n": r.n})
	else:
		_wrong(r.n, "nobody understands \"%s\". A line is \"who: words\", \"> answer\", \"* order\", \"if ...\", \"else\" or \"-> talk\"" % text.left(40))


## Every line of a talk, also those in answers and conditions: fn.call(line). Answers come as {"k": "answer", "text", "ask", "n"}.
static func each(lines: Array, fn: Callable) -> void:
	for l: Dictionary in lines:
		fn.call(l)
		if l.k == "if":
			each(l.lines, fn)
			each(l.other, fn)
		elif l.k == "choose":
			for a: Dictionary in l.of:
				fn.call({"k": "answer", "text": a.text, "ask": a.ask, "n": a.n})
				each(a.lines, fn)


## Names in the talks that don't exist, with their lines.
func problems(book: TalBook) -> Array[String]:
	var out: Array[String] = []
	for id: String in talks:
		each(talks[id], func(l: Dictionary) -> void:
			var bad: Array[String] = []
			match l.k:
				"say": bad.append(book.unknown("person", l.who))
				"do": bad.append_array(TalDo.problems(l.order, book))
				"go": bad.append("" if l.to == END else book.unknown("talk", l.to))
				"if", "answer": bad.append_array(TalAsk.problems(l.ask, book))
			for b in bad:
				if b != "":
					out.append("%s, line %d: %s" % [file, l.n, b]))
	return out
