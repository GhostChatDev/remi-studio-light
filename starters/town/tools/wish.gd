extends RefCounted
## Hears a sentence and says what it means for a town: a list of settings for tools/plan.gd. Plain words, and no or without before one takes it away.
##   read("a snowy harbour village on a steep hill, with a lighthouse and four letters")

const MEANS: Dictionary = {               # words -> [setting, value]
	"tiny small little hamlet village cosy": ["size", 0],
	"big large huge city wide": ["size", 2],
	"sea coast coastal seaside beach shore": ["sea", "side"],
	"harbour harbor port bay fishing fisher fishers": ["sea", "side"],
	"island isle": ["sea", "round"],
	"river stream brook canal bridge bridges": ["river", true],
	"lake pond pool": ["pond", true],
	"flat plain level": ["steps", 1],
	"hill hills hilly slope stairs terrace terraces": ["steps", 3],
	"mountain mountains steep cliff cliffs peak high": ["steps", 4],
	"tower towers castle": ["mark", "tower"],
	"mill windmill mills": ["mark", "mill"],
	"lighthouse beacon": ["mark", "beacon"],
	"oak tree": ["mark", "oak"],
	"market square stalls fair": ["market", true],
	"forest wood woods wooded trees green": ["trees", 3],
	"bare treeless": ["trees", 0],
	"winding crooked twisting narrow lanes": ["crooked", 1.0],
	"straight": ["crooked", 0.0],
	"snow snowy winter frozen ice icy cold": ["season", "snow"],
	"autumn fall golden harvest": ["season", "autumn"],
	"desert sand sandy dry": ["season", "sand"],
	"spring summer blossom flowers": ["season", "spring"],
	"morning day noon sunny": ["sky", "day"],
	"evening sunset dusk": ["sky", "evening"],
	"night moon dark stars": ["sky", "night"],
}
const NUMBERS: Array[String] = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]
const PLAIN: String = "a an and the with of on in at by to from for it its is are over under up down near into some has have where that one who town place houses house homes letters letter red blue old new people street streets very"
const NOT: Dictionary = {"sea": "", "river": false, "pond": false, "steps": 1, "mark": "tower", "market": false, "trees": 0, "size": 1, "crooked": 0.5, "season": "spring", "sky": "day"}


## {"size", "sea", ..., "heard": words it knew, "strange": words it did not}
static func read(wish: String) -> Dictionary:
	var out := {"size": 1, "sea": "", "river": false, "pond": false, "steps": 2, "mark": "", "market": false, "trees": 1, "crooked": 0.5, "season": "spring", "sky": "day",
		"houses": 0, "letters": 0, "heard": [], "strange": [], "wish": wish.strip_edges()}
	var words := RegEx.create_from_string("[^a-z0-9]+").sub(wish.to_lower(), " ", true).split(" ", false)
	var no := false
	for i in words.size():
		var word := words[i]
		if word in ["no", "without", "not"]:
			no = true
			continue
		var number := word.left(6).to_int() if word.is_valid_int() else NUMBERS.find(word)
		var counted := false
		for what: String in ["houses", "letters"]:
			if number > 0 and what.trim_suffix("s") in [words[mini(i + 1, words.size() - 1)].trim_suffix("s"), words[mini(i + 2, words.size() - 1)].trim_suffix("s")]:
				out[what] = number
				out.heard.append("%d %s" % [number, what])
				counted = true
				break
		if counted:
			continue
		var known := false
		for list: String in MEANS:
			if word in list.split(" "):
				var means: Array = MEANS[list]
				out[means[0]] = NOT[means[0]] if no else means[1]
				out.heard.append(("no " if no else "") + word)
				known = true
		if not known and not word in PLAIN.split(" "):
			out.strange.append(word)
		no = false
	return out
