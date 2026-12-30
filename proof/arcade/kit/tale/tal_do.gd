class_name TalDo
extends RefCounted
## Orders in plain words, the same in talks ("* give bread 2"), quests, chests and doors ("does": ["give bread 2"]).
##   TalDo.run("give bread 2", tale)               TalDo.problems("giv bread", book) -> what is wrong, in plain sentences

## word -> [kinds of what follows (? may be left out), what it does]
const WORDS: Dictionary = {
	"start": [["quest"], "begins a quest"],
	"give": [["item", "n?"], "into the bag"],
	"take": [["item", "n?"], "out of the bag"],
	"coins": [["n"], "money, -5 takes some away"],
	"xp": [["n"], "experience"],
	"set": [["any"], "the story remembers this word; ask for it with \"flag\""],
	"clear": [["any"], "and forgets it"],
	"learn": [["skill"], "she can do it from now on"],
	"pattern": [["pattern"], "she knows how it is made"],
	"heal": [["n?"], "so much health; no number: all of it"],
	"rest": [["time?"], "sleeps until morning, or until that time, and is healed"],
	"open": [["door"], "a door that needs no key any more: street.G"],
	"shop": [["shop"], "opens the shop after these words"],
	"craft": [["person?"], "opens the crafting after these words"],
	"talk": [["talk"], "another talk right after this"],
	"go": [["room", "letter"], "takes her to a place"],
	"sound": [["any"], "a sound of the kit sound"],
	"tell": [["any"], "a word for the game itself (the signal asks)"]}
const LATER: Array[String] = ["shop", "craft", "talk", "go", "tell"]        # the game or a screen does them: signal TalGame.asks


static func words_of(order: String) -> PackedStringArray:
	return order.strip_edges().split(" ", false)


static func run(order: String, g: TalGame) -> void:
	var w := words_of(order)
	if w.is_empty() or not WORDS.has(w[0]) or w.size() - 1 < (WORDS[w[0]][0] as Array).filter(func(k: String) -> bool: return not k.ends_with("?")).size():
		push_warning("TalDo: nobody can do \"%s\"" % order)
		return
	var a := w[1] if w.size() > 1 else ""
	var n := int(w[2]) if w.size() > 2 else 1
	match w[0]:
		"start": g.quests.start(a)
		"give": g.bag.add(a, n)
		"take": g.bag.take(a, n)
		"coins": g.bag.pay_in(int(a))
		"xp": g.levels.add(int(a))
		"set": g.set_flag(a, true)
		"clear": g.set_flag(a, false)
		"learn": g.learn(a)
		"pattern": g.learn_pattern(a)
		"heal": g.heal(int(a) if a != "" else 999999)
		"rest": g.rest(a if a != "" else "morning")
		"open": g.map.unlock(a)
		"sound": SndBox.play(a)
		_: g.ask_for(w[0], " ".join(w.slice(1)))


static func problems(order: String, book: TalBook) -> Array[String]:
	var w := words_of(order)
	if w.is_empty():
		return ["an order without words"]
	if not WORDS.has(w[0]):
		return ["nobody knows the order \"%s\".%s" % [w[0], TalForm.mean(w[0], WORDS.keys())]]
	return TalAsk.args(w[0], Array(w.slice(1)), WORDS[w[0]][0], book, WORDS[w[0]][1])
