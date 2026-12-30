class_name TalSettings
extends RefCounted
## What a player sets for herself: volumes, less motion, size of the letters, speed of the talk, voices. Remembered in one small file.
##   TalSettings.read("my_game")          once at the start          TalSettings.is_on("calm")          TalSettings.turn("sound", 1)

const USUAL: Dictionary = {"sound": 8, "music": 7, "calm": 0, "big": 1, "speed": 2, "blips": 1, "slot": 0}
const MOST: Dictionary = {"sound": 10, "music": 10, "calm": 1, "big": 3, "speed": 4, "blips": 1, "slot": 3}
const LEAST: Dictionary = {"big": 1, "speed": 1}
const BUSES: Dictionary = {"sound": "Sfx", "music": "Music"}
const LETTERS: Array[float] = [1.0, 1.0, 1.22, 1.45]             # times the usual size
const SPEEDS: Array[float] = [0.6, 0.35, 0.75, 1.5, 999.0]        # letters a step

static var now: Dictionary = USUAL.duplicate()
static var file: String = ""


static func read(game: String) -> void:
	file = "user://%s_settings.cfg" % game
	now = USUAL.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(file) == OK:
		for word: String in USUAL:
			var v: Variant = cfg.get_value("player", word, USUAL[word])
			now[word] = clampi(v, LEAST.get(word, 0), MOST[word]) if v is int else USUAL[word]
	apply()


static func turn(word: String, by: int) -> void:
	put(word, now[word] + by)


static func put(word: String, to: int) -> void:
	now[word] = clampi(to, LEAST.get(word, 0), MOST[word])
	apply()
	if file == "":
		return
	var cfg := ConfigFile.new()
	for w: String in now:
		cfg.set_value("player", w, now[w])
	cfg.save(file)


static func is_on(word: String) -> bool:
	return now[word] > 0


static func letters() -> float:
	return LETTERS[now.big]


static func speed() -> float:
	return SPEEDS[now.speed]


static func apply() -> void:
	ActJuice.calm = is_on("calm")
	for word: String in BUSES:
		var bus := AudioServer.get_bus_index(BUSES[word])
		if bus < 0:
			bus = AudioServer.bus_count
			AudioServer.add_bus()
			AudioServer.set_bus_name(bus, BUSES[word])
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(pow(now[word] / 10.0, 2.0), 0.0001)))
		AudioServer.set_bus_mute(bus, now[word] <= 0)
