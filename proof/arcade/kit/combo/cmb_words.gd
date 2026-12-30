class_name CmbWords
extends RefCounted
## Every word that may stand in the files of a fight: what is usual, the least, the most, and what it means. The one table for all who read them:
## CmbReader mends by it, the lab makes its dials and hints of it, the check prints it, and "words" in data/hero.json and data/foes.json says it to people.
##   CmbWords.MOVES.pop -> [usual, least, most, meaning]        usual null: it may be left out
## Lengths are body heights of the hero, times steps of 1/60 s, speeds body heights a second.

const MOVES: Dictionary = {
	"say": ["", 0, 0, "what it is, for people"], "clip": ["sword_1", 0, 0, "picture of the move (names: ActClips)"], "weight": ["mid", 0, 0, "light, mid, heavy or finisher: how long the world stops, shake, sparks, sound"],
	"damage": [8, 0, 60, "health it takes"], "hits": [null, 1, 8, "how often it hits while it is active"],
	"startup": [4, 1, 30, "steps before it can hit"], "active": [3, 1, 60, "steps in which it hits"], "recovery": [8, 0, 40, "steps until she stands again"],
	"reach": [[0.0, 1.3], 0, 0, "two numbers: from behind her to before her"], "high": [[0.0, 1.0], 0, 0, "two numbers: from her feet to the top of the blow"],
	"steps_in": [null, 0.0, 2.5, "how far she steps forward with it"], "knock": [null, 0.0, 14.0, "speed with which it throws away"], "lifts": [null, 0.0, 3.0, "how high it throws one who stands"],
	"pop": [null, 0.0, 2.0, "how high it throws one who is in the air"], "down": [null, 0.0, 24.0, "speed with which it throws down one who is in the air"], "stun": [null, 0, 60, "steps the foe is helpless"],
	"cost": [null, 0.0, 3.0, "how much of a juggle, or of the foe's patience, it uses up; left out: 1"], "cracks": [null, 0.0, 6.0, "counts so often against a guard; left out: 1"],
	"quake": [null, 0.0, 3.0, "how far the ground shakes and throws others up"], "bowls": [null, false, true, "true: whom it throws knocks over others"],
	"follow": [null, 0.0, 3.0, "how high she goes up behind it while jump is held"], "hop": [null, 0.0, 2.0, "how far she rises herself, in the air"], "dive": [null, 0.0, 24.0, "speed straight down"],
	"once": [null, false, true, "true: only once in a jump"], "go_on": [null, 1, 70, "step from which the next blow may come, after a hit; left out: nothing follows"],
	"go_on_miss": [null, 1, 70, "the same when nobody was hit"], "jump": [null, 1, 70, "step from which a jump may break in, after a hit"], "roll": [null, 1, 70, "the same for the roll; it may break in 4 steps later when nobody was hit"]}
const TIMING: Dictionary = {
	"pause": [12, 1, 30, "steps of waiting that make the next press a \"wait hit\""], "row_waits": [26, 0, 60, "steps after a blow in which its row can still go on"],
	"float": [15, 0, 40, "steps she hangs in the air after each hit there"], "float_pull": [0.15, 0.0, 1.0, "part of the pull while she hangs"], "float_most": [120, 0, 240, "steps she can hang in one jump, all together"],
	"apart": [0.2, 0.0, 1.0, "air that she leaves between herself and the foe when she steps in"], "helps_turn": [1.3, 0.0, 3.0, "how near a foe behind her must be so that she turns to it by herself; 0: never"],
	"roll_out": [12, 0, 20, "step of the roll from which a blow, a jump or the spin may break in"], "long_row": [10, 1, 40, "hits of a chain from which the world stops shorter"], "long_row_freeze": [2, 0, 10, "steps it stops then"]}
const QUAKE: Dictionary = {
	"damage": [5, 0, 60, "health the shaking ground takes"], "lifts": [0.45, 0.0, 3.0, "how high it throws who stands there"], "knock": [1.6, 0.0, 14.0, "speed away from the middle"],
	"stun": [30, 0, 60, "steps helpless"], "cost": [1.0, 0.0, 3.0, "how much of a juggle it uses up"]}
const BOWL: Dictionary = {
	"damage": [8, 0, 60, "health that a thrown foe takes from those it hits"], "lifts": [0.45, 0.0, 3.0, "how high they go"], "knock": [4.0, 0.0, 14.0, "speed they get"], "stun": [34, 0, 60, "steps helpless"],
	"cost": [1.0, 0.0, 3.0, "how much of a juggle it uses up"], "from": [4.5, 0.0, 14.0, "speed from which a thrown foe knocks others over and comes back off a wall"], "wall_damage": [6, 0, 60, "health a wall takes from it"]}
