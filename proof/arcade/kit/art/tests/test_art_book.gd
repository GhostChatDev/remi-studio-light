extends TestKit
## The texts of the arts: all of them can be read, say something for every hour, and a slip of the pen is told in a sentence and never stops a game.


func run() -> void:
	var names := ArtLook.names()
	for word: String in ["ink", "paper", "lantern", "block", "water", "gouache", "chalk"]:
		check(word in names, "there is an art \"%s\"" % word)
	var skies := {}
	for word in names:
		var b := ArtBook.open(ArtLook.file_of(word))
		check(b.told.is_empty(), "%s: nothing is wrong in its text %s" % [word, b.told])
		check(b.name != word and b.says.length() > 20, "%s has a name and a sentence about itself" % word)
		check(ResourceLoader.exists(b.craft_file()), "%s: its craft is there" % word)
		var bare := ArtBook.HOURS.filter(func(h: String) -> bool: return not b.hours.has(h) or not b.hours[h].has("key"))
		check(bare.is_empty(), "%s: every hour has its light %s" % [word, bare])
		check(absf(WldSee.bright(b.colours.letters) - WldSee.bright(b.colours.letters_edge)) > 0.5, "%s: letters can be read on their edge" % word)
		var night: Dictionary = _row(b, "night")
		var noon: Dictionary = _row(b, "forenoon")
		check(WldSee.bright(night.sky) < WldSee.bright(noon.sky) - 0.05, "%s: the night is darker than the day" % word)
		skies["%s %s" % [noon.sky, b.colours.paper]] = word
	check(skies.size() == names.size(), "no art has the colours of another one")
	_slips()
	_day()


func _row(b: ArtBook, which: String) -> Dictionary:
	return b.day(WldHours.open().rows).filter(func(r: Dictionary) -> bool: return r.name == which)[0]


func _slips() -> void:
	var b := ArtBook.of_text("craft: ink\nline_wide: thick\npaper: reddish\nletter: 223344\nwash 1\nhour noon: key=ffffff\nhour night: sky=blue\nboil: 99\ncraft: oil   # there is none")
	check(b.told.size() == 8, "eight slips, eight sentences: %d" % b.told.size())
	for i in 8:
		check(b.told[i].begins_with("line %d: " % (i + 2)), "it says in which line: %s" % b.told[i])
	check(b.numbers.line_wide == ArtBook.NUMBERS.line_wide[0] and b.colours.paper == Color(ArtBook.COLOURS.paper[0]), "the usual values stand in")
	check("Did you mean \"letters\"" in b.told[2], "it guesses what was meant: %s" % b.told[2])
	check(b.numbers.boil == ArtBook.NUMBERS.boil[2] and b.craft == "ink", "too much becomes the most there is, and the craft stays")
	check(not ArtBook.open("res://not/there.txt").told.is_empty(), "a file that is not there is told too")


func _day() -> void:
	var usual := WldHours.open().rows
	var kept: Dictionary = usual[0].duplicate()
	var b := ArtBook.of_text("hour %s: sky=102030 key_power=0.5" % usual[0].name)
	var day := b.day(usual)
	check(day.size() == usual.size() and day[0].sky == Color("102030") and day[0].key_power == 0.5, "an hour takes the colours of the art")
	check(day[0].middle == usual[0].middle and day[1] == usual[1], "what the text does not say stays")
	check(usual[0] == kept, "and the usual table is not touched")
	var known: Array = usual.map(func(r: Dictionary) -> String: return r.name)
	check(ArtBook.HOURS.all(func(h: String) -> bool: return h in known) and known.size() == ArtBook.HOURS.size(), "the hours have the names that the day of kit world has %s" % [known])
