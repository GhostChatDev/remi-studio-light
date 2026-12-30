class_name ShootBot
extends RefCounted
## Plays the roof with the buttons of a player: runs from mark to mark (the digits in GameData.ROOM), jumps gaps and steps, stops for whoever warns or
## stands in its way, points eight ways and shoots, ducks under flat sparks and jumps over what comes along the ground, and fights the big one.
##   bot = ShootBot.new(room)             on a roof without digits: ShootBot.new(room, places where it comes by). Keep it in a variable of the script: the hero only borrows it
##   room.hero.control = bot.think

const AHEAD: int = 34                  # steps it thinks ahead when it looks for a way out
const WAYS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(0, 1)]

var room: GameRoom
var marks: Array[Vector2] = []
var at: int = 0                        # the mark it goes to
var seen: Dictionary = {}              # states and moves of the hero so far -> the first step
var steps: int = 0
var tall: float                        # of the hero: all lengths here are parts of it
var _jumped: int = 99
var _tried: int = 0
var _keep: int = 0                     # steps it still does what it decided
var _does: int = 0


func _init(of: GameRoom, by: Array[Vector2] = []) -> void:
	room = of
	tall = room.hero.size.y
	for n in range(1, 10):
		if room.map.spawns.has(str(n)):
			marks.append(room.map.spawn(str(n)))
	marks.append_array(by)
	marks.append(room.goal)
	while at < marks.size() - 1 and marks[at].x < room.hero.position.x:      # begun again before the big one
		at += 1


func think() -> int:
	var out := fights()
	return out if out >= 0 else _go(room.hero)


## What to press against whoever is there; -1: nobody is, or nothing would hit.
func fights() -> int:
	var hero := room.hero as GameGunner
	steps += 1
	_jumped += 1
	for what: String in [hero.st] + hero.did.keys():
		if not seen.has(what):
			seen[what] = steps
	if _keep > 0:
		_keep -= 1
		return _does | (ActInput.JUMP if _jumped < 20 and hero.vel.y < 0.0 else 0)
	var out := _way_out(hero)
	if out >= 0:
		return out
	var foe := _foe_near(hero)
	return _fight(hero, foe) if foe != null else -1


## Runs on to the next mark.
func _go(hero: GameHero) -> int:
	while at < marks.size() - 1 and hero.on_floor and absf(marks[at].x - hero.position.x) < tall * 0.4 and absf(marks[at].y - hero.position.y) < 4.0:
		at += 1
		_tried = 0
	_tried += 1
	if at > 0 and hero.on_floor and _tried > 300:
		at -= 1
		_tried = 0
	var way := marks[at] - hero.position
	var side := signi(roundi(way.x / (tall * 0.12)))
	return _walk(hero, side, way)


func _walk(hero: GameHero, side: int, way: Vector2) -> int:
	var bits := ActInput.RIGHT if side > 0 else (ActInput.LEFT if side < 0 else 0)
	if hero.on_floor:
		var blocked := side != 0 and hero.wall_near(side, int(tall * 0.2))
		var gap := side != 0 and not hero.ground_ahead(side, int(tall * 0.2)) and (way.y < tall * 0.3 or absf(way.x) > tall * 2.0)
		if _jumped > 8 and (blocked or gap or (way.y < tall * -0.3 and absf(way.x) < tall * 1.6)):
			_jumped = 0
	elif hero.vel.y > tall * 0.02 and absf(way.x) > tall * 1.5 and hero.air_dashes > 0 and hero.position.y > marks[at].y - 10.0 and not hero.ground_ahead(side, int(tall * 0.5)):
		return bits | ActInput.DASH
	return bits | (ActInput.JUMP if _jumped < 24 and (_jumped < 2 or hero.vel.y < 0.0) else 0)


# --- what flies at him ------------------------------------------------------------------------------------------------------------

## What to press now so that nothing hits, or -1: nothing would.
func _way_out(hero: GameHero) -> int:
	if ActShots.current == null or hero.hurt.safe > 12:
		return -1
	var danger: Array = ActShots.current.list.filter(func(s: Dictionary) -> bool: return s.team == ActBox.FOE and s.at.distance_to(hero.middle()) < s.v.length() * AHEAD + tall * 1.5)
	var runs: Array = room.foes.filter(func(f: Variant) -> bool: return is_instance_valid(f) and f.st == "attack" and f.pattern.get("type") == "charge")
	var big: Variant = room.get("boss")
	if is_instance_valid(big) and big.st in ["warn", "attack"] and big.pattern.get("type") == "leap":      # away from where it comes down
		var from: float = hero.position.x - big.mem.goal.x
		var to := 1 if hero.position.x >= big.position.x else -1
		var shut := _shut(hero, to)
		if not shut and absf(from) < tall * 2.6:
			return ActInput.RIGHT if to > 0 else ActInput.LEFT
		if shut and big.st == "attack" and big.t > 3:                      # in the corner: through below it
			return (ActInput.LEFT if to > 0 else ActInput.RIGHT) | (ActInput.DASH if big.t % 8 < 4 and hero.st != "dash" else 0)
	if danger.is_empty() and runs.is_empty():
		return -1
	if hero.on_floor:
		var stand := _hit_in(hero, danger, runs, "stay")
		if stand > AHEAD:
			return -1
		if hero.st == "crouch" and _hit_in(hero, danger, runs, "duck") > AHEAD:
			return ActInput.DOWN | _tap()
		if stand > 16:                         # not yet: a player waits for it too
			return -1
		if _hit_in(hero, danger, runs, "duck") > AHEAD:
			return ActInput.DOWN | _tap()
		var best := ""
		var longest := stand
		for how: String in ["jump", "jump_right", "jump_left", "left", "right"]:
			var n := _hit_in(hero, danger, runs, how)
			if n > longest:
				longest = n
				best = how
		if best == "":
			return -1
		if best.begins_with("jump"):
			_jumped = 0
		_does = ActInput.RIGHT if best.ends_with("right") else (ActInput.LEFT if best.ends_with("left") else 0)
		_keep = 14 if best.begins_with("jump") else 6
		return _does | (ActInput.JUMP if best.begins_with("jump") else 0)
	return -1


