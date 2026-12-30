class_name TalTalk
extends RefCounted
## Plays one talk, step by step, without a screen. The box on the screen (TalTalkBox), a test or a bot asks for the next thing.
##   var talk := TalTalk.new(tale, "dorrit_first")
##   var now := talk.next()     {"say": words, "who": "dorrit", "mood": "calm"}  or  {"choose": [words, ...]}  or  {} when it is over
##   talk.answer(1)             after a choose: the second answer, then next() again

const MOST: int = 400                   # lines without a pause: then it goes round in a circle
const ROUNDS: int = 3                   # times into the same talk without an answer in between: the same

var id: String
var over: bool = false
var _g: TalGame
var _stack: Array = []                  # [[lines, index], ...]
var _open: Array = []                   # answers that are offered now
var _gone: Array[String] = []           # talks it went through
var _since: Dictionary = {}             # talk -> times, since the last answer


func _init(tale: TalGame, talk: String) -> void:
	_g = tale
	id = talk
	_into(talk)


func _into(talk: String) -> void:
	_stack = []
	_since[talk] = _since.get(talk, 0) + 1
	if _since[talk] > ROUNDS:
		push_warning("TalTalk: \"%s\" goes round in a circle" % talk)
	elif _g.book.talks.talks.has(talk):
		_stack = [[_g.book.talks.talks[talk], 0]]
		_gone.append(talk)
	elif talk != TalScript.END:
		push_warning("TalTalk: there is no talk \"%s\"" % talk)


func next() -> Dictionary:
	if not _open.is_empty():
		return {"choose": _open.map(func(a: Dictionary) -> String: return _g.book.t(a.text) if _is_id(a.text) else a.text)}
	for i in MOST:
		if _stack.is_empty():
			return _end()
		var top: Array = _stack[-1]
		if top[1] >= top[0].size():
			_stack.pop_back()
			continue
		var line: Dictionary = top[0][top[1]]
		top[1] += 1
		match line.k:
			"say":
				var said := {"say": _g.book.t(line.text) if _is_id(line.text) else line.text, "who": line.who, "mood": line.mood}
				_g.keep_said(said)
				return said
			"do": TalDo.run(line.order, _g)
			"if": _stack.append([line.lines if TalAsk.yes(line.ask, _g) else line.other, 0])
			"go": _into(line.to)
			"choose":
				_open = line.of.filter(func(a: Dictionary) -> bool: return TalAsk.yes(a.ask, _g))
				if not _open.is_empty():
					return next()
	push_warning("TalTalk: \"%s\" goes round in a circle" % id)
	_stack = []
	return _end()


func _end() -> Dictionary:
	if not over:
		over = true
		for t in _gone:
			_g.hear(t)
	return {}


func answer(n: int) -> void:
	if n < 0 or n >= _open.size():
		return
	var a: Dictionary = _open[n]
	_g.keep_said({"say": _g.book.t(a.text) if _is_id(a.text) else a.text, "who": _g.book.book.hero, "mood": "calm", "chosen": true})
	_open = []
	_since.clear()
	_stack.append([a.lines, 0])


## Runs on to the next choice or to the end; all orders on the way are done.
func skip() -> Dictionary:
	var now := next()
	while now.has("say"):
		now = next()
	return now


## A name of the language file is one word with single points in it: dorrit_first.1; everything else ("Well...no", "Hm...?", "3.50") is said as it stands.
static func _is_id(text: String) -> bool:
	var parts := text.split(".")
	return parts.size() > 1 and not " " in text and not "" in parts and not parts[0].is_valid_int() and not text.right(1) in "?!"
