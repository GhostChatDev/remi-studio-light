class_name CastleBot
extends RefCounted
## Plays the castle with the buttons of a player: runs from mark to mark (1 to 9, then A to F in GameData.ROOM), jumps what is in the way, jumps once more
## in the air and off walls as soon as he has learned it, drops through platforms, keeps out of spikes, and cuts foes until they are gone.
##   bot = CastleBot.new(room)            keep it in a variable of the script: the hero only borrows it
##   room.hero.control = bot.think

const MARKS: String = "123456789ABCDEF"

var room: GameCastle
var marks: Array[Vector2] = []
var at: int = 0                        # the mark it goes to
var seen: Dictionary = {}              # states, blows and kinds of jumps of the hero so far -> the first step
var steps: int = 0
var tall: float                        # of the hero: all lengths here are parts of it
var _jumped: int = 99                  # steps since the last press
var _tried: int = 0                    # steps on the way to this mark
var _fought: int = 0                   # steps since the last blow that told
var _health: int = 0
var _leaves: int = 0                   # steps in which it lets everybody be
var _held: int = 0                     # the buttons of the step before


func _init(of: GameRoom) -> void:
	room = of
	tall = room.hero.size.y
	for mark in MARKS:
		if room.map.spawns.has(mark):
			marks.append(room.map.spawn(mark))
	marks.append(room.goal)


func think() -> int:
	if not ActStep.running():                  # the world holds its breath: so do the hands
		return _held
	var bits := _out_of_spikes(room.hero, _wants())
	if bits & ActInput.JUMP and _jumped == 0 and _held & ActInput.JUMP:      # a button that is still down can not be pressed: let go first
		bits &= ~ActInput.JUMP
		_jumped = -1
	_held = bits
	return bits


## Never on foot into spikes, also not in a fight; and whoever was thrown into them jumps on.
func _out_of_spikes(hero: GameHero, bits: int) -> int:
	var side := int(bits & ActInput.RIGHT != 0) - int(bits & ActInput.LEFT != 0)
	if not hero.on_floor or bits & ActInput.JUMP:
		return bits
	if room.map.spikes(Rect2i(hero.box()).grow(2)):
		_jumped = 0
		return bits | ActInput.JUMP
	if side != 0 and _pricks(hero, side):
		return bits & ~(ActInput.LEFT | ActInput.RIGHT | ActInput.ATTACK)
	if bits & ActInput.ATTACK and _pricks(hero, hero.facing):          # a blow carries him forward
		return bits & ~ActInput.ATTACK
	return bits


func _wants() -> int:
	var hero := room.hero as GameClimber
	steps += 1
	for what: String in [hero.st, hero.attack.name if hero.attack != null else hero.st] + hero.did.keys():
		if not seen.has(what):
			seen[what] = steps
	var foe := _foe_near() if _leaves <= 0 else null
	_leaves -= 1
	if foe != null:
		_fought = 0 if foe.hp != _health else _fought + 1
		_health = foe.hp
		if _fought > 240:                  # nobody gets anywhere: on, and past it
			_leaves = 300
			_fought = 0
		return _fight(hero, foe)
	while at < marks.size() - 1 and hero.on_floor and absf(marks[at].x - hero.position.x) < tall * 0.3 and absf(marks[at].y - hero.position.y) < 4.0:
		at += 1
		_tried = 0
	_tried += 1
	var high := hero.feel.jump_height + (hero.feel.air_jump_height if hero.feel.has("air_jump") else 0.0)
	var under := hero.position.y - marks[at].y > high and absf(marks[at].x - hero.position.x) < tall * 3.0 and not hero.feel.has("wall")
	if at > 0 and hero.on_floor and (_tried > 420 or under):      # fallen, and no jump leads up from here: back to where the way goes up
		at -= 1
		_tried = 0
	return _go(hero, marks[at] - hero.position)


func _go(hero: GameClimber, way: Vector2) -> int:
	var side := signi(roundi(way.x / (tall * 0.12)))
	var bits := ActInput.RIGHT if side > 0 else (ActInput.LEFT if side < 0 else 0)
	_jumped += 1
	if side != 0 and way.y < -tall and absf(way.x) < tall * 1.6 and _roof(hero, side * 8) and not _roof(hero, 0):      # up through a shaft: straight on, not under the ceiling beside it
		bits = 0
	if hero.on_floor:
		if way.y > tall * 0.5 and absf(way.x) < tall and not ActWorld.solid(Rect2i(hero.box().position + Vector2i(0, hero.size.y), Vector2i(hero.size.x, 1))):
			return ActInput.DOWN | (ActInput.JUMP if steps % 6 < 2 else 0)          # through the platform he stands on
		var blocked := side != 0 and hero.wall_near(side, int(tall * 0.2))
		var gap := side != 0 and not hero.ground_ahead(side, int(tall * 0.2)) and (way.y < tall * 0.3 or absf(way.x) > tall * 2.0)
		if _jumped > 8 and (blocked or gap or _pricks(hero, side) or (way.y < tall * -0.3 and absf(way.x) < tall * 1.6)):
			_jumped = 0
	elif hero.st == "wall" or (way.y < 0.0 and hero.vel.y > 0.0 and hero.feel.has("wall") and way.y < tall * -0.4 and hero.wall_near(hero.facing, 2)):
		if _jumped > 8 and way.y < 0.0:
			_jumped = 0
	elif hero.air_jumps > 0 and hero.feel.has("air_jump") and way.y < tall * -0.2 and hero.vel.y > -1.0 and _jumped > 8:
		_jumped = 0
	elif hero.vel.y > tall * 0.02 and way.y < tall * 2.0 and absf(way.x) > tall * 1.5 and hero.air_dashes > 0 and not hero.ground_ahead(side, int(tall * 0.5)):
		return bits | ActInput.DASH
	return bits | (ActInput.JUMP if _jumped < 24 and (_jumped < 2 or hero.vel.y < 0.0) else 0)


## Is there a ceiling over him, or would there be, so many px to the side? As far up as he is tall and a half.
func _roof(hero: GameHero, aside: int) -> bool:
	var b := hero.box()
	var up := int(tall * 1.5)
	return ActWorld.solid(Rect2i(b.position.x + aside, b.position.y - up, b.size.x, up))


func _pricks(hero: GameHero, side: int) -> bool:
	return side != 0 and room.map.spikes(Rect2i(Vector2i(hero.position) + Vector2i(side * int(tall * 0.5) - 8, -20), Vector2i(16, 20)))


## The foe to fight now. Below an edge it first climbs up, whoever stands there.
func _foe_near() -> GameFoe:
	var me := room.hero
	for f: Variant in room.foes:
		if is_instance_valid(f) and f.st != "dead" and room.camera._room_of(f) == room.camera.room:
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
