class_name ArtBook
extends RefCounted
## Reads the text of an art (arts/ink.txt). Slips of the pen never stop a game: the usual value stands in, and `told` says so in a plain sentence with its line.
##   var b := ArtBook.open("res://kit/art/arts/ink.txt")        b.name, b.craft, b.colours, b.numbers, b.hours, b.told
## Every word an art may use, what it means, what is usual, least and most: COLOURS and NUMBERS. In a shader the same word has "art_" before it.

const CRAFTS: Array[String] = ["ink", "paper", "lantern", "block", "water", "gouache", "chalk"]
const COLOURS: Dictionary = {
	"paper": ["f4ead4", "what the picture is made on; it is seen wherever nothing is painted"],
	"line": ["23263a", "the line round things and people"],
	"light": ["fffaf0", "the brightest paint, for edges and rims"],
	"dark": ["1c1d2e", "the darkest paint, for deep shade and drop shadows"],
	"blow": ["2b2a30", "the stroke of a blow"],
	"heart": ["f08a2c", "the middle of that stroke, and sparks"],
	"dust": ["d8c9a6", "dust under the feet"],
	"lamp": ["ffb95a", "lamps, windows, fire"],
	"hero": ["ffb45a", "the rim of light round the hero, where an art has one"],
	"foe": ["ff6a4a", "the same round a foe"],
	"letters": ["23263a", "letters and numbers"],
	"letters_edge": ["f4ead4", "the edge round letters, so that they can be read on everything"],
}
const NUMBERS: Dictionary = {
	"line_wide": [3.0, 0.0, 12.0, "px: how thick the line is; 0 is none"],
	"line_swell": [0.6, 0.0, 1.0, "how much it swells and thins: 0 even, 1 it breaks in places"],
	"line_figures": [1.0, 0.0, 3.0, "how thick the line round people is, times the usual one"],
	"wander": [2.0, 0.0, 12.0, "px that a drawn or cut edge wanders off its true way"],
	"gap": [3.0, 0.0, 16.0, "px of bare paper between the line and the colour"],
	"built": [0.7, 0.0, 1.0, "how clearly planks, stones and windows are drawn on what is built"],
	"off": [0.0, 0.0, 12.0, "px the colour is printed beside its line"],
	"tones": [5.0, 2.0, 12.0, "how many steps or strips of colour the sky has from above to below, where an art has steps"],
	"wash": [0.8, 0.0, 1.0, "how thick the colour lies: 0 bare paper, 1 full"],
	"colour": [1.0, 0.0, 2.0, "how strong colours are: 0 gray, 1 as painted"],
	"grain": [0.5, 0.0, 1.0, "how much of the paper, the wood or the brush is seen in the colour"],
	"grain_size": [1.0, 0.25, 4.0, "how large that grain is"],
	"hatch": [0.5, 0.0, 1.0, "how much shade is drawn with lines"],
	"edge": [0.5, 0.0, 1.0, "the edge of a colour: rim of dried paint, thickness of card, torn brush"],
	"shadow": [8.0, 0.0, 40.0, "px: how far a piece of card throws its shadow"],
	"haze": [1.0, 0.0, 3.0, "how much paler things are far away, times the usual"],
	"mist": [0.5, 0.0, 1.0, "mist that lies in tiers between the layers"],
	"glow": [1.0, 0.0, 3.0, "how strongly lamps shine"],
	"rim": [0.5, 0.0, 1.0, "light round people, or bare paper round them, so that they stand out"],
	"halo": [3.0, 0.0, 14.0, "px: how wide that light or that bare paper is"],
	"own": [0.5, 0.0, 1.0, "how much of their own colour people keep"],
	"frame": [0.0, 0.0, 160.0, "px at the edge of the picture that stay bare paper"],
	"boil": [0.0, 0.0, 12.0, "times a second the line of people and blows is drawn anew, and the line of the land breathes; 0: it stands still"],
	"drawings": [0.0, 0.0, 60.0, "drawings a second for people; 0: a new one in every step. 12 is what card and puppets want"],
	"place_drawings": [0.0, 0.0, 60.0, "the same for leaves, grass and water"],
	"veil": [1.0, 0.0, 3.0, "haze between the people and what is behind them, times what the place has"],
}
const HOURS: Array[String] = ["night", "before dawn", "morning", "forenoon", "afternoon", "golden evening", "dusk", "nightfall"]
const HOUR_COLOURS: Array[String] = ["sky", "middle", "low", "glow", "key", "shade", "haze", "cloud", "cloud_shade", "rim", "people", "people_shade"]
const HOUR_NUMBERS: Array[String] = ["key_power", "shade_power", "stars", "lamps"]

