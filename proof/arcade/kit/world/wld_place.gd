class_name WldPlace
extends Node2D
## A painted place in one line, for a view of 1920 x 1080 with an ActCamera in it:
##   var place := WldPlace.open(view.world, "res://kit/world/places/meadow")        sky, layers, water, things, grass, weather, and
##   var fight := CmbScene.make(view.world, place.ground)                           place.ground, an ActMap with slopes, ledges and gaps
## Then:  place.hour = 20.0      day into night with one number      place.weather = "rain"     one word: WEATHERS
##        place.calm = true      no flicker, a gentle wind           place.pass_time(60.0)      so many seconds for a whole day
##        place.light_at(at)     {"key", "rim", "way", "shade", "wind"} for figures. Painted figures (skin.light) are lit without a word.
##        place.lamps_on(false, 6.0)         all lamps, windows and lampions go out, one after the other, in six seconds; true: they come on. More: wld_lights.gd
## A folder with only a level.txt inside a painted place is a room of it: WldPlace.open(world, ".../lantern_meadow/field") takes the pictures of lantern_meadow.
## Options: {"lamps": false, "hour", "weather", "wind", "calm", "smaller": 2 for machines with little memory, "seed", "level": own level.txt}
## The picture: on high ground the camera shows less earth and more sky (`lift` px). What stands before the play fades while somebody is behind it.
## Slips in the files: place.told has them as plain sentences, and the log says them once.

signal lamp_changed(at: Vector2, on: bool)      # one light went out or came on

const VIEW: Vector2 = Vector2(1920, 1080)
const EDGE: float = 170.0              # px painted outside of the picture on each side, for a camera that shakes
const WEATHERS: Dictionary = {         # bits in the air: kind, how many, colours; shut: how far the sky closes; wind: added; dark: how far the sun goes; snow: it lies and grows
	"clear": {},
	"haze": {"haze": 0.16},
	"fog": {"haze": 0.42, "shut": 0.35, "mist": 1.0},
	"pollen": {"bits": 0, "much": 0.55},
	"leaves": {"bits": 3, "much": 0.34, "wind": 0.15},
	"fireflies": {"bits": 4, "much": 0.34, "mist": 0.5},
	"rain": {"bits": 1, "much": 0.8, "shut": 0.85, "dark": 0.8, "rain": 0.8, "haze": 0.16, "wind": 0.1, "mist": 0.4},
	"storm": {"bits": 1, "much": 1.0, "shut": 1.0, "dark": 1.0, "rain": 1.0, "haze": 0.20, "wind": 0.45, "mist": 0.5},
	"snow": {"bits": 2, "much": 1.0, "shut": 0.85, "dark": 0.30, "snow": 1.0, "haze": 0.16},
}
const ART: String = "res://kit/art/art_look.gd"      # with that kit in the game the word behind "art:" puts a craft on
const UNDER: float = 720.0            # y of sun and moon when they change places: behind the hills
const SNOWS: float = 45.0             # seconds until all that looks up is white, and
const DRIES: float = 8.0              # seconds until rain has made everything dark, or it is dry again
const RAINY: Color = Color("93a3b5")  # the colour of daylight through rain clouds
const SEEN: float = 0.35              # so much is left of a front thing with somebody behind it
const FADES: float = 0.15             # seconds until then, and
const WADES: float = 32.0           # px that the water of a pool goes on under its bed, so that no toe of a wader shines out below it
const LAPS: float = 30.0            # px that the water of a pool lies over the face of an open bank
const RETURNS: float = 0.30           # seconds until it is whole again
const MORE_BY_NIGHT: float = 1.24      # so much more light falls on people under the moon
const SMALL: float = 130.0            # px: a figure lower than that is a small one
const LOW: float = 110.0              # px: lower things hide nobody, they never fade
const Z: Dictionary = {"sky": -100, "far": -90, "mirror": -76, "water": -75, "layers": -70, "shafts": -46, "veil": -44, "smoke": -36, "far things": -32, "things": -24, "glow": -16, "strings": -15, "small": -13, "grass": -12, "ground": -8, "shadows": -6, "front grass": 12, "pool copy": 13, "pool": 14, "front things": 28, "near": 33, "air": 34}
## Above the kits' own: actors 0 to 5, sparks and shots 18 to 22, menus from 60.

const VEIL: String = """shader_type canvas_item;
uniform vec4 colour;
uniform float night = 0.0;
uniform float moonlit = 0.0;
uniform float foot = 890.0;
varying vec2 px;
void vertex() { px = VERTEX; }
void fragment() {
	float up = foot - px.y + 26.0 * sin(px.x * 0.004) + 14.0 * sin(px.x * 0.011 + 2.0);
	float dark = (1.0 - smoothstep(170.0, 380.0, up)) * mix(0.72, 1.0, smoothstep(-20.0, 70.0, up));
	float bright = (1.0 - smoothstep(210.0, 620.0, up)) * mix(0.80, 1.0, smoothstep(-20.0, 90.0, up));
	COLOR = vec4(colour.rgb, colour.a * mix(smoothstep(300.0, 760.0, px.y), mix(dark, bright, moonlit), night));
}
"""

