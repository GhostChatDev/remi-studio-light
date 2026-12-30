class_name CmbDoll
extends RefCounted
## Gray pictures until there are painted ones: the hero as ActDoll, foes as gray people who stagger, fly, lie and get up, and the small moth.
##   CmbDoll.hero(self)   CmbDoll.foe(self)          inside _draw() of a CmbHero or CmbFoe; both do it by themselves while they have no skin
## A foe goes from pose to pose softly (`_shown` for each foe), so a film of gray people can be judged for its motion.

const HERO: Dictionary = {"skin": Color("#e8c9a8"), "hair": Color("#3b2c2a"), "coat": Color("#c9803a"), "dark": Color("#7c4a2c"), "leg": Color("#46505f"), "blade": Color("#fbf3dc"), "gun": Color("#c9cfda")}
const REST: Array = [6, 24, 46, -14, 50, 14, -14, -16, -10, 0.02]
## Degrees as in ActDoll: lean, front arm, elbow, back arm, elbow, front leg, knee, back leg, knee, hips down.
const POSES: Dictionary = {
	"wait": [10, 40, 70, 24, 80, 22, -24, -20, -20, 0.04],
	"warn": [-16, 168, 34, -40, 60, 30, -26, -30, -12, 0.05],
	"strike": [30, 82, 8, -60, 30, 52, -36, -44, -6, 0.1],
	"after": [38, 24, 20, -50, 30, 50, -44, -40, -14, 0.12],
	"throw": [16, 96, 0, -50, 30, 34, -20, -34, -8, 0.04],
	"hit_high": [-26, 40, 40, 62, 40, 30, -8, -8, -34, 0.03],
	"hit_low": [34, 30, 60, 8, 70, 26, -30, -22, -20, 0.08],
	"flung": [-34, 120, 24, 96, 40, 36, -30, 66, -50, 0.0],
	"slammed": [-10, 150, 10, 170, 14, 10, -20, 30, -40, 0.0],
	"lies": [0, 26, 10, -20, 20, 8, -10, -6, -4, 0.0],
	"kneels": [36, 34, 30, -30, 40, 74, -106, 6, -96, 0.0],
	"dizzy": [14, 10, 20, -4, 26, 16, -22, -18, -26, 0.06],
	"free": [-18, 110, 20, -110, 20, 34, -20, -34, -14, 0.03],
	"guard": [4, 60, 80, 40, 90, 18, -16, -20, -14, 0.03],
}
const CARRY: Dictionary = {"run": -72.0, "jump": -105.0, "apex": -100.0, "fall": -120.0, "land": -60.0, "hurt": 20.0}      # degrees of her blade while she does not strike
const EASE: float = 0.34               # how fast a pose goes into the next one
const SWIFT: float = 0.8               # and when it is struck or strikes


# --- the hero --------------------------------------------------------------------------------------------------------------------------------------

static func hero(h: CmbHero) -> void:
	var s := h.state()
	if h.st == "spin":
		return _turning(h)
	if h.st == "dead":
		return _fallen(h, minf(h.t / 16.0, 1.0))
	if ActDoll.MOVES.has(s.clip):          # without the crescent of ActDoll: the kit feel draws the light of the blade
		return ActDoll._figure(h, ActDoll._pose(s), h.feel.size.y, s.facing, HERO, s.get("flash", false), blade_degrees(h, s), false)
	ActDoll.draw(h, s, Vector2i(h.size.x, h.feel.crouch_height if h.st == "roll" else h.size.y), HERO)
	if _carries(s):
		var hand: Vector2 = points(h).hand - h.drawn_at()
		h.draw_line(hand - _blade_way(h, s) * 2.0, hand + _blade_way(h, s) * h.feel.size.y * ActDoll.LONG, HERO.blade, 2.0 * ActDoll.thick(h.feel.size.y))


