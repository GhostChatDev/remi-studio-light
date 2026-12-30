class_name TalReader
extends RefCounted
## Reads the data files of an adventure and makes them safe: a slip of the pen gets the usual value and is told in a plain sentence.
##   var told: Array[String] = []; var row := TalReader.file("res://game/data/items.json", "items", told)
## Only the form is looked at here (TalForm). Whether a name exists: TalNames. Whether a quest can be finished: TalReach.


static func file(path: String, part: String, told: Array[String], needed: bool = false) -> Dictionary:
	var short := path.get_file()
	if not FileAccess.file_exists(path):
		if needed:
			told.append("%s: this file is missing" % short)
		return row({}, part, short, told)
	return row(json(path, told), part, short, told)


static func json(path: String, told: Array[String]) -> Dictionary:
	var reader := JSON.new()
	if reader.parse(FileAccess.get_file_as_string(path)) != OK:
		told.append("%s, line %d: this is no JSON (%s). Often a comma or a quotation mark is missing right before" % [path.get_file(), reader.get_error_line() + 1, reader.get_error_message()])
		return {}
	if not reader.data is Dictionary:
		told.append("%s: it has to begin with { and end with }" % path.get_file())
		return {}
	return reader.data


## One row with all its words. "say" and words that begin with "_" are notes of the author.
static func row(given: Variant, part: String, at: String, told: Array[String], usual_: Dictionary = {}) -> Dictionary:
	var out := TalForm.usual(part).merged(usual_, true)
	if not given is Dictionary:
		told.append("%s: here should stand { ... } with the words %s" % [at, ", ".join(TalForm.PARTS[part].keys())])
		return out
	for word: String in given:
		if word in ["say", "format"] or word.begins_with("_"):
			continue
		if not TalForm.PARTS[part].has(word):
			told.append("%s: nobody knows the word \"%s\".%s" % [at, word, TalForm.mean(word, TalForm.PARTS[part].keys())])
			continue
		out[word] = value(given[word], TalForm.PARTS[part][word][0], out[word], "%s, %s" % [at, word], told)
		var only: Array = TalForm.ONLY.get(part + "." + word, [])
		if not only.is_empty() and not out[word] in only:
			told.append("%s, %s: \"%s\" is none of %s.%s" % [at, word, out[word], ", ".join(only), TalForm.mean(str(out[word]), only)])
			out[word] = TalForm.usual(part)[word] if TalForm.usual(part)[word] in only else only[0]
	return out


## One value of a kind, or the usual one and a sentence.
static func value(v: Variant, kind: String, usual_: Variant, at: String, told: Array[String]) -> Variant:
	var head := kind.get_slice(" ", 0)
	var rest := kind.substr(head.length() + 1)
	match head:
		"any":
			return whole(v)
		"whole", "number":
			if v is float or v is int:
				if head == "whole" and roundi(v) != v:
					told.append("%s: a whole number, please, not %s" % [at, v])
				return roundi(v) if head == "whole" else float(v)
		"yes":
			if v is bool:
				return v
		"pair":
			if v is Array and v.size() == 2 and v.all(_is_number):
				return v.map(func(x: float) -> int: return roundi(x))
		"row":
			return row(v, rest, at, told, usual_ if usual_ is Dictionary else {})
		"rows":
			if v is Array:
				var rows := []
				for i in v.size():
					rows.append(row(v[i], rest, "%s %d" % [at, i + 1], told))
				return rows
		"table":
			if v is Dictionary:
				var table := {}
				for id: String in v:
					table[id] = row(v[id], rest, "%s \"%s\"" % [at, id], told)
				return table
		"list", "does":
			if v is Array and v.all(func(x: Variant) -> bool: return x is String):
				return v
		"count":
			if v is Dictionary and v.values().all(_is_number):
				return whole(v)
		"colour":
			if v is String and Color.html_is_valid(v):
				return v
		_:
			if v is String:
				return v
	told.append("%s: %s is needed here, not %s" % [at, NEEDS.get(head, "a text"), JSON.stringify(v).left(40)])
	return usual_


static func _is_number(x: Variant) -> bool:
	return x is float or x is int


const NEEDS: Dictionary = {"whole": "a whole number", "number": "a number", "yes": "true or false", "pair": "[number, number]", "rows": "a list [ {...}, {...} ]", "table": "{ \"name\": {...} }",
	"list": "a list of texts [\"a\", \"b\"]", "does": "a list of orders [\"give bread 2\"]", "count": "{ \"name\": number }", "colour": "a colour like \"#8d93a6\""}


## JSON knows only numbers with a point; 3.0 is 3 again, all the way down.
static func whole(v: Variant) -> Variant:
	if v is float and v == roundf(v) and absf(v) < 9.0e15:
		return int(v)
	if v is Array:
		return v.map(whole)
	if v is Dictionary:
		var out := {}
		for k: Variant in v:
			out[k] = whole(v[k])
		return out
	return v