var book: WldBook
var level: WldLevel
var ground: WldGround
var hours: WldHours
var lights: WldLights = WldLights.new()
var strings: WldStrings
var strings_far: WldStrings                               # those of the plane behind: smaller, paler, nobody touches them
var mist_colour: Color = Color(0.8, 0.8, 0.8)             # of the hour and the weather: what is far away goes over into it
var shores: Array[ShaderMaterial] = []                    # the water between a deck and the near water
var small: WldSmall
var maker_glow: ShaderMaterial
var life: WldLife
var now: Dictionary = {}                                  # the light of this moment
var hour: float = 12.0: set = _set_hour
var weather: String = "clear": set = _set_weather
var wind: float = 0.5: set = _set_wind                    # 0 still .. 1 a storm
var calm: bool = false: set = _set_calm
var snow: float = 0.0: set = _set_snow                    # 0 to 1: how much lies. It grows by itself while it snows
var wet: float = 0.0                                      # the same for rain
var veil: float = 1.0                                     # haze between the figures and what is behind them; more: they stand out more
var day_seconds: float = 0.0
var clock: float = 0.0
var told: Array[String] = []
var corner: Vector2 = Vector2.ZERO                        # upper left of the picture, from the camera
var side: float = 1.0                                     # -1: the sun stands at the right, all pictures are mirrored
var room: String = ""                                     # the name of its folder, when it is a room of a larger place
var lit_from: float = -1.0                                # the side on which sun and moon stand: -1 left, 1 right
var flock: Array[ShaderMaterial] = []                     # everything that follows the hour
var lamps: Array[Vector3] = []                            # x, y, reach
var lamp_own: Array[Vector2] = []                         # of each: its number in `lights`, and how strong it is
var tone: Color = Color(1, 1, 1)                          # what colour the ground of this place throws back into the shadows
var _panes: Array = []                                    # windows of the layers: [material, [number of a light]]
var sheets: Array = []                                    # [node, material, depth, y]
var fronts: Array[Dictionary] = []                        # what stands before the play: {"id", "x", "box", "m", "node", "now": how much of it is seen}
var lift: float = 80.0                                    # px the feet stand lower on the picture than the camera has them, on high ground. 0: leave the camera alone
var _air: ShaderMaterial
var _glow: ShaderMaterial
var _smoke: ShaderMaterial
var _sky: ShaderMaterial
var _waters: Array[ShaderMaterial] = []
var _veil: ShaderMaterial = null
var _fixed: Array[CanvasItem] = []                        # stand still on the picture
var _haze: Dictionary = {}                                # material -> its own haze
var _near: Dictionary = {}                                # the layer before the eye: {"m", "clumps", "wide", "depth"}
var _dusk: float = -1.0                                   # hours: the moon takes over, the sun takes over; below 0: this day has no moon
var _dawn: float = -1.0
var _open: Array[Vector2] = []
var _held: Rect2i = Rect2i()                              # what this place has set as the camera's limits
var _floor: float = NAN                                   # y of the evened ground under the hero, for the camera


static func open(world: Node, folder: String, options: Dictionary = {}) -> WldPlace:
	var p := WldPlace.new()
	p.name = "place"
	var pictures := folder
	if not FileAccess.file_exists(folder.path_join("place.json")) and FileAccess.file_exists(folder.get_base_dir().path_join("place.json")):
		pictures = folder.get_base_dir()                      # a room of a larger place
		p.room = folder.trim_suffix("/").get_file()
	p.book = WldBook.open(pictures, int(options.get("smaller", 1)))
	p.level = options.level if options.get("level") is WldLevel else WldLevel.open(folder.path_join("level.txt"))
	p.ground = WldGround.of(p.level)
	p.hours = WldHours.open(pictures)
	p._tone()
	p._turns()
	p._find_open()
	p.lit_from = 1.0 if book_way(p.book) > 0.0 else -1.0
	p.side = -1.0 if p.book.data.get("light", {}).get("side", "left") == "right" else 1.0
	p._build(int(options.get("seed", 7)))
	p.calm = options.get("calm", false)
	p.wind = options.get("wind", p.book.num(p.book.data, "wind", 0.5))
	p.veil = p.book.num(p.book.data, "veil", 1.0)
	p.weather = options.get("weather", p.level.weather if p.level.weather != "" else String(p.book.data.get("weather", "clear")))
	p.snow = float(WEATHERS[p.weather].get("snow", 0.0))      # it has snowed or rained for a while when one comes
	p.wet = minf(float(WEATHERS[p.weather].get("rain", 0.0)) * 1.25, 1.0)
	p.hour = options.get("hour", p.level.hour if p.level.hour >= 0.0 else p.book.num(p.book.data, "hour", 12.0))
	if not options.get("lamps", p.level.lit):
		p.lights.turn(false)
	p.told.append_array(p.level.told)
	p.told.append_array(p.book.problems)
	p.told.append_array(p.hours.problems)
	p.told = once(p.told)
	for sentence in p.told:
		push_warning("%s: %s" % [folder.get_file(), sentence])
	world.add_child(p)
	p._follow()
	if ResourceLoader.exists(ART):
		var art: GDScript = load(ART)
		if art.now(world) == null or art.said_in(p.book.folder) != "":      # a craft put on by hand stays on in the next place
			art.wear(world)
	return p


