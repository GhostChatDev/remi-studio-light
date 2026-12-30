class_name TalForm
extends RefCounted
## The one table of all words in the data files of an adventure: what each takes, its usual value and what it means.
##   TalForm.PARTS.item.price                    ["whole", 0, "what it costs in a shop, in coins"]
##   godot --headless -s kit/tale/tools/tale.gd -- words=1        prints it for people
## Kinds: whole, number, text, yes, colour, any, pair (two numbers), ask (a condition, TalAsk), does (a list of orders, TalDo), a name (item, foe, room,
## person, quest, talk, skill, area, slot, pattern, shop, letter), "list X", "count X" (name to number), "row X", "rows X" (a list), "table X" (name to row).

const FILES: Dictionary = {
	"book": "row book", "items": "row items", "people": "row people", "quests": "row quests", "foes": "row foes", "shops": "row shops", "levels": "row levels",
	"world": "row world", "remarks": "row remarks"}

const PARTS: Dictionary = {
	"book": {
		"name": ["text", "adventure", "a short name without spaces, for the saved games"],
		"version": ["whole", 1, "goes up when names in the data change after people have saved games; see moved"],
		"moved": ["any", {}, "what is called otherwise since a version: {\"2\": {\"item\": {\"old\": \"new\"}}}, also quest, room, flag, skill, pattern, letter"],
		"language": ["text", "", "\"\" is words.json, \"de\" is words_de.json"],
		"hero": ["person", "", "who the player is, for the portrait; one of people.json"],
		"companion": ["person", "", "who makes the remarks on the way"],
		"skills": ["list text", [], "names of what one can learn and what a door may ask for"],
		"day_minutes": ["number", 16.0, "so many real minutes make a day; 0: the time stands still"],
		"start": ["row start", {}, "how a new game begins"]},
	"start": {
		"room": ["room", "", "the first room"],
		"letter": ["letter", "P", "where in it, a letter of its map"],
		"coins": ["whole", 0, "money in the bag"],
		"time": ["text", "morning", "morning, day, evening or night"],
		"items": ["count item", {}, "what is in the bag"],
		"wears": ["list item", [], "gear that is worn"],
		"does": ["does", [], "orders at the very beginning, for example \"start first_quest\""]},
	"items": {
		"slots": ["list text", ["blade", "coat", "charm"], "where gear is worn"],
		"items": ["table item", {}, "every thing there is"],
		"patterns": ["table pattern", {}, "what can be made of what"]},
	"item": {
		"kind": ["text", "thing", "material, food, gear, key or thing (things are for quests and can't be sold)"],
		"price": ["whole", 0, "what it costs in a shop, in coins; one gets a part of it (shops: pays)"],
		"slot": ["slot", "", "gear: where it is worn"],
		"health": ["whole", 0, "gear: points it adds"],
		"attack": ["whole", 0, "gear: points it adds"],
		"defence": ["whole", 0, "gear: points it adds"],
		"companion": ["whole", 0, "gear: points it adds"],
		"heals": ["whole", 0, "food: health it gives back"],
		"shape": ["text", "", "its small picture until one is painted: blade, coat, ring, leaf, bread, cup, scale, metal, wood, cloth, key, shell, stone, paper"],
		"colour": ["colour", "#c9a35c", "of that picture"],
		"picture": ["text", "", "a painted picture instead: a full name, res://..."]},
	"pattern": {
		"makes": ["item", "", "what one gets"],
		"n": ["whole", 1, "how many of it"],
		"of": ["count item", {}, "the materials"],
		"coins": ["whole", 0, "what the maker takes"],
		"at": ["person", "", "who can make it; \"\": anybody who crafts"]},
	"people": {"people": ["table person", {}, "everybody who can say something"]},
	"person": {
		"look": ["row look", {}, "the drawn portrait and the gray body, until there are painted ones"],
		"faces": ["any", {}, "painted portraits by mood: {\"calm\": \"res://...\", \"glad\": ...}"],
		"voice": ["number", 1.0, "how high the letters sound: 0.6 deep, 1 usual, 1.6 high"],
		"places": ["rows place", [], "where one is, the first line whose \"when\" is true; nowhere if none is"],
		"talks": ["rows line", [], "what one says, the first line whose \"when\" is true"]},
	"look": {
		"skin": ["colour", "#d9a77c", ""], "hair": ["colour", "#4a3527", ""], "coat": ["colour", "#7b8a5a", ""],
		"style": ["text", "short", "hair: short, long, bun, bald, hood, curls, cap"],
		"beard": ["yes", false, ""], "old": ["yes", false, "lines and a bent back"],
		"tall": ["number", 0.95, "height beside the hero"], "wide": ["number", 1.0, "how broad"],
		"kind": ["text", "person", "person, moth (a small light with wings) or beast"]},
	"place": {
		"when": ["ask", "", "a condition; \"\": always"],
		"room": ["room", "", "in which room"],
		"letter": ["letter", "", "at which letter of its map"]},
	"line": {
		"when": ["ask", "", "a condition; \"\": always"],
		"talk": ["talk", "", "the talk, a == name in talks.txt"],
		"once": ["yes", false, "said a single time, then the next line counts"]},
	"quests": {"quests": ["table quest", {}, "every job"]},
	"quest": {
		"kind": ["text", "side", "main or side"],
		"giver": ["person", "", "who gives it, for the sign over the head and the map"],
		"needs": ["ask", "", "no sign over the giver and no mark on the map before this is true. The order \"start\" does not ask: put the same words before the talk (when)"],
		"steps": ["rows step", [], "one after the other"],
		"gives": ["row gives", {}, "at the end"],
		"surprise": ["row surprise", {}, "one small thing nobody expects"],
		"then": ["quest", "", "begins by itself right after"]},
	"step": {
		"aims": ["rows aim", [], "all of them have to be done, in any order"],
		"does": ["does", [], "orders when this step is done"]},
	"aim": {
		"do": ["text", "", "hunt, find, bring, talk, reach, clear or craft"],
		"what": ["any", "", "a foe (hunt), an item (find, bring, craft), a person (talk), a room (reach, clear)"],
		"n": ["whole", 1, "how many"],
		"to": ["person", "", "bring: to whom"]},
	"gives": {
		"xp": ["whole", 0, ""], "coins": ["whole", 0, ""], "items": ["count item", {}, ""], "patterns": ["list pattern", [], ""],
		"skills": ["list skill", [], ""], "does": ["does", [], "more orders"]},
	"surprise": {
		"after": ["whole", 1, "after which step, counted from 1"],
		"talk": ["talk", "", "a talk that begins by itself"],
		"does": ["does", [], "orders, for example \"give old_coin\""]},
	"foes": {"foes": ["table foe", {}, "what beating them gives"]},
	"foe": {
		"fights_as": ["text", "", "its name in the fighting (foes.json of the kit combo)"],
		"over": ["any", {}, "numbers that are other than there: {\"health\": 40}"],
		"xp": ["whole", 5, "points of experience"],
		"coins": ["pair", [0, 0], "between so many and so many"],
		"drops": ["rows drop", [], "what it may leave behind"]},
	"drop": {
		"item": ["item", "", ""],
		"chance": ["number", 0.15, "0 to 1"],
		"n": ["whole", 1, "how many at once"],
		"sure_after": ["whole", 0, "so many without luck, then it comes for sure; 0: twice the usual wait"]},
	"shops": {"shops": ["table shop", {}, "whoever sells"]},
	"shop": {
		"keeper": ["person", "", "whose face is seen"],
		"sells": ["count item", {}, "always there: item and how many a day"],
		"pays": ["number", 0.4, "part of the price one gets for one's own things"],
		"fills": ["whole", 3, "sell a material here for the first time and from then on so many of it are there each day; 0: never"],
		"asks": ["number", 2.0, "times the price for such a material"]},
	"levels": {
		"first": ["whole", 60, "experience from level 1 to 2"],
		"grows": ["number", 1.3, "each level takes so many times more"],
		"most": ["whole", 30, "the last level"],
		"points": ["whole", 1, "points to give away for each level"],
		"stats": ["row stats", {}, "where points can go"]},
	"stats": {
		"health": ["row stat", {"start": 100, "point": 10}, "how much she can take"],
		"attack": ["row stat", {"start": 10, "point": 1}, "10 is as strong as the list of moves says, 11 a tenth more"],
		"defence": ["row stat", {"start": 0, "point": 1}, "so much less from every blow; a third of it always gets through"],
		"companion": ["row stat", {"start": 10, "point": 1}, "the same for the sparks, 10 is usual"]},
	"stat": {"start": ["whole", 0, "at level 1"], "point": ["whole", 1, "what one point adds"]},
	"world": {"areas": ["table area", {}, "parts of the world"], "rooms": ["table room", {}, "every room"]},
	"area": {
		"order": ["whole", 1, "when one comes there, for the count of money and level"],
		"level": ["whole", 1, "the level one should have at its end"],
		"rounds": ["number", 1.5, "how often one walks through it, for that count"],
		"colour": ["colour", "#7f9a6a", "on the map"]},
	"room": {
		"area": ["area", "", ""],
		"at": ["pair", [0, 0], "its place on the map, in fields"],
		"size": ["pair", [1, 1], "its size there, in fields"],
		"map": ["list text", [], "lines of the action kit (ActMap): # solid, - one-way, . air, letters: places. No lines: the game builds it"],
		"doors": ["table door", {}, "letter to door"],
		"chests": ["table chest", {}, "letter to chest"],
		"finds": ["table find", {}, "letter to a thing that lies there"],
		"stones": ["list letter", [], "letters where one saves and travels"],
		"foes": ["table group", {}, "letter to a group of foes"]},
	"door": {
		"to": ["room", "", "where it leads"],
		"letter": ["letter", "", "and to which letter there"],
		"needs": ["ask", "", "shut until this is true, for example \"knows glide\" or \"has gate_key\""],
		"takes": ["item", "", "a key that is used up"],
		"secret": ["yes", false, "counts as a secret, the map shows it only when it was used"]},
	"chest": {
		"items": ["count item", {}, ""], "coins": ["whole", 0, ""], "patterns": ["list pattern", [], ""],
		"key": ["item", "", "a key that is used up"],
		"lock": ["whole", 0, "0: open; 1 to 5: so many pins in the small game of the lock"],
		"when": ["ask", "", "it is there only then"],
		"does": ["does", [], "orders when it opens"],
		"secret": ["yes", false, "counts as a secret"]},
	"find": {
		"item": ["item", "", ""], "n": ["whole", 1, ""], "coins": ["whole", 0, ""], "when": ["ask", "", "it is there only then"],
		"again": ["yes", false, "grows again every day"], "does": ["does", [], "orders when it is taken"], "secret": ["yes", false, "counts as a secret"]},
	"group": {
		"who": ["list foe", [], "all that come together"],
		"turns": ["whole", 2, "how many may strike at once"],
		"when": ["ask", "", "only then"],
		"once": ["yes", false, "beaten once they never come back"]},
	"remarks": {"remarks": ["rows remark", [], "what the companion says on the way, never over a fight"]},
	"remark": {
		"talk": ["talk", "", ""], "when": ["ask", "", "the moment it fits"], "room": ["room", "", "only there; \"\": anywhere"],
		"again": ["number", 0.0, "minutes until it may come again; 0: once"]},
}
const AIMS: Dictionary = {"hunt": "foe", "find": "item", "bring": "item", "talk": "person", "reach": "room", "clear": "room", "craft": "item"}
const KINDS: Array[String] = ["material", "food", "gear", "key", "thing"]
const STATS: Array[String] = ["health", "attack", "defence", "companion"]
const TIMES: Array[String] = ["morning", "day", "evening", "night"]
## Words that may only be one of these.
const ONLY: Dictionary = {"item.kind": KINDS, "aim.do": ["hunt", "find", "bring", "talk", "reach", "clear", "craft"], "quest.kind": ["main", "side"], "start.time": TIMES,
	"look.style": ["short", "long", "bun", "bald", "hood", "curls", "cap"], "look.kind": ["person", "moth", "beast"]}


## The usual row of a part, whole and fresh.
static func usual(part: String) -> Dictionary:
	var out := {}
	for word: String in PARTS[part]:
		var spec: Array = PARTS[part][word]
		out[word] = usual(spec[0].trim_prefix("row ")).merged(spec[1], true) if (spec[0] as String).begins_with("row ") else (spec[1].duplicate(true) if spec[1] is Dictionary or spec[1] is Array else spec[1])
	return out


## The nearest name, for "do you mean"; "" if none is near.
static func nearest(word: String, names: Array) -> String:
	var best := ""
	var most := 0.39
	for n: Variant in names:
		var like := word.to_lower().similarity(str(n).to_lower())
		if like > most:
			most = like
			best = str(n)
	return best


static func mean(word: String, names: Array) -> String:
	var near_ := nearest(word, names)
	return "" if near_ == "" else " Do you mean \"%s\"?" % near_