const SPARKS: Dictionary = {
	"every": [20, 1, 120, "steps between two sparks while the button is held"], "most_marks": [5, 1, 12, "marks one foe can carry"], "marks_last": [300, 1, 1200, "steps a mark sticks"],
	"kinds": [{}, 0, 0, "the kinds, in the order of the button; a new kind is a new line"]}
const KIND: Dictionary = {
	"say": ["", 0, 0, "what it is, for people"], "colour": ["#ffc452", 0, 0, "a colour like #ffc452"], "damage": [4, 0, 60, "health it takes when it touches"], "speed": [7.0, 0.5, 20.0, "how fast it flies"],
	"seeks": [0.09, 0.0, 1.0, "how much it bends to the nearest foe"], "lives": [50, 1, 600, "steps it flies"], "burst": [6, 0, 60, "health its mark takes when the spin bursts it"],
	"jumps": [null, 0, 9, "how often it jumps on to the next foe"], "jumps_far": [null, 0.0, 6.0, "how far it jumps"], "grows": [null, 0.0, 9.0, "how many times its burst it gains while it sticks"],
	"grows_in": [null, 1, 1200, "steps until it is fully grown"], "burst_far": [null, 0.0, 4.0, "how far the burst reaches others; left out: only who carries it"]}
const SPIN: Dictionary = {
	"meter": [100.0, 1.0, 1000.0, "how much the meter holds"], "needs": [30.0, 0.0, 1000.0, "how much must be in it to begin"], "drains": [40.0, 1.0, 400.0, "how much a second of spinning costs"], "refills": [20.0, 0.0, 400.0, "how much comes back in a second"],
	"windup": [0, 0, 30, "steps she gathers herself before the first hit; 0: it hits at once"], "every": [6, 1, 60, "steps between two hits"], "damage": [2, 0, 60, "health each hit takes"], "far": [1.15, 0.1, 4.0, "how far the blade reaches"], "walks": [0.3, 0.0, 1.0, "part of her run while she spins"], "stun": [12, 0, 60, "steps helpless after each hit"],
	"pulls_from": [2.5, 0.0, 9.0, "from how far marked foes are drawn in"], "pulls": [3.5, 0.0, 20.0, "speed of the pull"], "burst_every": [8, 1, 120, "steps between two marks that burst on one foe"], "bursts_near": [1.4, 0.0, 9.0, "marks burst from here on inward"],
	"storm": [4, 1, 12, "sparks that come of one in the spin"], "storm_most": [24, 0, 40, "sparks in the storm"], "storm_far": [1.9, 0.1, 6.0, "how wide the storm gets"], "storm_damage": [1, 0, 60, "health a spark of the storm takes"], "storm_every": [9, 1, 120, "steps between two of its hits on one foe"],
	"end": [{}, 0, 0, "the gust when she lets go"]}
const END: Dictionary = {
	"damage": [8, 0, 60, "health the gust takes"], "weight": ["heavy", 0, 0, "light, mid, heavy or finisher"], "knock": [5.0, 0.0, 14.0, "speed away"], "lifts": [0.6, 0.0, 3.0, "how high it throws"], "stun": [36, 0, 60, "steps helpless"],
	"after": [40, 1, 600, "steps she must have spun for it"]}
const COUNTER: Dictionary = {
	"lasts": [120, 1, 600, "steps without a hit after which a chain is over"], "rewards": [[], 0, 0, "what a long chain gives, short ones first"], "ranks": [[0.0], 0, 0, "points of style for each rank, small ones first"],
	"fades": [6.0, 0.0, 100.0, "points of style lost in a second"], "looks_back": [8, 1, 40, "a blow that is among so many last ones gives less style"]}
const REWARD: Dictionary = {
	"at": [25, 1, 9999, "hits"], "id": ["", 0, 0, "its name; the game has the words for it"], "xp": [null, 0.0, 9.0, "part more XP for those beaten in this chain, 0.1 is a tenth"], "heal": [null, 0.0, 1.0, "part of her health she gets back"],
	"meter": [null, 0.0, 1000.0, "how much the meter of the spin gets"]}

