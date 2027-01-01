class_name GameBot
extends RefCounted
## Plays the room with the buttons of a player: runs from mark to mark (the digits in GameData.ROOM), jumps when something is in the way or the mark is
## higher, dashes over what a jump does not reach, kicks off walls, and cuts foes until they are gone.
##   bot = GameBot.new(room)              keep it in a variable of the script: the hero only borrows it
##   room.hero.control = bot.think

var room: GameRoom
var marks: Array[Vector2] = []
var at: int = 0                        # the mark it goes to
var seen: Dictionary = {}              # states and moves of the hero so far -> the first step
var steps: int = 0
var tall: float                        # of the hero: all lengths here are parts of it
var _jumped: int = 99                  # steps since the last press
var _aloft: int = 0                   # steps without a floor below it
var _tried: int = 0                    # steps on the way to this mark


func _init(of: GameRoom) -> void:
	room = of
	tall = room.hero.size.y
	for n in range(1, 10):
		if room.map.spawns.has(str(n)):
			marks.append(room.map.spawn(str(n)))
	marks.append(room.goal)


func think() -> int:
	var hero := room.hero
	steps += 1
	for what: String in [hero.st, hero.attack.name if hero.attack != null else hero.st]:
		if not seen.has(what):
			seen[what] = steps
	var foe := _foe_near()
	_aloft = 0 if hero.on_floor else _aloft + 1
	if _aloft > 200:                       # off a wall and at it again for ever: it lets go, and takes a new run from the floor
		return 0
	if foe != null:
		return _fight(hero, foe)
	while at < marks.size() - 1 and hero.on_floor and absf(marks[at].x - hero.position.x) < tall * 0.3 and absf(marks[at].y - hero.position.y) < 4.0:
		at += 1
		_tried = 0
	_tried += 1
	var fell := at > 0 and hero.position.y - maxf(marks[at].y, marks[at - 1].y) > tall      # back to where the way goes up
	if at > 0 and hero.on_floor and (fell or _tried > 240):
		at -= 1
		_tried = 0
	var way := marks[at] - hero.position
	var side := signi(roundi(way.x / (tall * 0.12)))
	var bits := ActInput.RIGHT if side > 0 else (ActInput.LEFT if side < 0 else 0)
	_jumped += 1
	if hero.on_floor:
		var blocked := side != 0 and hero.wall_near(side, int(tall * 0.2))
		var gap := side != 0 and not hero.ground_ahead(side, int(tall * 0.2)) and (way.y < tall * 0.3 or absf(way.x) > tall * 2.0)
		if _jumped > 8 and (blocked or gap or (way.y < tall * -0.3 and absf(way.x) < tall * 1.6)):
			_jumped = 0
	elif way.y < 0.0 and (hero.st == "wall" or (hero.vel.y > 0.0 and way.y < tall * -0.4 and absf(way.x) < tall * 2.2 and hero.wall_near(hero.facing, 2))):
		if _jumped > 8:
			_jumped = 0
	elif hero.vel.y > tall * 0.02 and way.y < tall * 2.0 and absf(way.x) > tall * 1.5 and hero.air_dashes > 0 and not hero.ground_ahead(side, int(tall * 0.5)):
		return bits | ActInput.DASH
	return bits | (ActInput.JUMP if _jumped < 24 and (_jumped < 2 or hero.vel.y < 0.0) else 0)


## The foe to fight now. Below an edge it first climbs up, whoever stands there.
func _foe_near() -> GameFoe:
	var me := room.hero
	for f: Variant in room.foes:
		if is_instance_valid(f) and f.st != "dead":
			var way: Vector2 = f.position - me.position
			if absf(way.x) < tall * 2.4 and absf(way.y) < tall * (2.7 if f.st == "fly" else 0.9) and (me.on_floor or way.y > -4.0 or f.st == "fly"):
				return f
	return null


## Close in and cut, from the last cut up, and when it flies, after it. Steps back in time when it warns and no cut is on its way.
func _fight(hero: GameHero, foe: GameFoe) -> int:
	var dx := foe.position.x - hero.position.x
	var side := ActInput.RIGHT if dx > 0.0 else ActInput.LEFT
	if foe.st == "warn" and foe.t > 14 and hero.st == "stand" and absf(dx) < tall * 1.5:
		return ActInput.LEFT + ActInput.RIGHT - side
	if foe.st == "fly" and hero.on_floor and hero.connected and hero.st == "attack":
		return ActInput.JUMP
	if hero.connected and hero.attack != null and hero.attack.name == hero.feel.chain[-1] and hero.feel.specials.has("up"):
		return ActInput.UP | (ActInput.ATTACK if steps % 4 < 2 else 0)
	if absf(dx) > tall * 1.1 and hero.st != "attack":                                      # a step or a crate between them: over it, or it would walk against it for ever
		var low: bool = hero.on_floor and hero.wall_near(signi(roundi(dx)), int(tall * 0.2))
		return side | (ActInput.JUMP if (low and steps % 40 < 2) or (hero.vel.y < 0.0 and hero.st == "air") else 0)
	if hero.facing * dx < 0.0 and hero.st == "stand":
		return side
	return (ActInput.JUMP if hero.vel.y < 0.0 and hero.st == "air" else 0) | (ActInput.ATTACK if steps % 6 < 2 else 0)
