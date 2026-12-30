extends TestKit
## PicPack: a pack becomes a body for all moves; and whatever is wrong with it is said in one clear line.


func run() -> void:
	var pack := PicPack.open(PicPaper.make("user://paper/sorrel"))
	check(pack.is_whole() and pack.problems.is_empty(), "a good pack has no problems %s" % [pack.problems])
	var body := pack.body(300.0)
	near(body.tall(), 300.0, 0.5, "he is as tall as asked")
	near(float(body.bones.thigh) / float(body.bones.shin), 18.0 / 17.0, 0.01, "and keeps his proportions")
	near(body.bones.ankle, PicPaper.BONES.ankle * 300.0 / 71.8, 1.0, "the ankle is as high above the ground as the picture of the foot says")
	check(body.data.cloth.keys() == ["scarf", "hair"] and body.data.cloth.hair.on == "head", "scarf and hair hang on him")
	var bad: Array[String] = []
	for clip: String in DrwMoves.ALL:
		var take := DrwTake.of(body, DrwMoves.move(clip))
		if take.stances.size() != take.move.length or take.stances.any(func(s: Dictionary) -> bool: return not (s.tip as Vector2).is_finite() or not (s.cloth.scarf[-1] as Vector2).is_finite()):
			bad.append(clip)
	check(DrwMoves.ALL.size() >= 25 and bad.is_empty(), "all %d moves of the library fit him %s" % [DrwMoves.ALL.size(), bad])

	_says("user://paper/nobody", "is not there", "no folder")
	_says(PicPaper.make("user://paper/two", {"change": {"version": 2}}), "version 2", "a pack of version 2 is refused, not guessed")
	_says(PicPaper.make("user://paper/other", {"change": {"kind": "atlas"}}), "not a picture pack", "another kind of file")
	_says(PicPaper.make("user://paper/lame", {"without": ["shin", "hand"]}), "lacks the pieces hand, shin", "missing pieces are named")
	var told := PicPack.open(PicPaper.make("user://paper/rim", {"change": {"problems": ["head: a pink rim, ask for a flat background"]}}))
	check(told.is_whole() and "pink rim" in told.problems[0], "what python found is told, but he can be shown: %s" % told.problems[0])
	_names()
	var fists := PicPack.open(PicPaper.make("user://paper/fists", {"without": ["weapon", "scarf", "hair"]}))
	var s := DrwTake.of(fists.body(300.0), DrwMoves.move("sword_1")).stances[3]
	check(fists.is_whole() and s.tip.distance_to(s.hand_n) < 30.0, "without a weapon he strikes with his fist")


## A cloth nobody knows is shown and told in one line; the words of the maker of pictures are all known here.
func _names() -> void:
	var odd := PicPack.open(PicPaper.make("user://paper/odd", {"add": {"apron": {}, "scarf_f": {}, "beard": {"on": "head", "hangs": "head", "at": [4, -3]}}}))
	check(odd.is_whole() and odd.problems.is_empty(), "a cloth with a new name is no fault %s" % [odd.problems])
	check(odd.notes.size() == 1 and "\"apron\"" in odd.notes[0] and "\"over\": \"trunk\"" in odd.notes[0] and "\n" not in odd.notes[0], "but it is told, with what to write: %s" % [odd.notes])
	var body := odd.body(300.0)
	check(body.data.cloth.has("beard") and body.data.cloth.beard.on == "head" and body.data.cloth.beard.stiff > 0.2, "a beard hangs from his chin, and it is short and stiff")
	check(PicPack.open(PicPaper.make("user://paper/apron", {"add": {"apron": {"over": "trunk"}}})).notes.is_empty(), "who says where it lies is not told again")


func _says(folder: String, words: String, what: String) -> void:
	var pack := PicPack.open(folder)
	check(not pack.is_whole() and pack.problems.size() == 1 and words in pack.problems[0], "%s: %s" % [what, pack.problems])