var file: String = ""
var name: String = ""
var says: String = ""
var craft: String = "ink"
var colours: Dictionary = {}           # word -> Color
var numbers: Dictionary = {}           # word -> float
var hours: Dictionary = {}             # name of the hour -> {word: Color or float}, only what the text says
var told: Array[String] = []


static func open(path: String) -> ArtBook:
	var b := ArtBook.new()
	b.file = path
	if not FileAccess.file_exists(path):
		b.told.append("%s is not there" % path)
		b._fill()
		return b
	return b.read(FileAccess.get_file_as_string(path))


static func of_text(text: String) -> ArtBook:
	return ArtBook.new().read(text)


func read(text: String) -> ArtBook:
	_fill()
	var at := 0
	for raw in text.split("\n"):
		at += 1
		var line := raw.get_slice("#", 0).strip_edges()
		if line == "":
			continue
		if not ":" in line:
			told.append("line %d: \"%s\" has no colon. Write  word: value" % [at, line])
			continue
		var word := line.get_slice(":", 0).strip_edges().to_lower()
		var value := line.substr(line.find(":") + 1).strip_edges()
		if word.begins_with("hour "):
			_hour(word.trim_prefix("hour ").strip_edges(), value, at)
		elif word == "name":
			name = value
		elif word == "says":
			says = value
		elif word == "craft":
			if value in CRAFTS or ResourceLoader.exists(value):
				craft = value
			else:
				told.append("line %d: there is no craft \"%s\". There is: %s, or the whole path of a .gdshaderinc of your own" % [at, value, ", ".join(CRAFTS)])
		elif COLOURS.has(word):
			colours[word] = _colour(value, colours[word], word, at)
		elif NUMBERS.has(word):
			numbers[word] = _number(value, word, at)
		else:
			told.append("line %d: no art knows the word \"%s\".%s" % [at, word, _near(word, COLOURS.keys() + NUMBERS.keys())])
	return self


func _fill() -> void:
	name = file.get_file().get_basename()
	for word: String in COLOURS:
		colours[word] = Color(COLOURS[word][0])
	for word: String in NUMBERS:
		numbers[word] = float(NUMBERS[word][0])


func _hour(which: String, value: String, at: int) -> void:
	if not which in HOURS:
		told.append("line %d: there is no hour \"%s\". There is: %s" % [at, which, ", ".join(HOURS)])
		return
	var row: Dictionary = hours.get(which, {})
	for bit in value.split(" ", false):
		var word := bit.get_slice("=", 0)
		var to := bit.get_slice("=", 1) if "=" in bit else ""
		if word in HOUR_COLOURS:
			if Color.html_is_valid(to):
				row[word] = Color(to)
			else:
				told.append("line %d: %s: \"%s\" is no colour. Write six signs, for example %s=4d8cc4" % [at, word, to, word])
		elif word in HOUR_NUMBERS and to.is_valid_float():
			row[word] = to.to_float()
		else:
			told.append("line %d: an hour does not know \"%s\". It knows: %s" % [at, bit, " ".join(HOUR_COLOURS + HOUR_NUMBERS)])
	hours[which] = row


func _colour(value: String, usual: Color, word: String, at: int) -> Color:
	if Color.html_is_valid(value):
		return Color(value)
	told.append("line %d: %s: \"%s\" is no colour, %s is used. Write six signs, for example  %s: f08a2c" % [at, word, value, usual.to_html(false), word])
	return usual


func _number(value: String, word: String, at: int) -> float:
	var how: Array = NUMBERS[word]
	if not value.is_valid_float():
		told.append("line %d: %s: \"%s\" is no number, %s is used" % [at, word, value, how[0]])
		return how[0]
	var v := value.to_float()
	if v < how[1] or v > how[2]:
		told.append("line %d: %s goes from %s to %s, %s is too %s" % [at, word, how[1], how[2], value, "small" if v < how[1] else "large"])
	return clampf(v, how[1], how[2])


static func _near(word: String, words: Array) -> String:
	var best := ""
	var much := 0.5
	for w: String in words:
		if w.similarity(word) > much:
			much = w.similarity(word)
			best = w
	return " Did you mean \"%s\"?" % best if best != "" else ""


## The table of the day (rows of WldHours) in the colours of this art. What the text does not say stays as it is.
func day(rows: Array) -> Array:
	var out := []
	for row: Dictionary in rows:
		var own := row.duplicate()
		own.merge(hours.get(row.get("name", ""), {}), true)
		out.append(own)
	return out


## The path of its craft.
func craft_file() -> String:
	return craft if craft.contains("/") else (get_script() as Script).resource_path.get_base_dir() + "/crafts/%s.gdshaderinc" % craft