## Degrees of her blade in a blow. While she stands on the ground its tip stays above it.
static func blade_degrees(h: CmbHero, s: Dictionary) -> float:
	var way := ActDoll._blade(s)
	if is_nan(way) or not h.on_floor:
		return way
	return _above_floor(way, ActDoll._pose(s), h.feel.size.y, s.facing)


## The way of a blade, turned up until its tip is above the ground on which the body stands.
static func _above_floor(way: float, pose: Array, tall: float, facing: float) -> float:
	var hand: Vector2 = ActDoll._joints(pose, tall, facing).hand
	var least := rad_to_deg(acos(clampf(-hand.y / (tall * ActDoll.LONG) - 0.02, -1.0, 1.0)))
	way = wrapf(way, -180.0, 180.0)
	return way if absf(way) >= least else (-least if way < 0.0 else least)


## Beaten: she goes over backwards and lies on the ground.
static func _fallen(h: CmbHero, part: float) -> void:
	var tall := float(h.feel.size.y)
	var turned_ := -h.facing * PI * 0.5 * part
	h.draw_set_transform_matrix(tipped(turned_, tall, true))
	ActDoll._figure(h, ActDoll._mix(POSES.hit_high, POSES.lies, part), tall, h.facing, HERO, false, NAN, false)
	h.draw_set_transform(Vector2.ZERO)


## A body turned round its middle. On the floor it comes down as far as it lies over, so that its lowest corner stays on the ground.
static func tipped(radians: float, tall: float, on_floor: bool) -> Transform2D:
	var pivot := Vector2(0, -tall * 0.5)
	var down := tall * (0.5 - 0.5 * absf(cos(radians)) - 0.08 * absf(sin(radians))) if on_floor else 0.0
	return Transform2D(radians, pivot + Vector2(0, down)) * Transform2D(0.0, -pivot)


## In all pictures that are no blow she carries it, low and behind her.
static func _carries(s: Dictionary) -> bool:
	return not ActDoll.MOVES.has(s.clip) and s.clip not in ["roll", "ko"]


static func _blade_way(h: CmbHero, s: Dictionary) -> Vector2:
	var way: float = CARRY.get(s.clip, -48.0)
	return ActDoll._way(_above_floor(way, ActDoll._pose(s), h.feel.size.y, s.facing) if h.on_floor else way, s.facing)


## The spin: she turns upright round herself, arms out. The blade gets shorter as it comes towards us and goes behind her on its way back.
static func _turning(h: CmbHero) -> void:
	var tall := float(h.feel.size.y)
	var f := 1.0 if cos(turned(h)) >= 0.0 else -1.0
	var hand := _turn_hand(h)
	var tip_at := _turn_tip(h)
	var behind := sin(turned(h)) < 0.0
	if behind:
		h.draw_line(hand, tip_at, (HERO.blade as Color).darkened(0.25), 2.0 * ActDoll.thick(tall))
	var arm := 88.0 * absf(cos(turned(h)))
	ActDoll._figure(h, [4, arm, 6, -arm, -6, 26, -30, -26, -14, 0.05], tall, f, HERO, false, NAN, false)
	if not behind:
		h.draw_line(hand, tip_at, HERO.blade, 2.4 * ActDoll.thick(tall))


## Radians the spin has turned; the bands of CmbShow follow the same turn.
static func turned(h: CmbHero) -> float:
	return (h.spin.t * 0.44 + 0.3) * (1.0 if h.facing > 0 else -1.0)


static func _turn_hand(h: CmbHero) -> Vector2:
	var tall := float(h.feel.size.y)
	return Vector2(cos(turned(h)) * tall * 0.3, -tall * 0.66 + sin(turned(h)) * tall * 0.05)


static func _turn_tip(h: CmbHero) -> Vector2:
	var tall := float(h.feel.size.y)
	return Vector2(cos(turned(h)) * tall * 0.98, -tall * 0.62 + sin(turned(h)) * tall * 0.24)


