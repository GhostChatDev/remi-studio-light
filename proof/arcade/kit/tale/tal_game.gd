class_name TalGame
extends Node
## One adventure that is being played: the data (TalBook) and all that has happened so far (`now`, plain words and whole numbers, so it can be saved).
##   var tale := TalGame.new(TalBook.open("res://game/data")); add_child(tale); tale.begin()
##   tale.talk_to("dorrit") -> TalTalk      tale.beat("nibbler") -> {"coins", "items"}      tale.enter("reeds", "D")      tale.fight() -> numbers for the hero
##   tale.told.connect(func(what: String, how: Dictionary) -> void: ...)                    everything worth a word on the screen (TalToast does it)
## Its parts: quests, bag, levels, trade (shop and craft), people, map, slots (saved games). No screen is needed; TalScreens shows all of it.

signal told(what: String, how: Dictionary)          # item, coins, xp, level, quest_new, quest_step, quest_done, pattern, skill, secret, craft, saved ...
signal asks(what: String, id: String)               # what a screen or the game has to do: shop, craft, talk, go, tell
signal healed(amount: int)                          # give it to the hero: hero.heal(amount)
signal changed                                      # something in `now` is other than before: numbers, gear, quests
signal entered(room: String, letter: String)

const FORMAT: int = 1
const DAY: int = 1440                               # minutes
const FROM: Dictionary = {"morning": 5 * 60, "day": 11 * 60, "evening": 17 * 60, "night": 21 * 60}
const WAKES: Dictionary = {"morning": 7 * 60, "day": 12 * 60, "evening": 18 * 60, "night": 22 * 60}
const SAID_MOST: int = 80

var book: TalBook
var now: Dictionary = {}
var said: Array[Dictionary] = []                    # the last lines of talk, for the log
var quests: TalQuests
var bag: TalBag
var levels: TalLevels
var trade: TalTrade
var people: TalPeople
var map: TalMap
var slots: TalSlots
var time_runs: bool = true                          # false while a screen is open
var _dice := RandomNumberGenerator.new()


func _init(of: TalBook, seed_: int = 11) -> void:
	book = of
	_dice.seed = seed_
	quests = TalQuests.new(self)
	bag = TalBag.new(self)
	levels = TalLevels.new(self)
	trade = TalTrade.new(self)
	people = TalPeople.new(self)
	map = TalMap.new(self)
	slots = TalSlots.new(self)
	now = empty()


## What `now` holds. A name is added here and nowhere else; saved games of before get its usual value.
static func empty() -> Dictionary:
	return {"room": "", "letter": "P", "clock": 0, "day": 1, "steps": 0, "coins": 0, "health": 0, "bag": {}, "wears": {}, "level": 1, "xp": 0, "free": 0,
		"points": {}, "skills": [], "patterns": [], "flags": [], "heard": {}, "seen": {}, "opened": {}, "beaten": {}, "cleared": [], "made": {}, "found": {},
		"quests": {}, "stock": {}, "stock_day": {}, "fills": {}, "unlocked": [], "stones": [], "luck": {}, "remarks": {}, "fresh": [], "follows": "", "waits": [], "dice": ""}


## A new game.
func begin() -> void:
	now = empty()
	said.clear()
	var s: Dictionary = book.book.start
	now.clock = WAKES[s.time]
	now.coins = s.coins
	for item: String in s.items:
		bag.add(item, s.items[item], true)
	for item: String in s.wears:
		bag.add(item, 1, true)
		bag.wear(item)
	now.fresh = []
	now.health = most_health()
	enter(s.room, s.letter)
	do(s.does)
	changed.emit()


## Everything as it was saved.
func take_in(state: Dictionary) -> void:
	now = empty().merged(TalReader.whole(state), true)
	said.clear()
	if now.dice != "":
		_dice.state = (now.dice as String).to_int()
	changed.emit()


func put_away() -> Dictionary:
	now.dice = str(_dice.state)
	return now.duplicate(true)


func do(orders: Array) -> void:
	for order: String in orders:
		TalDo.run(order, self)


## Who is luckier or not decides this one, so the same game goes the same way twice.
func luck() -> float:
	return _dice.randf()


func between(a: int, b: int) -> int:
	return _dice.randi_range(mini(a, b), maxi(a, b))


# --- time ------------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	now.steps += 1
	if time_runs and book.book.day_minutes > 0.0:
		var every := maxi(roundi(book.book.day_minutes * 3600.0 / DAY), 1)
		if now.steps % every == 0:
			_minute()