## Each sentence one time.
static func once(list: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for sentence in list:
		if not sentence in out:
			out.append(sentence)
	return out


func _init() -> void:
	process_physics_priority = 101                        # after the camera


func _set_hour(h: float) -> void:
	hour = fposmod(h, 24.0)
	now = hours.at(hour)
	_shine()


func _set_weather(word: String) -> void:
	if not WEATHERS.has(word):
		told.append("there is no weather \"%s\". There is: %s" % [word, ", ".join(WEATHERS.keys())])
		word = "clear"
	weather = word
	_shine()


func _set_wind(w: float) -> void:
	wind = clampf(w, 0.0, 1.0)
	_shine()


func _set_snow(much: float) -> void:
	snow = clampf(much, 0.0, 1.0)
	_lie()


func _lie() -> void:
	for m in flock:
		m.set_shader_parameter("wet", wet)
		m.set_shader_parameter("silver", _v(Color(now.get("glow", Color.WHITE)) * 0.75 * _moonlit()))
		m.set_shader_parameter("snow", snow)
		m.set_shader_parameter("night", float(now.get("moon", 0.0)))
		m.set_shader_parameter("dusk", last_light(now) if now.has("moon") else 0.0)


func _set_calm(on: bool) -> void:
	calm = on
	_shine()


## A whole day goes by in so many seconds; 0: the hour stands.
func pass_time(seconds: float) -> void:
	day_seconds = seconds


## How strong the wind blows with this weather, 0 to 1.
func blows() -> float:
	var w := clampf(wind + float(WEATHERS[weather].get("wind", 0.0)), 0.0, 1.0)
	return w * 0.3 if calm else w


# --- lamps --------------------------------------------------------------------------------------------------------------------------------

## All lights of the place go out or come on: lanterns, windows, ovens, lampions, the far windows too. seconds: one after the other in so long. from: x where it begins.
func lamps_on(on: bool, seconds: float = 0.0, from: float = NAN) -> void:
	lights.turn(on, seconds, from)


## Only those round a spot. -> how many there are
func lamps_near(at: Vector2, reach: float, on: bool, seconds: float = 0.0) -> int:
	var these := lights.near(at, reach)
	if not these.is_empty():
		lights.turn(on, seconds, at.x, these)
	return these.size()


func add_lamp(at: Vector2, reach: float, number: int, strong: float = 1.0) -> void:
	lamps.append(Vector3(at.x, at.y, reach))
	lamp_own.append(Vector2(number, strong))


## How much the lamps are needed now, 0 to 1: at night all, at noon none, and in a dark rain people light some.
func lamplight() -> float:
	return maxf(float(now.lamps), 0.62 * float(WEATHERS[weather].get("dark", 0.0)))


## How strong lamp i shines now: by the hour, by its own size, and whether it burns.
func lamp_power(i: int) -> float:
	return lamplight() * lamp_own[i].y * lights.power(int(lamp_own[i].x))


# --- light --------------------------------------------------------------------------------------------------------------------------------

## The light on a figure that stands there. With kit paint:  var l := place.light_at(at);  skin.light(l.key, l.rim, l.way, l.shade)
func light_at(at: Vector2) -> Dictionary:
	var key: Color = now.people
	var rim: Color = now.rim
	var shade: Color = now.people_shade
	var shut: float = WEATHERS[weather].get("shut", 0.0)
	key = key.lerp(Color(0.80, 0.86, 0.92) * (0.45 + 0.4 * float(now.high)) if now.moon < 0.5 else key, shut * 0.6)
	var way := Vector2(0.8 * lit_from, -0.5)
	var best := 0.0
	for i in lamps.size():
		var l := lamps[i]
		var d := at.distance_to(Vector2(l.x, l.y))
		var much := (1.0 - clampf(d / l.z, 0.0, 1.0)) * minf(lamp_power(i), 1.0)
		if much > best:
			best = much
			way = Vector2(0.8 * lit_from, -0.5).lerp((Vector2(l.x, l.y) - at + Vector2(0, -60)).normalized(), clampf(much * 1.6, 0.0, 1.0))
	var warm := Color(1.0, 0.76, 0.44)
	var night := float(now.moon) * (1.0 - shut)
	key = key.lerp(Color(now.key) * WldSee.bright(key) / maxf(WldSee.bright(now.key), 0.01) * 0.96, 0.80 * night)      # by night the light on them has the colour of the moon on the trees, not a white of its own
	var silver := _moonlit()
	key = key * (1.0 - 0.20 * silver)                                            # before a moonlit mist they are darker, and the rim holds them
	key = key * (1.0 - 0.24 * last_light(now) * (1.0 - shut))                    # and before the pale mist of dusk too
	key.a = 1.0
	shade = shade.lerp(shade * tone, 0.55)                                       # and the ground throws its own colour up into their shadows
	warm = warm * (WldSee.bright(key) * 1.02 / WldSee.bright(warm))                # a little brighter than the moon, else a lamp would darken who stands under it
	warm = warm * (1.0 + 0.03 * float(now.moon) * (1.0 - silver))                  # by night whoever stands at an oven, a window or a lantern is the brightest thing there
	return {"key": key.lerp(warm, best * 0.66), "rim": (rim * (1.0 + 0.5 * float(now.moon) + 0.6 * silver)).lerp(Color(1.0, 0.76, 0.40), clampf(best * 1.4, 0.0, 1.0)), "way": way.normalized(), "shade": shade.lerp(Color(0.72, 0.56, 0.52), best * 0.35), "wind": blow_at(at.x)}


## 1 in a night in which the moon stands in the mist behind the people (mist: moonlit in place.txt), 0 by day and elsewhere.
func _moonlit() -> float:
	return float(now.get("moon", 0.0)) * (1.0 - float(WEATHERS[weather].get("shut", 0.0))) if String(book.data.get("mist", "dark")) == "moonlit" else 0.0


## Wind in body heights a second and second, for PntSkin.air(): the same waves that go through the grass.
func blow_at(x: float) -> Vector2:
	return Vector2(blows() * (2.0 + 5.0 * maxf(gust(x, clock), -0.25)), 0.0)


## The long waves of the wind, -1 to 1. The same sum: gust() in wld_light.gdshaderinc.
static func gust(x: float, clock_: float) -> float:
	return (sin(x * 0.0021 - clock_ * 1.3) + 0.6 * sin(x * 0.0047 - clock_ * 2.1 + 1.7) + 0.35 * sin(x * 0.0113 - clock_ * 3.4 + 0.6)) * 0.52


## The colour of the ground, as light: its hue at the usual brightness.
func _tone() -> void:
	var word := String(book.data.get("tone", ""))
	if word != "":
		var c := Color(word)
		var k := maxf(WldSee.bright(c), 0.05)
		tone = Color(1, 1, 1).lerp(Color(c.r / k, c.g / k, c.b / k), 0.6)


func _shine() -> void:
	if now.is_empty() or book == null:
		return
	var w: Dictionary = WEATHERS[weather]
	var shut: float = w.get("shut", 0.0)
	var dark: float = w.get("dark", 0.0)
	var gray: Color = Color(now.shade).lerp(Color(now.key), 0.45)
	var key: Color = Color(now.key).lerp(gray, shut * 0.75) * lerpf(now.key_power, 0.86, shut * 0.8)
	var rainy := RAINY * (WldSee.bright(now.key) * float(now.key_power) / WldSee.bright(RAINY))
	key = key.lerp(rainy * 0.56, dark)                                          # half of the sun, and gray blue
	var shade: Color = Color(now.shade).lerp(gray, shut * 0.4) * float(now.shade_power)
	shade = shade.lerp(rainy * 0.44, dark * 0.8)
	var haze: Color = Color(now.haze).lerp(Color(now.middle).lerp(now.cloud_shade, 0.35), shut * 0.55)
	haze = haze.lerp(rainy * 0.62, dark * 0.75)
	if w.has("snow"):                                                           # snow light: pale, cold, from everywhere
		var pale := Color(0.80, 0.87, 0.96) * clampf(WldSee.bright(now.key) * float(now.key_power), 0.3, 1.0)
		key = key.lerp(pale, 0.7)
		shade = shade.lerp(pale * 0.72, 0.55)
		haze = haze.lerp(pale * 0.93, 0.6)
	mist_colour = haze
	for m in flock:
		m.set_shader_parameter("key", _v(key))
		m.set_shader_parameter("shade", _v(shade))
		m.set_shader_parameter("haze_colour", _v(haze))
		m.set_shader_parameter("wind", blows())
		m.set_shader_parameter("glow", lamplight())
		m.set_shader_parameter("rain", float(w.get("rain", 0.0)))
	for m: ShaderMaterial in _haze:
		m.set_shader_parameter("haze", clampf(_haze[m] + float(w.get("haze", 0.0)) * (0.35 + _haze[m]), 0.0, 0.92))
	if _sky != null:
		for word: String in ["sky", "middle", "low", "glow", "cloud", "cloud_shade"]:
			var c: Color = now[word]
			if word.begins_with("cloud"):                                        # bad weather leaves a third of their light and shade
				c = c.lerp(Color(now.cloud).lerp(now.cloud_shade, 0.55).lerp(haze, 0.4), shut * 0.70)
			_sky.set_shader_parameter(word, _v(c.lerp(haze, maxf(dark, 0.6 * float(w.has("snow"))) * 0.62)))
		_sky.set_shader_parameter("turn", turn_of_sky(hour))
		_sky.set_shader_parameter("moon", float(now.moon))
		_sky.set_shader_parameter("stars", float(now.stars) * (1.0 - shut))
		_sky.set_shader_parameter("cover_up", shut)
		_sky.set_shader_parameter("sun", sun_at())
		_sky.set_shader_parameter("face_of_moon", 1.0 if now.moon > 0.5 else 0.0)
		_sky.set_shader_parameter("disc", 44.0 if now.moon > 0.5 else 36.0)
	for m in _waters:
		m.set_shader_parameter("deep", _v(Color(now.sky).lerp(now.shade, 0.5).darkened(0.35)))
		m.set_shader_parameter("glint", _v(Color(now.glow)))
		m.set_shader_parameter("sun_x", sun_at().x)
	for m in shores:
		m.set_shader_parameter("glint", _v(Color(now.glow)))
	for m in _waters:
		m.set_shader_parameter("sparkle", (1.0 - shut) * clampf(1.15 - float(now.high) * 0.7, 0.3, 1.0))
	if _glow != null:
		_glow.set_shader_parameter("power", lamplight())
		_glow.set_shader_parameter("sun", sun_at() + Vector2(0, -160))
		_glow.set_shader_parameter("sun_colour", _v(now.glow))
		_glow.set_shader_parameter("shafts", (1.0 - shut) * lerpf(0.30 * clampf(1.05 - float(now.high), 0.12, 1.0), 0.10, now.moon))
		_glow.set_shader_parameter("still", 1.0 if calm else 0.0)
	if _smoke != null:
		_smoke.set_shader_parameter("mist", clampf(float(w.get("mist", 0.0)) + 0.5 * clampf(0.6 - float(now.high), 0.0, 0.6), 0.0, 1.0) * 0.6)
	if _air != null:
		var kind: int = w.get("bits", -1)
		(_air.get_meta("node") as CanvasItem).visible = kind >= 0
		_air.set_shader_parameter("kind", maxi(kind, 0))
		_air.set_shader_parameter("power", float(w.get("much", 0.0)))
		_air.set_shader_parameter("wind", blows())
		var c := {0: [Color(now.glow), Color(now.key)], 1: [haze.lightened(0.45), haze.lightened(0.6)], 2: [haze.lightened(0.85), haze.lightened(0.6)], 3: [Color("c98a3a") * Color(now.key), Color("8f9a42") * Color(now.key)], 4: [Color("e8f08a"), Color("bdf09a")]}
		_air.set_shader_parameter("colour", _v(c[maxi(kind, 0)][0]))
		_air.set_shader_parameter("colour_2", _v(c[maxi(kind, 0)][1]))
	if _veil != null:
		var night := float(now.moon) * (1.0 - shut)
		var lit_mist := _moonlit() > 0.0
		var v: Color = haze.darkened(0.54 * night)                                    # by night the mist behind the people is dark, so that they are lighter than it
		if lit_mist:                                                                  # or the moon stands in it, and they are dark before it with a rim of silver
			v = haze.lerp(Color(now.glow), 0.95 * night)
		var last := last_light(now)                                                   # in the evening it climbs out of the water, and stays until the moon takes over
		var low := maxf((1.0 - smoothstep(0.02, 0.30, float(now.high))) * (1.0 - float(now.moon)) * 0.11, last * 0.19)
		if not lit_mist:
			v = v.lerp(Color(now.glow), maxf(low * 4.2, last * 0.85))                    # and the last sun stands in it, so that people are dark before it
		_veil.set_shader_parameter("moonlit", 1.0 if lit_mist else 0.0)
		_veil.set_shader_parameter("colour", Color(v.r, v.g, v.b, clampf(lerpf(0.24 + low, 0.60 if lit_mist else 0.47, night) * veil + float(w.get("haze", 0.0)) * 0.5, 0.0, 0.8)))
		_veil.set_shader_parameter("night", night)
	_lie()
	if life != null:
		life.lit(now)


## 1 while the sun is gone and the moon is not there yet: the hour in which figures and land come closest in tone.
static func last_light(now_: Dictionary) -> float:
	return smoothstep(0.02, 0.22, float(now_.stars)) if float(now_.moon) < 0.5 else 0.0


## 0: the clouds of the day, 1: those of evening, night and dawn. They change over slowly while the sun sinks and while it climbs.
static func turn_of_sky(h: float) -> float:
	return maxf(smoothstep(15.4, 18.2, h), 1.0 - smoothstep(6.4, 9.2, h))


## Where sun or moon stand on the picture: they come up from behind the hills and go down behind them, and change places while nobody sees either.
func sun_at() -> Vector2:
	var x := book.num(book.data.get("light", {}), "sun", 0.3) * VIEW.x
	var y := lerpf(560.0, 130.0, now.high)
	if _dusk >= 0.0:
		var by_moon: bool = now.moon > 0.5
		var from := _dusk if by_moon else _dawn
		var long_ := fposmod((_dawn if by_moon else _dusk) - from, 24.0)
		var arc := sin(PI * clampf(fposmod(hour - from, 24.0) / long_, 0.0, 1.0))
		y = UNDER - (UNDER - 130.0) * pow(maxf(arc, 0.0), 1.0 if by_moon else 1.2)
	return Vector2(x if lit_from < 0.0 else VIEW.x - x, y)


## The hours at which the moon takes over from the sun and the other way round, as the table of the day has them.
func _turns() -> void:
	var was: bool = hours.at(0.0).moon > 0.5
	for i in range(1, 481):
		var is_: bool = hours.at(i * 0.05).moon > 0.5
		if is_ and not was:
			_dusk = i * 0.05
		elif was and not is_:
			_dawn = i * 0.05
		was = is_
	if _dawn < 0.0:
		_dusk = -1.0


static func book_way(b: WldBook) -> float:
	return b.pair(b.data.get("light", {}), "from", Vector2(-0.62, -0.66)).x


static func _v(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


# --- every step ---------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if day_seconds > 0.0:
		_set_hour(hour + 24.0 / (day_seconds * 60.0))
	clock += (0.6 if calm else 1.0) / 60.0
	var w: Dictionary = WEATHERS[weather]
	var snow_to := float(w.get("snow", 0.0))
	var wet_to := minf(float(w.get("rain", 0.0)) * 1.25, 1.0)
	if snow != snow_to or wet != wet_to:
		wet = move_toward(wet, wet_to, 1.0 / (60.0 * DRIES))
		snow = move_toward(snow, snow_to, 1.0 / (60.0 * (SNOWS if snow_to > snow else DRIES * 2.0)))
	for n in lights.step():
		lamp_changed.emit(lights.list[n].at, lights.list[n].on)
	_hold_camera()
	strings.step()
	strings_far.step()
	small.step()
	_follow()
	life.step(self)
	_people()
	_give_way()


func _follow() -> void:
	var c := ActWorld.camera
	corner = c.position if c != null and is_instance_valid(c) else corner
	for m in flock:
		m.set_shader_parameter("clock", clock)
	for s: Array in sheets:
		s[0].position = corner
		s[1].set_shader_parameter("scroll", Vector2(corner.x * s[2] + level.along * maxf(s[2], 0.17) + s[4] * clock, corner.y * s[2] - s[3]))
	for n in _fixed:
		n.position = corner
	_sink_near()
	if _veil != null and not is_nan(_floor):
		_veil.set_shader_parameter("foot", _floor - corner.y)
	for m in _waters:
		var far: bool = m.get_meta("far")
		m.set_shader_parameter("scroll", Vector2(corner.x * 0.45, 0.0) if far else Vector2.ZERO)
		if far:
			m.set_shader_parameter("top", float(m.get_meta("top")) - corner.y * float(m.get_meta("depth")))
	_air.set_shader_parameter("scroll", corner)
	for p: Array in _panes:
		p[0].set_shader_parameter("window_power", PackedFloat32Array(p[1].map(func(n: int) -> float: return lights.power(n))))
	var shine := nearest_lamps()
	var count := shine.size()
	while shine.size() < 8:
		shine.append(Vector4.ZERO)
	for m in flock:
		m.set_shader_parameter("lamps", shine)
		m.set_shader_parameter("lamp_count", count)


## The eight lamps that matter most on this picture. The last of them fades before another takes its turn, so that no light jumps.
func nearest_lamps() -> PackedVector4Array:
	var out := PackedVector4Array()
	var mid := corner + VIEW * 0.5
	var all: Array = []
	for i in lamps.size():
		var power := lamp_power(i)
		var far := maxf(absf(lamps[i].x - mid.x) - VIEW.x * 0.5, 0.0)
		if power > 0.004 and far < lamps[i].z:
			all.append([absf(lamps[i].x - mid.x) - 260.0 * lamp_own[i].y, i, power])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var end: float = all[8][0] if all.size() > 8 else INF
	for a: Array in all.slice(0, 8):
		var l := lamps[a[1]]
		out.append(Vector4(l.x, l.y, l.z, a[2] * 0.95 * clampf((end - a[0]) / 160.0, 0.0, 1.0)))
	return out


## What stands before the eye frames the picture: whole at both sides, sunk under the lower edge in the middle, and never where there is water or nothing under it.
func _sink_near() -> void:
	if _near.is_empty():
		return
	var out := PackedVector4Array()
	for c: Array in _near.clumps:
		var first: float = fposmod(c[0] * side - (corner.x + level.along) * _near.depth, _near.wide) - _near.wide
		for k in 3:
			var x: float = first + k * _near.wide
			if x > -c[1] - EDGE and x < VIEW.x + c[1] + EDGE and out.size() < 6:
				out.append(Vector4(x, c[1] + 40.0, (c[2] + 60.0) * near_sinks(x, c[1]), 0.0))
	_near.m.set_shader_parameter("clump_count", out.size())
	while out.size() < 6:
		out.append(Vector4.ZERO)
	_near.m.set_shader_parameter("clumps", out)


## 0: a clump at this x of the picture stands whole, 1: it is gone.
func near_sinks(x: float, half: float) -> float:
	var there := corner.x + x
	var near_ := INF
	for o in _open:
		near_ = minf(near_, maxf(o.x - there, there - o.y) - half)
	return maxf(1.0 - smoothstep(VIEW.x * 0.20, VIEW.x * 0.33, absf(x - VIEW.x * 0.5)), 1.0 - smoothstep(0.0, 160.0, near_))


## Where there is no ground to stand on: gaps and water, from and to.
func _find_open() -> void:
	for i in range(0, level.wide, 16):
		if ground.top(i) >= WldGround.NOTHING or ground.water(i) < WldGround.NOTHING:
			if not _open.is_empty() and _open[-1].y == i:
				_open[-1].y = i + 16
			else:
				_open.append(Vector2(i, i + 16))


## A front thing with somebody behind it fades, and comes back when he has gone.
func _give_way() -> void:
	for f in fronts:
		if f.box.size.y < LOW:
			continue
		var hides := false
		for a in ActWorld.actors:
			if a.is_visible_in_tree() and f.box.intersects(Rect2(a.position - Vector2(a.size), Vector2(a.size.x * 2, a.size.y))):
				hides = true
				break
		var to: float = move_toward(f.now, SEEN if hides else 1.0, (1.0 - SEEN) / (60.0 * (FADES if hides else RETURNS)))
		if to != f.now:
			f.now = to
			f.m.set_shader_parameter("fade", to)


## On high ground there would be a third of the picture full of earth: the camera may not go so low there. It keeps the camera's own `limits`, if a game has set some.
func _hold_camera() -> void:
	var c := ActWorld.camera
	if lift <= 0.0 or not c is ActCamera or c.target == null or not c.rooms.is_empty() or ActWorld.maps.size() > 1:
		return
	if c.limits.has_area() and c.limits != _held:
		return
	var x := clampf(c.target.position.x, 0.0, level.wide)
	var sum := 0.0
	var many := 0
	for k in range(-6, 7):
		var y := ground.top(x + k * 60.0)
		if y < WldGround.NOTHING:
			sum += y
			many += 1
	var here := sum / many if many > 0 else _floor
	if is_nan(here):
		return
	_floor = here if is_nan(_floor) or absf(here - _floor) > 700.0 else lerpf(_floor, here, 0.06)
	var a := ground.area()
	var feet := ActCamera.FEET * VIEW.y / ActCamera.LINES + lift
	var low := clampi(int(_floor - feet + VIEW.y), int(VIEW.y) + a.position.y, a.end.y)
	_held = Rect2i(a.position, Vector2i(a.size.x, low - a.position.y))
	c.limits = _held


## The place lights everybody who has a painted skin.
func _people() -> void:
	for i in ActWorld.actors.size():
		var a := ActWorld.actors[i]
		if (Engine.get_physics_frames() + i) % 4 != 0 or a.skin == null or not a.skin.has_method("light"):
			continue
		var l := light_at(a.position - Vector2(0, a.size.y * 0.6))
		if a.size.y < SMALL and float(now.moon) > 0.5:                                # what is small gets lost in the dark: a stronger, paler rim holds it
			l.rim = Color(l.rim).lerp(Color(1.25, 1.22, 1.10), 0.75)
			l.key = Color(l.key) * 1.30
		elif float(now.moon) > 0.5:                                                   # rust, plum and a red skirt are nearly as dark as the night itself
			l.rim = Color(l.rim) * 1.25
			l.key = Color(l.key) * MORE_BY_NIGHT
		a.skin.call("light", l.key, l.rim, l.way, l.shade)
		if "wind" in a.skin:
			a.skin.set("wind", l.wind / 3600.0)


# --- building -----------------------------------------------------------------------------------------------------------------------------

func _build(of_seed: int) -> void:
	add_child(ground)
	if book.data.has("sky"):
		_build_sky(book.data.sky)
	var water_after: String = book.data.get("water", {}).get("after", "")
	for l: Dictionary in book.list("layers"):
		if not level.layers.is_empty() and not l.get("id") in level.layers:
			if l.get("id") == water_after:                          # the water goes on without it
				_build_water(book.data.water, float(l.get("depth", 0.3)))
				water_after = ""
			continue
		_build_layer(l, water_after)
		if l.get("id") == water_after and water_after != "":
			_build_water(book.data.water, float(l.get("depth", 0.3)))
			water_after = ""
	var maker := WldMaker.new(self, of_seed)
	maker.build()
	maker_glow = maker.glow
	strings_far = WldStrings.make(self, true)
	strings = WldStrings.make(self)
	small = WldSmall.make(self, of_seed)
	maker.shine()
	WldShores.build(self, maker.rng)
	maker.glow.set_shader_parameter("lights", lights.texture)
	_tides()
	_glow = maker.glow
	_smoke = maker.smoke
	_build_veil()
	_build_air(of_seed)
	life = WldLife.new()
	life.begin(self, maker, of_seed)


## Where water stands against the ground: there the earth is dark and wet.
func _tides() -> void:
	var t := PackedVector4Array()
	for w: Dictionary in level.waters.slice(0, 6):
		var from: float = w.from
		var to: float = w.to
		while from < to and ground.top(from) <= w.y:                       # the line of the text may begin deep in the bank: the water itself begins where the ground goes under it
			from += 4.0
		while to > from and ground.top(to) <= w.y:
			to -= 4.0
		t.append(Vector4(from, to, w.y, 1.0))
	var many := t.size()
	t.resize(6)
	for m in flock:
		m.set_shader_parameter("tides", t)
		m.set_shader_parameter("tide_count", many)


func material(shader: String, lit_: bool = true) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://kit/world/%s.gdshader" % shader)
	if lit_:
		flock.append(m)
	return m


## A sheet that covers the picture and stands still before the camera.
func _cover(z: int, m: ShaderMaterial, from: float = -EDGE, to: float = VIEW.y + EDGE) -> Node2D:
	var n := Polygon2D.new()
	n.polygon = PackedVector2Array([Vector2(-EDGE, from), Vector2(VIEW.x + EDGE, from), Vector2(VIEW.x + EDGE, to), Vector2(-EDGE, to)])
	n.material = m
	n.z_as_relative = false
	n.z_index = z
	add_child(n)
	return n


func _build_sky(d: Dictionary) -> void:
	_sky = material("wld_sky")
	var size := book.pair(d, "size", Vector2(2048, 640)) * book.num(d, "scale", 1.0)
	_sky.set_shader_parameter("bands", book.texture(String(d.get("file", "sky.webp")), true))
	var own: Dictionary = d.get("rooms", {})
	if d.has("evening") or own.has(room):
		_sky.set_shader_parameter("evening", book.texture(String(own.get(room, d.get("evening"))), true))
		_sky.set_shader_parameter("two", 1.0)
	_sky.set_shader_parameter("size", size)
	_sky.set_shader_parameter("side", side)
	sheets.append([_cover(Z.sky, _sky), _sky, 0.03, book.num(d, "y", 0.0), -book.num(d, "drift", 0.0)])


func _build_layer(d: Dictionary, before_water: String) -> void:
	var files: Array = d.get("files", [])
	if files.is_empty():
		return
	var m := material("wld_layer")
	var paint := book.row(files)
	if paint == null:
		return
	var scale_ := book.num(d, "scale", 1.0)
	var depth := book.num(d, "depth", 0.5)
	m.set_shader_parameter("paint", paint)
	m.set_shader_parameter("light", book.light_of(files[0]))
	var size := book.pair(d, "size", Vector2(paint.get_size()) * book.smaller) * scale_
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("sway", book.num(d, "wind", 0.0))
	m.set_shader_parameter("side", side)
	m.set_shader_parameter("dim", 0.62 if depth > 1.0 else 1.0)
	_haze[m] = book.num(d, "haze", 0.0)
	var w := PackedVector4Array()
	for g: Array in d.get("glows", []).slice(0, WldBook.PARTS):
		w.append(Vector4(g[0] + g[2] * 0.5, g[1] + g[3] * 0.5, g[2] * 0.5, g[3] * 0.5) * scale_)
	m.set_shader_parameter("window_count", w.size())
	if not w.is_empty():
		var own := []
		for k in w.size():
			own.append(lights.add(Vector2(level.wide * fposmod(k * 0.618 + depth * 3.0, 1.0), level.base - 400.0), "far"))
		_panes.append([m, own])
	while w.size() < WldBook.PARTS:
		w.append(Vector4.ZERO)
	m.set_shader_parameter("windows", w)
	var y := book.num(d, "y", 0.0)
	var high := size.y
	var z: int = Z.near if depth > 1.0 else (Z.far if before_water != "" else Z.layers)
	var up := level.high * depth if depth < 1.0 else 0.0
	if not d.get("clumps", []).is_empty():
		_near = {"m": m, "wide": size.x, "depth": depth, "clumps": d.clumps.map(func(c: Array) -> Array: return [c[0] * scale_, c[1] * scale_, c[2] * scale_])}
	var n := _cover(z, m, y - 60.0, y + high + up)
	sheets.append([n, m, depth, y, 0.0])


func _build_water(d: Dictionary, depth: float) -> void:
	_copy(Z.mirror)
	var m := material("wld_water")
	var top := book.num(d, "y", 650.0)
	m.set_shader_parameter("bands", _bands())
	m.set_shader_parameter("rings", _no_rings())
	m.set_meta("far", true)
	m.set_meta("top", top)
	m.set_meta("depth", depth)
	_waters.append(m)
	_fixed.append(_cover(Z.water, m, top - 20.0))


func _copy(z: int) -> void:
	var b := BackBufferCopy.new()
	b.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	b.z_as_relative = false
	b.z_index = z
	add_child(b)


func _bands() -> ImageTexture:
	return book.texture(String(book.data.get("sky", {}).get("file", "brush.webp")), true)


static func _no_rings() -> PackedVector4Array:
	var out := PackedVector4Array()
	out.resize(WldLife.RINGS)
	return out


## A pool in the play: it lies before the figures, so they wade in it and stand in its mirror.
func pool(w: Dictionary) -> ShaderMaterial:
	if _waters.all(func(m: ShaderMaterial) -> bool: return m.get_meta("far")):
		_copy(Z["pool copy"])
	var m := material("wld_water")
	m.set_shader_parameter("bands", _bands())
	m.set_shader_parameter("far", 0.0)
	m.set_shader_parameter("top", w.y)
	m.set_shader_parameter("soft", float(WldShores.spans(ground).any(func(s: Dictionary) -> bool: return s.water == w.y)))
	m.set_shader_parameter("rings", _no_rings())
	m.set_meta("far", false)
	var cuts := PackedVector2Array()                          # where a bank ends under a deck: no straight cut there
	for x in range(int(w.from) + 1, int(w.to) + 1):
		if absf(minf(ground.top(x), level.deep + 400) - minf(ground.top(x - 1), level.deep + 400)) > 60.0 and minf(ground.top(x), ground.top(x - 1)) < w.y + 2.0 and cuts.size() < 8:      # a step of the bed under water is no bank
			var way := 1.0 if ground.top(x) > ground.top(x - 1) else -1.0
			var ends := WldMaker.bank_end(ground, x, way)
			cuts.append(Vector2(ends - way * (LAPS if ends == float(x) else 0.0), way))         # at an open bank the water laps a little over the painted face, so that no gap is seen where the face leans back
	var v := PackedVector2Array()
	var uv := PackedVector2Array()                            # y: px over the lower rim, where the water goes over softly into its bed
	for x in range(int(w.from), int(w.to) + 1, 16):
		var deep := float(ground.top(x))
		var laps := true
		if deep < w.y - 2.0:                                  # the bank: no water, but for the hand that laps over its face
			laps = false
			for c in cuts:
				laps = laps or (x - c.x) * c.y > -16.0 and absf(x - c.x) < LAPS + 16.0
			deep = level.deep + EDGE if laps else w.y - 14.0
		var over := minf(w.y - 8.0, deep)
		var under := minf(deep + (WADES if deep > w.y else 8.0), level.deep + EDGE) if laps else over      # dry earth gets no strip at all, or waves would lie on it
		var bed := 0.0 if under < level.deep + EDGE else 400.0
		v.append_array([Vector2(x, over), Vector2(x, under)])
		uv.append_array([Vector2(0, bed + under - over), Vector2(0, bed)])
	var index := PackedInt32Array()
	for i in range(0, v.size() - 2, 2):
		index.append_array([i, i + 2, i + 3, i, i + 3, i + 1])
	var white := PackedColorArray()
	white.resize(v.size())
	white.fill(Color.WHITE)
	var n := WldMaker.mesh(v, uv, white, index, m, null, Z.pool)
	m.set_shader_parameter("cut_count", cuts.size())
	cuts.resize(8)
	m.set_shader_parameter("cuts", cuts)
	add_child(n)
	_waters.append(m)
	return m


func _build_veil() -> void:
	_veil = ShaderMaterial.new()
	_veil.shader = Shader.new()
	_veil.shader.code = VEIL
	_fixed.append(_cover(Z.veil, _veil))


func _build_air(of_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = of_seed
	var v := PackedVector2Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var index := PackedInt32Array()
	for i in 420:
		var own := Color(rng.randf(), rng.randf(), rng.randf(), rng.randf())
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			v.append(q)
			uv.append(q)
			c.append(own)
		for k: int in [0, 1, 2, 0, 2, 3]:
			index.append(i * 4 + k)
	_air = ShaderMaterial.new()
	_air.shader = load("res://kit/world/wld_air.gdshader")
	flock.append(_air)
	var n := WldMaker.mesh(v, uv, c, index, _air, null, Z.air)
	add_child(n)
	_fixed.append(n)
	_air.set_meta("node", n)