static func points(h: CmbHero) -> Dictionary:
	var s := h.state()
	var tall := float(h.feel.size.y)
	var at := h.drawn_at()
	var j := ActDoll._joints(ActDoll._pose(s), tall, s.facing)
	var out := {"feet": at, "hand": at + j.hand, "base": at + j.hand, "neck": at + j.neck, "hip": at + j.hip, "head": at + j.neck + j.up * tall * 0.1, "foot_r": at + j.foot}
	if h.st == "spin":
		out.merge({"hand": at + _turn_hand(h), "base": at + _turn_hand(h), "tip": at + _turn_tip(h)}, true)
	elif ActDoll.MOVES.has(s.clip):
		var way := blade_degrees(h, s)
		out.tip = at + ActDoll.tip(s, Vector2i(h.size.x, int(tall))) if is_nan(way) else out.hand + ActDoll._way(way, s.facing) * tall * ActDoll.LONG
	else:
		out.tip = out.hand + _blade_way(h, s) * tall * (ActDoll.LONG if _carries(s) else 0.05)
	return out


static func smear_of(h: CmbHero) -> CanvasItem:
	for n in h.get_children():
		if n.get("trail") is CanvasItem:
			return n.get("trail")
	return null


# --- the foes --------------------------------------------------------------------------------------------------------------------------------------

static func foe(f: CmbFoe) -> void:
	if f.st == "dead" and f.t > 14 and f.t / 3 % 2 == 0:
		return
	if f.data.looks == "flitter":
		_flitter(f)
	else:
		_person(f)
	f.draw_set_transform(Vector2.ZERO)
	_bars(f)


static func _colours(f: CmbFoe) -> Dictionary:
	var c: Color = f.data.colour
	if f.st == "warn" and f.t / 4 % 2 == 0:
		c = c.lerp(Color("#ff8a5c"), 0.55)
	return {"skin": c.lightened(0.42), "hair": c.darkened(0.55), "coat": c, "dark": c.darkened(0.3), "leg": c.darkened(0.42), "blade": Color("#e9e4d8"), "gun": Color("#c9cfda")}


static func _person(f: CmbFoe) -> void:
	var h := float(f.size.y)
	var was: Array = f.get_meta("shown", REST)
	var goal := _pose_of(f)
	var quick := f.st in ["stun", "attack"] and f.t < 4 or f.st == "fly" and f.t < 3
	var pose := ActDoll._mix(was, goal, 1.0 if f._flash >= 4 and f.st == "stun" else (SWIFT if quick else EASE))
	f.set_meta("shown", pose)
	var turned := _turn_of(f)
	var shown: float = lerp_angle(f.get_meta("turned", 0.0), turned, 1.0 if f.st in ["move", "warn"] else 0.4)
	f.set_meta("turned", shown)
	f.draw_set_transform_matrix(tipped(shown, h, f.on_floor))
	var blade := _blade_of(f)
	if f.on_floor and not is_nan(blade):
		blade = _above_floor(blade, pose, h, f.facing)
	ActDoll._figure(f, pose, h, f.facing, _colours(f), f._flash >= 4, blade, f.data.looks == "slinger" and f.st in ["warn", "attack"])
	if f.data.looks == "plated":
		_plates(f, pose, h)
	if f.data.looks == "slinger":
		var j := ActDoll._joints(pose, h, f.facing)
		f.draw_colored_polygon([j.neck + Vector2(-0.16 * h, 0.02 * h), j.neck + j.up * h * 0.3, j.neck + Vector2(0.16 * h, 0.02 * h)], (f.data.colour as Color).darkened(0.35))


