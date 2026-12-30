class_name TalAsk
extends RefCounted
## Conditions in plain words, the same in talks, people, doors and quests:   "quest nets on and not has rope"
##   TalAsk.yes("has rope 2 and time evening", tale) -> bool           "" is always true
##   TalAsk.problems("qest nets on", book) -> Array[String]            what is wrong with it, in plain sentences
## Parts are joined by "and"; "not" before a part turns it round. "or": write two lines, the first that is true counts.

## word -> [kinds of what follows (? may be left out), what it means]
const WORDS: Dictionary = {
	"quest": [["quest", "state"], "quest nets new, on, done or at 2 (the second step)"],
	"has": [["item", "n?"], "so many are in the bag, 1 if no number stands there"],
	"wears": [["item"], "this gear is worn"],
	"coins": [["n"], "at least so much money"],
	"level": [["n"], "at least this level"],
	"time": [["time"], "morning, day, evening or night"],
	"knows": [["skill"], "she has learnt it"],
	"pattern": [["pattern"], "she knows how it is made"],
	"heard": [["talk"], "this talk was heard to its end"],
	"seen": [["room"], "she was in that room"],
	"open": [["chest"], "that chest was opened, that thing taken: reeds.C"],
	"beaten": [["foe", "n?"], "so many of them, in the whole game"],
	"cleared": [["room"], "all foes there were beaten once"],
	"made": [["item"], "it was crafted"],
	"flag": [["any"], "something the story remembers, see the order \"set\""]}

static var _read: Dictionary = {}


## "not has rope 2" -> [{"not": true, "word": "has", "args": ["rope", "2"]}]
static func parts(text: String) -> Array:
	if not _read.has(text):
		var out := []
		for part in text.split(" and ", false):
			var words := part.strip_edges().split(" ", false)
			var turned := not words.is_empty() and words[0] == "not"
			if turned:
				words.remove_at(0)
			if not words.is_empty():
				out.append({"not": turned, "word": words[0], "args": Array(words.slice(1))})
		_read[text] = out
	return _read[text]


static func yes(text: String, tale: TalGame) -> bool:
	return parts(text).all(func(p: Dictionary) -> bool: return _one(p.word, p.args, tale) != p.not)


static func _one(word: String, a: Array, g: TalGame) -> bool:
	var first: String = a[0] if not a.is_empty() else ""
	var n := maxi(int(a[1]) if a.size() > 1 else 1, 1)
	match word:
		"quest": return g.quests.is_in(first, " ".join(a.slice(1)))
		"has": return g.bag.count(first) >= n
		"wears": return first in g.now.wears.values()
		"coins": return g.now.coins >= int(first)
		"level": return g.now.level >= int(first)
		"time": return g.time() == first
		"knows": return first in g.now.skills
		"pattern": return first in g.now.patterns
		"heard": return g.now.heard.has(first)
		"seen": return g.now.seen.has(first)
		"open": return g.now.opened.has(first)
		"beaten": return g.now.beaten.get(first, 0) >= n
		"cleared": return first in g.now.cleared
		"made": return g.now.made.has(first)
		"flag": return first in g.now.flags
	return false


static func problems(text: String, book: TalBook) -> Array[String]:
	var out: Array[String] = []
	if " or " in text:
		out.append("\"or\" can't be used in \"%s\": write two lines instead, the first that is true counts" % text)
	for p: Dictionary in parts(text):
		if not WORDS.has(p.word):
			out.append("nobody knows the condition \"%s\".%s" % [p.word, TalForm.mean(p.word, WORDS.keys())])
			continue
		out.append_array(args(p.word, p.args, WORDS[p.word][0], book, WORDS[p.word][1]))
	return out


## Do these words fit the kinds that are asked for?
static func args(word: String, given: Array, kinds: Array, book: TalBook, means: String) -> Array[String]:
	var out: Array[String] = []
	var least := kinds.filter(func(k: String) -> bool: return not k.ends_with("?")).size()
	if given.size() < least:
		return ["\"%s\" needs more words: %s" % [word, means]]
	if given.size() > kinds.size() and not "state" in kinds:
		out.append("\"%s %s\": too many words. It is: %s" % [word, " ".join(given), means])
	for i in mini(kinds.size(), given.size()):
		match (kinds[i] as String).trim_suffix("?"):
			"any": pass
			"n":
				if not (given[i] as String).is_valid_int():
					out.append("\"%s %s\": \"%s\" should be a whole number" % [word, " ".join(given), given[i]])
			"state": out.append_array(_state(given, book))
			"letter": pass
			var kind:
				var no := book.unknown(kind, given[i])
				if no != "":
					out.append(no)
	return out


static func _state(given: Array, book: TalBook) -> Array[String]:
	if given[1] in ["new", "on", "done"] and given.size() == 2:
		return []
	if given[1] == "at" and given.size() == 3 and (given[2] as String).is_valid_int():
		var steps: int = book.quests[given[0]].steps.size() if book.quests.has(given[0]) else 99
		return [] if int(given[2]) >= 1 and int(given[2]) <= steps else ["quest %s has only %d steps, there is no step %s" % [given[0], steps, given[2]]]
	return ["\"quest %s\" needs one of: new, on, done, at 2" % " ".join(given)]
