class_name WldHours
extends RefCounted
## The light of a day as a table (data/hours.json, or an own hours.json beside place.json) and everything between its rows:
##   var now := WldHours.open(folder).at(18.6)       now.key, now.shade, now.haze ... are Colors, now.key_power, now.stars, now.lamps ... numbers

const TABLE: String = "res://kit/world/data/hours.json"

var rows: Array = []
var problems: Array[String] = []


static func open(folder: String = "") -> WldHours:
	var h := WldHours.new()
	var own := folder.path_join("hours.json")
	h._read(own if folder != "" and FileAccess.file_exists(own) else TABLE)
	return h


func _read(file: String) -> void:
	var usual: Array = [] if file == TABLE else WldHours.open().rows
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	var got: Array = j.get("hours", []) if j is Dictionary and j.get("hours") is Array else []
	var words: Dictionary = {} if usual.is_empty() else usual[0]
	for row: Variant in got:
		if not row is Dictionary or not row.has("at"):
			problems.append("%s: a row without \"at\", the hour. It is left out" % file)
			continue
		var clean := {}
		for word: String in (words if not words.is_empty() else row):
			var v: Variant = row.get(word, words.get(word))
			if words.get(word, null) is Color or words.is_empty() and v is String and word != "name":
				if not v is Color and not Color.html_is_valid(String(v)):
					problems.append("%s: hour %s: %s is no colour: %s" % [file, row.at, word, v])
					v = words.get(word, Color.WHITE)
				v = v if v is Color else Color(String(v))
			clean[word] = v
		rows.append(clean)
	if rows.is_empty():
		problems.append("%s has no hours, the usual day is taken" % file)
		rows = usual
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at < b.at)


## Everything at this hour, 0 to 24; the night goes on into the morning.
func at(hour: float) -> Dictionary:
	hour = fposmod(hour, 24.0)
	var after := 0
	while after < rows.size() and float(rows[after].at) <= hour:
		after += 1
	var a: Dictionary = rows[after - 1]
	var b: Dictionary = rows[after % rows.size()]
	var long_ := fposmod(float(b.at) - float(a.at), 24.0)
	var t := 0.0 if long_ <= 0.0 else fposmod(hour - float(a.at), 24.0) / long_
	var out := {"at": hour, "name": a.name if t < 0.5 else b.name}
	for word: String in a:
		if a[word] is Color:
			out[word] = _between(a[word], b[word], t)
		elif word != "at" and word != "name":
			out[word] = lerpf(float(a[word]), float(b[word]), t)
	out["moon"] = roundf(out.moon)
	return out


## Through OKLab, so that no gray mud lies between evening red and night blue.
static func _between(a: Color, b: Color, t: float) -> Color:
	var la := _lab(a)
	return _rgb(la + (_lab(b) - la) * t)


static func _lab(c: Color) -> Vector3:
	var l := c.srgb_to_linear()
	var m := Vector3(pow(0.4122214708 * l.r + 0.5363325363 * l.g + 0.0514459929 * l.b, 1.0 / 3.0), pow(0.2119034982 * l.r + 0.6806995451 * l.g + 0.1073969566 * l.b, 1.0 / 3.0), pow(0.0883024619 * l.r + 0.2817188376 * l.g + 0.6299787005 * l.b, 1.0 / 3.0))
	return Vector3(0.2104542553 * m.x + 0.7936177850 * m.y - 0.0040720468 * m.z, 1.9779984951 * m.x - 2.4285922050 * m.y + 0.4505937099 * m.z, 0.0259040371 * m.x + 0.7827717662 * m.y - 0.8086757660 * m.z)


static func _rgb(v: Vector3) -> Color:
	var m := Vector3(v.x + 0.3963377774 * v.y + 0.2158037573 * v.z, v.x - 0.1055613458 * v.y - 0.0638541728 * v.z, v.x - 0.0894841775 * v.y - 1.2914855480 * v.z)
	m = m * m * m
	return Color(clampf(4.0767416621 * m.x - 3.3077115913 * m.y + 0.2309699292 * m.z, 0, 1), clampf(-1.2684380046 * m.x + 2.6097574011 * m.y - 0.3413193965 * m.z, 0, 1), clampf(-0.0041960863 * m.x - 0.7034186147 * m.y + 1.7076147010 * m.z, 0, 1)).linear_to_srgb()