static func _pose_of(f: CmbFoe) -> Array:
	if f.st == "dead" and f.on_floor:
		return POSES.lies
	match f.st:
		"move", "sleep":
			if absf(f.vel.x) > f.hero_px * 0.004:
				var run := ActDoll._run(fmod(f.paced / (f.size.y * 0.9), 1.0) if signf(f.vel.x) == f.facing else 1.0 - fmod(f.paced / (f.size.y * 0.9), 1.0))
				return ActDoll._mix(run, POSES.wait, 0.45)
			return ActDoll._mix(POSES.wait, REST, 0.3 + 0.3 * sin(f.steps * 0.09))
		"warn": return POSES.warn if f.data.looks != "slinger" else POSES.throw
		"attack": return POSES.strike if f.data.looks != "slinger" else POSES.throw
		"recover": return ActDoll._mix(POSES.after, POSES.wait, smoothstep(0.4, 1.0, float(f.t) / maxf(f.pattern.get("recover", 30), 1.0)))
		"stun": return ActDoll._mix(POSES.hit_high if int(f.held) % 2 == 0 else POSES.hit_low, POSES.wait, smoothstep(0.55, 1.0, float(f.t) / maxf(f.stun_len, 1.0)))
		"fly", "dead": return POSES.slammed if f._down_speed > 0.0 else ActDoll._mix(POSES.flung, POSES.hit_low, 0.5 + 0.5 * sin(f.aired * 2.4))
		"down": return POSES.lies
		"rise": return ActDoll._mix(POSES.kneels, POSES.wait, smoothstep(0.35, 1.0, float(f.t) / CmbFoe.RISE_STEPS))
		"hop": return ActDoll.POSES.jump
		"free": return POSES.free
		"dizzy": return ActDoll._mix(POSES.dizzy, POSES.hit_low, 0.4 + 0.3 * sin(f.steps * 0.13))
	return POSES.wait


## How far the body is turned over, 0 upright: thrown up it lies on the air, thrown far it tumbles, on the ground it lies on its back.
static func _turn_of(f: CmbFoe) -> float:
	var back := -float(f.facing)
	if f.st == "dead" and f.on_floor:
		return back * PI * 0.5
	match f.st:
		"fly", "dead":
			if f._down_speed > 0.0:
				return back * 2.5
			if f._bowls or f.st == "dead":
				return wrapf(back * f.t * 0.26, -PI, PI)
			return back * (1.15 + 0.35 * sin(f.aired * 2.1 + f.vel.y / f.hero_px * 14.0))
		"down": return back * PI * 0.5
		"rise": return back * PI * 0.5 * (1.0 - smoothstep(0.0, 0.4, float(f.t) / CmbFoe.RISE_STEPS))
	return 0.0


## Its weapon, a plain staff: degrees as in ActDoll, NAN for none.
static func _blade_of(f: CmbFoe) -> float:
	if f.data.looks == "slinger":
		return NAN
	match f.st:
		"warn": return 215.0
		"attack": return 95.0
		"recover": return 40.0
		"move", "sleep", "free": return 150.0
		"stun", "dizzy": return -55.0
	return NAN


static func _plates(f: CmbFoe, pose: Array, h: float) -> void:
	var j := ActDoll._joints(pose, h, f.facing)
	var whole := f.plates > 0.0
	var steel := Color("#cfd8e8") if whole else Color("#5b6377")
	if f._flash >= 2 and whole:
		steel = Color("#9fe0ff")
	var side: Vector2 = (j.up as Vector2).orthogonal() * h * 0.13
	f.draw_colored_polygon([j.neck + side * 1.25, j.neck - side * 1.25, j.hip - side * 0.9, j.hip + side * 0.9], steel)
	f.draw_line(j.neck + side * 1.3, j.neck - side * 1.3, steel.darkened(0.35), h * 0.045)
	f.draw_circle(j.neck + j.up * h * 0.1, h * 0.14, steel.darkened(0.15))
	f.draw_line(j.neck + j.up * h * 0.1, j.neck + j.up * h * 0.1 + Vector2(f.facing * h * 0.13, 0), Color("#1d2230"), h * 0.03)
	if not whole:
		f.draw_polyline([j.neck + side * 0.6, (j.neck + j.hip) * 0.5 - side * 0.2, j.hip + side * 0.4], Color("#1d2230"), h * 0.018)


