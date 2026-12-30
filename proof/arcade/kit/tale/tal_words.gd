class_name TalWords
extends RefCounted
## All words a player reads, in one file for each language: words.json (and words_de.json ...). The screens of the kit bring their own usual words.
##   words.t("item.bread")      "Bread"            words.t("toast.level", {"n": 3})      "Level {n}"  ->  "Level 3"
## A word that is missing shows its own name, so nothing is ever empty, and stays in `missed`.

const OWN: String = "res://kit/tale/data/words.json"      # the words of the screens; a game writes over what it likes

var all: Dictionary = {}
var own: Dictionary = {}
var missed: Dictionary = {}
var file: String = ""


static func open(folder: String, language: String, told: Array[String]) -> TalWords:
	var w := TalWords.new()
	w.own = flat(TalReader.json(OWN, told))
	w.file = folder.path_join("words%s.json" % ("" if language == "" else "_" + language))
	if FileAccess.file_exists(w.file):
		w.all = flat(TalReader.json(w.file, told))
	else:
		told.append("%s: this file is missing, it holds all words of the game" % w.file.get_file())
	return w


## {"item": {"bread": "Bread"}} is the same as {"item.bread": "Bread"}. "" as a name is the thing itself.
static func flat(d: Dictionary, before: String = "") -> Dictionary:
	var out := {}
	for k: String in d:
		var id := before if k == "" else k if before == "" else before + "." + k
		if d[k] is Dictionary:
			out.merge(flat(d[k], id), true)
		else:
			out[id] = str(d[k])
	return out


func has(id: String) -> bool:
	return all.has(id) or own.has(id)


func t(id: String, how: Dictionary = {}) -> String:
	if not has(id):
		missed[id] = true
		return id
	var text: String = all.get(id, own.get(id, id))
	return text if how.is_empty() else text.format(how)


## The word, or "" when it may be missing.
func maybe(id: String) -> String:
	return all.get(id, own.get(id, ""))