const FOE: Dictionary = {
	"say": ["", 0, 0, "what it is, for people"], "looks": ["grunt", 0, 0, "picture: grunt, plated, flitter or slinger; own pictures may have own names"], "tall": [0.86, 0.1, 6.0, "its height"], "wide": [0.38, 0.1, 6.0, "its width"], "health": [80, 1, 1000000, "health"], "damage": [9, 0, 1000, "health its blow takes"],
	"speed": [1.7, 0.0, 12.0, "how fast it walks or flies"], "keeps": [1.5, 0.0, 9.0, "how far it stands off while it waits for its turn"], "strikes_from": [0.95, 0.0, 12.0, "how near it comes for its blow"], "rest": [50, 0, 100000, "steps between two of its blows"],
	"juggle": [9, 0, 99, "so many blows in the air, then it falls and can't be reached. 0 would mean never"], "patience": [9, 0, 9999, "so many blows on the ground, then it pushes itself free. 0 would mean never"],
	"weight": [1.0, 0.0, 3.0, "how far and high it is thrown, 1 is usual, a heavy one has less"], "colour": ["#8d93a6", 0, 0, "a colour like #8d93a6"], "xp": [0, 0, 100000, "what beating it gives"],
	"armour": [null, 0.0, 60.0, "so many blows until the guard breaks; left out: no guard"], "mends": [null, 1, 100000, "steps without a hit after which the guard is whole again"],
	"flies": [null, false, true, "true: it flies"], "over": [null, 0.0, 6.0, "how high above her feet it flies"], "stands": [null, false, true, "true: it never walks"], "material": [null, "", "", "what a hit sounds like: stone, wood, metal, cloth, glass, magic"],
	"attack": [{}, 0, 0, "a pattern of the action kit (ActPattern): type, warn (steps, 15 at least), recover (steps) and the numbers of its type"]}


## What an attack of a foe may say; the types and what they do stand at the top of ActPattern.
const ATTACK: Dictionary = {
	"type": ["strike", 0, 0, "strike, charge, leap, swoop, aimed, fan, ring, spiral, lob, rain, wave, beam, blink or summon"], "warn": [30, 1, 200, "steps it warns, 15 at least or nobody can see it"], "active": [null, 1, 60, "steps in which a strike hits"],
	"recover": [30, 1, 300, "steps it is open afterwards"], "box": [null, [], [], "four numbers of a strike: from behind it, low, to before it, high"], "lunge": [null, 0.0, 14.0, "speed forward while it strikes"],
	"speed": [null, 0.1, 30.0, "speed of a charge, a swoop, a wave"], "steps": [null, 1, 600, "steps a charge, leap or swoop takes"], "damage": [null, 0, 1000, "other health than its usual damage"],
	"weight": [null, "", "", "light, mid, heavy or finisher"], "shots": [null, 1, 40, "how many times it shoots"], "every": [null, 1, 200, "steps between them"], "count": [null, 1, 40, "shots at once, for a fan or a ring"],
	"spread": [null, 0.0, 360.0, "degrees of a fan"], "shot": [null, {}, {}, "its shot: speed, size, and all that ActShots knows"], "dizzy": [null, 0, 300, "steps a charge into a wall leaves it open"], "shock": [null, 0.0, 6.0, "how far a leap shakes the ground"],
	"turn": [null, -90.0, 90.0, "degrees a ring or spiral turns"], "arms": [null, 1, 12, "arms of a spiral"], "columns": [null, 1, 20, "of a rain"], "gap": [null, 0.1, 6.0, "between the columns"], "sides": [null, 1, 2, "a wave to one or both sides"],
	"high": [null, 0.0, 6.0, "of a beam"], "away": [null, 0.0, 9.0, "how far a blink goes"], "clip": [null, "", "", "another picture"], "pierces_guard": [null, false, true, "true: no guard helps"], "over_edges": [null, false, true, "true: a charge runs over an edge"],
	"kind": [null, "", "", "whom a summon calls"], "most": [null, 1, 20, "so many called ones at once"]}


## Only whole numbers make sense: steps, health, hits.
static func whole(row: Array) -> bool:
	return row[1] is int and not row[0] is String


## The nearest word to one that nobody knows, or "".
static func like(word: String, table: Dictionary) -> String:
	var best := ""
	var most := 0.45
	for known: String in table:
		var same := word.to_lower().similarity(known)
		if same > most:
			most = same
			best = known
	return best


## All tables with the names they have in the files.
static func parts() -> Dictionary:
	return {"moves": MOVES, "timing": TIMING, "quake": QUAKE, "bowl": BOWL, "sparks": SPARKS, "sparks, kinds": KIND, "spin": SPIN, "spin, end": END, "counter": COUNTER, "counter, rewards": REWARD}


static func foe_parts() -> Dictionary:
	return {"kinds": FOE, "attack": ATTACK}


## "words" for a file of data: {part: {word: meaning}}.
static func meanings(of: Dictionary) -> Dictionary:
	var out := {}
	for part: String in of:
		out[part] = {}
		for word: String in of[part]:
			out[part][word] = of[part][word][3]
	return out