static func _flitter(f: CmbFoe) -> void:
	var c := _colours(f)
	var h := float(f.size.y)
	var body: Color = Color.WHITE if f._flash >= 4 else c.coat
	f.draw_set_transform_matrix(Transform2D(_turn_of(f), Vector2(0, -h * 0.5)))
	var flap := sin(f.steps * 0.55) * (0.2 if f.st in ["fly", "down", "dead", "rise"] else 1.0)
	for side: float in [-1.0, 1.0]:
		f.draw_colored_polygon([Vector2(side * h * 0.1, 0), Vector2(side * h * 0.85, -h * 0.55 * flap - h * 0.15), Vector2(side * h * 0.7, h * 0.12 - h * 0.2 * flap)], Color(c.dark, 0.9))
	f.draw_circle(Vector2.ZERO, h * 0.36, body)
	f.draw_circle(Vector2(f.facing * h * 0.18, -h * 0.05), h * 0.09, Color("#fff4d0") if f.st != "stun" else c.hair)
	f.draw_colored_polygon([Vector2(-f.facing * h * 0.2, h * 0.1), Vector2(-f.facing * h * 0.75, h * 0.3), Vector2(-f.facing * h * 0.15, h * 0.32)], c.dark)


## Health and plates over its head, once it was struck. The plates are squares, so nobody has to know a colour.
static func _bars(f: CmbFoe) -> void:
	if f.st == "dead" or f.data.get("brain", "") == "stand" or f.hp >= int(f.data.hp) and f.plates >= float(f.data.armour):
		return
	var u := f.hero_px / 100.0
	var wide := f.hero_px * 0.4
	var at := Vector2(-wide * 0.5, -f.size.y - 13.0 * u)
	f.draw_rect(Rect2(at - Vector2.ONE * u, Vector2(wide, 3.0 * u) + Vector2.ONE * 2.0 * u), Color(0.05, 0.05, 0.09, 0.8))
	f.draw_rect(Rect2(at, Vector2(wide * clampf(float(f.hp) / int(f.data.hp), 0.0, 1.0), 3.0 * u)), Color("#e8b45a"))
	for i in int(f.data.armour):
		var box := Rect2(at + Vector2(i * 6.0 * u, -8.0 * u), Vector2.ONE * 4.6 * u)
		f.draw_rect(box, Color("#cfe4ff") if i < ceili(f.plates) else Color(0.1, 0.1, 0.16, 0.7))


# --- the companion ---------------------------------------------------------------------------------------------------------------------------------

static func moth(on: CanvasItem, tall: float, steps: int, light: Color, flash: int) -> void:
	var u := tall * 0.01
	var shine := 1.0 + flash * 0.06
	for i in 4:
		on.draw_circle(Vector2.ZERO, u * (22.0 - i * 5.0) * shine, Color(light, 0.07 + 0.03 * i))
	var flap := 0.55 + 0.45 * sin(steps * 0.7)
	for side: float in [-1.0, 1.0]:
		on.draw_colored_polygon([Vector2.ZERO, Vector2(side * 11.0 * flap, -9.0) * u, Vector2(side * 13.0 * flap, -2.0) * u, Vector2(side * 4.0, 2.0) * u], Color("#f6ead0"))
		on.draw_colored_polygon([Vector2.ZERO, Vector2(side * 8.0 * flap, 3.0) * u, Vector2(side * 5.0 * flap, 9.0) * u], Color("#d9bd8c"))
	on.draw_line(Vector2(0, -5.0) * u, Vector2(0, 6.0) * u, Color("#5a4038"), 3.0 * u)
	on.draw_circle(Vector2(0, 5.0) * u, 4.0 * u * shine, light.lightened(0.4))
	for side: float in [-1.0, 1.0]:
		on.draw_line(Vector2(0, -5.0) * u, Vector2(side * 4.0, -11.0) * u, Color("#5a4038"), 1.0 * u)