func _minute() -> void:
	var before := time()
	now.clock += 1
	if now.clock >= DAY:
		now.clock = 0
	if time() != before:
		if time() == "morning":
			now.day += 1
		told.emit("time", {"time": time()})
		changed.emit()


## morning, day, evening or night.
func time() -> String:
	var out := "night"
	for part: String in FROM:
		if now.clock >= FROM[part]:
			out = part
	return out


## How dark it is, 0 to 1, for the light of the picture. The change takes two hours.
func dark() -> float:
	var c: float = now.clock
	return clampf(maxf((c - 18.5 * 60) / 120.0, (6.5 * 60 - c) / 120.0), 0.0, 1.0)


func rest(until: String = "morning") -> void:
	var goal: int = WAKES.get(until, WAKES.morning)
	var from: int = FROM.morning                    # a day begins with the morning, not at midnight
	if posmod(goal - from, DAY) <= posmod(now.clock - from, DAY):
		now.day += 1
	now.clock = goal
	heal(999999)
	told.emit("rest", {"time": until})
	changed.emit()


# --- what the game tells it ------------------------------------------------------------------------------------------------------------------------

## She comes into a room, at a letter of its map.
func enter(room: String, letter: String = "P") -> void:
	now.room = room
	now.letter = letter
	map.see(room)
	entered.emit(room, letter)
	quests.look()
	changed.emit()


## A foe is beaten: what it leaves goes into the bag.
func beat(foe: String) -> Dictionary:
	now.beaten[foe] = now.beaten.get(foe, 0) + 1
	if not book.foes.has(foe):
		push_warning("TalGame: there is no foe \"%s\"" % foe)
		return {"coins": 0, "items": {}}
	var loot := TalLoot.roll(book.foes[foe], foe, self)
	levels.add(book.foes[foe].xp)
	bag.pay_in(loot.coins)
	for item: String in loot.items:
		bag.add(item, loot.items[item])
	quests.tell("hunt", foe)
	return loot


## All foes of a room are beaten.
func clear_room(room: String) -> void:
	if not room in now.cleared:
		now.cleared.append(room)
	quests.look()


## She speaks to somebody: jobs hear of it first, then comes the line that fits now. null: nothing to say.
func talk_to(person: String) -> TalTalk:
	quests.tell("talk", person)
	var id := people.talk_of(person)
	return TalTalk.new(self, id) if id != "" else null


func hear(talk: String) -> void:
	now.heard[talk] = now.heard.get(talk, 0) + 1
	changed.emit()


func keep_said(line: Dictionary) -> void:
	said.append(line)
	if said.size() > SAID_MOST:
		said.pop_front()


## Opens a chest (the small game of the lock is over) or picks something up: "reeds.C". {} when it was empty.
func open(id: String) -> Dictionary:
	if map.is_empty(id):
		return {}
	var s := TalBook.spot(id)
	var room: Dictionary = book.rooms[s.room]
	var c: Dictionary = room.chests[s.letter] if room.chests.has(s.letter) else room.finds[s.letter]
	if c.get("key", "") != "" and not bag.take(c.key):
		return {}
	now.opened[id] = now.day
	bag.pay_in(c.coins)
	if c.has("item") and c.item != "":
		bag.add(c.item, c.n)
	for item: String in c.get("items", {}):
		bag.add(item, c.items[item])
	for p: String in c.get("patterns", []):
		learn_pattern(p)
	if c.secret:
		told.emit("secret", {"id": id})
	do(c.does)
	quests.look()
	changed.emit()
	return c


# --- small ones ------------------------------------------------------------------------------------------------------------------------------------

func set_flag(word: String, on: bool) -> void:
	now.flags.erase(word)
	if on:
		now.flags.append(word)
	changed.emit()


func learn(skill: String) -> void:
	if not skill in now.skills:
		now.skills.append(skill)
		told.emit("skill", {"what": book.t("skill." + skill)})
		changed.emit()


func learn_pattern(id: String) -> void:
	if not id in now.patterns and book.patterns.has(id):
		now.patterns.append(id)
		told.emit("pattern", {"what": book.t("item." + book.patterns[id].makes)})
		changed.emit()


func ask_for(what: String, id: String) -> void:
	asks.emit(what, id)


## Health she has at most. now.health is what she has; the game writes it when she is hurt.
func most_health() -> int:
	return levels.numbers().health


func heal(n: int) -> void:
	var before: int = now.health
	now.health = mini(now.health + n, most_health())
	if now.health != before:
		healed.emit(now.health - before)


## What the fighting needs to know, as a plain dictionary. See TalLevels.fight().
func fight() -> Dictionary:
	return levels.fight()
