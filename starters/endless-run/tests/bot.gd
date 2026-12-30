class_name RunBot
extends RefCounted
## Runs with the buttons of a player. Before each jump it goes on in its head, step by step with the numbers of the hero, until he stands again or is lost.
## It cuts what can be cut, jumps late before holes, spikes and steps, once more in the air when he would not reach the other side, and for coins when it is safe.
##   bot = RunBot.new(room)              keep it in a variable of the script: the hero only borrows it
##   room.hero.control = bot.think

const FAR: int = 160                    # steps it thinks ahead
const HOLDS: Array[int] = [24, 14, 7, 3]      # steps that it would hold jump
const LOST: int = -2                    # what a jump in its head can end with; from 0 on: so many coins
const HURT: int = -1

var room: GameRoom
var _held: int = 0
var _pressed: bool = false


func _init(of: GameRoom) -> void:
	room = of


func think() -> int:
	var hero := room.hero
	_held -= 1
	if _held > 0:
		return ActInput.JUMP
	if _pressed:                           # a button has to come up before it can go down again
		_pressed = false
		return 0
	if _to_cut():
		_pressed = true
		return ActInput.ATTACK
	if hero.on_floor:
		if _danger(7):
			return _jump(_best(hero.feel.jump_height))
		var up := hero.feel.jump_height + hero.size.y
		var high := Rect2(hero.position + Vector2(_pace() * 4.0, -up), Vector2(_pace() * 30.0, up - hero.size.y - 8.0))       # what he does not get by running under it
		var many := room.coins.lie.filter(func(at: Vector2) -> bool: return high.has_point(at)).size()
		for hold: int in HOLDS.slice(0, 2) if many > 0 else []:
			if _try(-hero.feel.speed_for(hero.feel.jump_height), hold) >= maxi(ceili(many * 0.75), 2):
				return _jump(hold)
	elif hero.vel.y > 0.0 and hero.air_jumps > 0:
		var now := _try(hero.vel.y, 0)
		if now < 0:
			var hold := _best(hero.feel.air_jump_height)
			var last := hero.position.y + hero.vel.y * 2.0 > (GameRoad.HIGH - 2) * GameData.TILE - 4        # lower than this he does not get over the edge
			if _try(-hero.feel.speed_for(hero.feel.air_jump_height), hold) > now or (last and now == LOST):
				return _jump(hold)
	return 0


func _jump(hold: int) -> int:
	_held = hold
	_pressed = true
	return ActInput.JUMP


func _pace() -> float:
	return (room.hero as GameRunner).pace()


## Steps to hold a jump of this height so that it ends well; if none does, so that he is at least not lost.
func _best(high: float) -> int:
	var ends := HOLDS.map(func(hold: int) -> int: return _try(-room.hero.feel.speed_for(high), hold))
	for hold in HOLDS.size():
		if ends[hold] >= 0:
			return HOLDS[hold]
	return HOLDS[maxi(ends.find(HURT), 0)]


## Whether something stops him in so many steps if he only runs on.
func _danger(steps: int) -> bool:
	var b := room.hero.box()
	for i in range(1, steps + 1):
		var r := Rect2i(b.position + Vector2i(roundi(_pace() * i), 0), b.size)
		if ActWorld.spikes(r) or not _stands(r) or (_wall(r) and not _weak(r)) or (i < 4 and _foe(r)):
			return true
	return false


## Goes on in the air with this speed up or down: LOST, HURT by a foe, or how many coins he has when he stands.
func _try(up: float, hold: int) -> int:
	var f := room.hero.feel
	var b := room.hero.box()
	var at := room.hero.position
	var had := {}
	var hurt := false
	for i in FAR:
		var held := i < hold
		if up < 0.0 and not held and hold > 0:
			up *= f.jump_cut
			hold = 0
		up = _fall(up, held)
		var next := at + Vector2(_pace(), up)
		if _wall(Rect2i(roundi(next.x) - b.size.x / 2, roundi(at.y) - b.size.y, b.size.x, b.size.y - 1)):
			next.x = at.x
		var r := Rect2i(roundi(next.x) - b.size.x / 2, roundi(next.y) - b.size.y, b.size.x, b.size.y)
		for c in room.coins.lie:
			if Rect2(r).grow(GameCoins.REACH - 12.0).has_point(c):
				had[c] = true
		if ActWorld.spikes(r) or next.y > GameRoad.HIGH * GameData.TILE:
			return LOST
		hurt = hurt or _foe(r)
		var line := ceilf((at.y + 0.5) / GameData.TILE) * GameData.TILE       # the only heights where he can come to stand
		if up > 0.0 and next.y >= line and _stands(Rect2i(r.position.x, int(line) - b.size.y, r.size.x, r.size.y)):
			return HURT if hurt else had.size()
		at = next
	return LOST


## His speed up or down one step later.
func _fall(up: float, held: bool) -> float:
	var f := room.hero.feel
	var g := f.gravity()
	return minf(up + g * (f.apex_part if held and absf(up) <= g * ActFeel.APEX else f.fall_ratio if up >= 0.0 else 1.0), f.fall_max)


func _stands(r: Rect2i) -> bool:
	return ActWorld.solid(Rect2i(r.position.x, r.end.y, r.size.x, 1)) or ActWorld.one_way(r.end.y, r.position.x, r.end.x)


func _wall(r: Rect2i) -> bool:
	return ActWorld.solid(Rect2i(r.end.x, r.position.y, 2, r.size.y - 1))


func _weak(r: Rect2i) -> bool:
	return ActWorld.maps.any(func(m: ActMap) -> bool: return m.touches(Rect2i(r.end.x, r.position.y, 2, r.size.y - 1), ActMap.WEAK))


func _foe(r: Rect2i) -> bool:
	return room.foes.any(func(f: Variant) -> bool: return is_instance_valid(f) and f.st != "dead" and f.box().intersects(r))


## Whether his next blow, begun now, meets a foe or a box: its box, where he will be while it hits.
func _to_cut() -> bool:
	var hero := room.hero
	var names: Array = hero.feel.chain if hero.on_floor else hero.feel.air_chain
	var blow: ActAttack = hero.feel.attacks[names[0]]
	var at := hero.position
	var up := hero.vel.y
	for i in blow.startup + blow.active:
		if not hero.on_floor:
			up = _fall(up, false)
		at += Vector2(_pace(), 0.0 if hero.on_floor else up)
		var r := Rect2i(Vector2i(at) + blow.box.position, blow.box.size)
		if i >= blow.startup and (_foe(r) or ActWorld.maps.any(func(m: ActMap) -> bool: return m.touches(r, ActMap.WEAK))):
			return true
	return false