## A wall, an edge or the end of the arena is near on that side.
func _shut(hero: GameHero, side: int) -> bool:
	var x := hero.position.x + side * tall * 1.6
	return hero.wall_near(side, int(tall * 1.6)) or not hero.ground_ahead(side, int(tall)) or x > room.arena.end.x or x < room.arena.position.x


## Steps until something hits him if he does this; more than AHEAD: nothing does.
func _hit_in(hero: GameHero, danger: Array, runs: Array, how: String) -> int:
	var f := hero.feel
	var high := f.crouch_height if how == "duck" else hero.size.y
	var p := hero.position
	var up := -f.speed_for(f.jump_height) if how.begins_with("jump") else 0.0
	var side := 1.0 if how.ends_with("right") else (-1.0 if how.ends_with("left") else 0.0)
	var shots := danger.map(func(s: Dictionary) -> Array: return [s.at, s.v, s.pull, s.size])
	for i in AHEAD:
		p.x += side * f.run_speed
		p.y = minf(p.y + up, hero.position.y)
		up += f.gravity() * (1.0 if up < 0.0 else f.fall_ratio)
		var body := Rect2(p.x - hero.size.x * 0.5 - 3, p.y - high, hero.size.x + 6, high).grow(1.0)
		for s: Array in shots:
			s[1].y += s[2]
			s[0] += s[1]
			if body.intersects(Rect2(s[0] - Vector2.ONE * s[3] * 0.5, Vector2.ONE * s[3])):
				return i
		for r: ActFoe in runs:
			var b := Rect2(r.box())
			b.position.x += r.facing * float(r.pattern.speed) * (i + 1)
			if body.intersects(b.grow(2.0)):
				return i
	return AHEAD + 1


# --- who is in the way ------------------------------------------------------------------------------------------------------------

func _tap() -> int:
	return ActInput.ATTACK if steps % 8 < 3 else 0


## Somebody on the picture whom he can point at, or who can hurt him.
func _foe_near(hero: GameHero) -> ActFoe:
	var best: ActFoe = null
	var far := tall * 4.6
	for f: Variant in room.foes + ([room.get("boss")] if room.get("boss") != null else []):
		if is_instance_valid(f) and not f.st in ["dead", "sleep"] and f.on_picture():
			var way: Vector2 = f.middle() - hero.middle()
			if way.length() < far and way.x > -tall * 3.0:
				far = way.length()
				best = f
	return best


func _fight(hero: GameGunner, foe: ActFoe) -> int:
	var way := foe.middle() - hero.middle()
	var side := 1 if way.x >= 0.0 else -1
	var boss := foe is ActBoss
	if boss and hero.on_floor and absf(way.x) < tall * 2.4 and not _shut(hero, -side):          # from too near nobody sees what comes
		return ActInput.LEFT if side > 0 else ActInput.RIGHT
	if hero.on_floor:
		for w in WAYS.slice(0, 3):
			var to := Vector2i(w.x * side, w.y)
			if _meets(hero, foe, to):
				var bits := (ActInput.UP if to.y < 0 else 0)
				bits |= (ActInput.RIGHT if to.x > 0 else (ActInput.LEFT if to.x < 0 else 0)) if to.y != 0 or hero.facing != side else 0
				if boss and hero.charge > 0 and hero.charge < 40:      # the big one is worth holding for
					return bits | ActInput.ATTACK
				if boss and steps % 150 < 45:
					return bits | (ActInput.ATTACK if steps % 150 > 2 else 0)
				return bits | _tap()
	if absf(way.y) > tall * 0.8 and absf(way.x) > tall * 0.4 and foe.flies():          # under it
		return _walk(hero, side, Vector2(way.x, 0))
	if hero.on_floor and not boss and way.y < -tall * 0.5 and absf(way.x) < tall * 3.0 and _jumped > 40:      # it stands higher: up, and at the top forward
		_jumped = 0
	if not hero.on_floor and _meets(hero, foe, Vector2i(side, 0)):
		return _tap() | (ActInput.RIGHT if side > 0 else ActInput.LEFT if hero.facing != side else 0)
	return _walk(hero, side, Vector2(way.x, 0))


## Whether a shot that way would meet it before a wall.
func _meets(hero: GameHero, foe: ActFoe, to: Vector2i) -> bool:
	var from := hero.position - Vector2(0, roundi(hero.size.y * 0.6))
	var target := foe.box().grow(2)
	for i in 34:
		var p := from + Vector2(to).normalized() * i * 11.0
		if target.has_point(Vector2i(p)):
			return true
		if i > 2 and ActWorld.solid(Rect2i(Vector2i(p) - Vector2i(3, 3), Vector2i(6, 6))):
			return false
	return false
