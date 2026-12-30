class_name MonBattle
extends RefCounted
## One battle, turn by turn, without any picture. Both sides give a choice, turn() returns a list of events in the
## order they happened, and the picture shows them one after another. The same seed and choices give the same list.
## Choices:  {"do": "move", "slot": 0..3}   {"do": "switch", "to": n}   {"do": "item", "item": id, "to": n}
##           {"do": "sing", "reed": item id, "song": song id}   {"do": "run"}
## Catching: a wild creature is in a mood. You choose a song from a menu; four notes sound, and each note it
## answers holds. When all four hold it comes along. A song that fits the mood holds much better.

enum Phase { CHOOSE, REPLACE, OVER }

const MAX_STAGE: int = 6
const CRIT_ONE_IN: int = 16
const CRIT_SHARP_ONE_IN: int = 5
const NOTES: int = 4
const FIT_PERCENT: int = 170        # a song that fits the mood
const MISFIT_PERCENT: int = 60
const MOOD_STAYS_PERCENT: int = 60  # chance that a mood is the same next turn
const CHILL_STUCK_PERCENT: int = 25


class Half:
	var party: Array[MonBeast] = []
	var active: int = 0
	var stages: Dictionary = {}
	var flinch: bool = false
	var met: Array[int] = []        # party places that faced the creature now in front of them
	func beast() -> MonBeast:
		return party[active]
	func able() -> bool:
		return party.any(func(b: MonBeast) -> bool: return b.alive())


var data: MonData
var sides: Array[Half] = [Half.new(), Half.new()]
var wild: bool = false
var soothe: bool = false     # the foe cannot be beaten by force; four fitting songs in all end the battle
var learn_percent: int = 100   # experience in this game, as a share of the plain formula
var bench_percent: int = 0   # experience for those who only watched, as a share of what a fighter gets
var trust: int = 0           # fitting songs so far in a soothe battle
var moods: Array[String] = []
var mood: String = ""
var phase: Phase = Phase.CHOOSE
var winner: int = -1         # 0, 1 or 2 when nobody won (ran away)
var caught: MonBeast = null
var turns: int = 0
var tries_to_run: int = 0
var rng := RandomNumberGenerator.new()
var _log: Array[Dictionary] = []


func _init(party_a: Array[MonBeast], party_b: Array[MonBeast], battle_seed: int, is_wild: bool = false) -> void:
	data = party_a[0].data
	wild = is_wild
	rng.seed = battle_seed
	for i in 2:
		sides[i].party = party_a if i == 0 else party_b
		for n in sides[i].party.size():
			if sides[i].party[n].alive():
				sides[i].active = n
				break
		_reset(i)
	for song: String in data.songs:
		moods.append(data.songs[song])
	if wild and not moods.is_empty():
		mood = moods[rng.randi_range(0, moods.size() - 1)]
	sides[0].met = [sides[0].active]


# ---------------------------------------------------------------- numbers

## Damage from known numbers. roll is 85 to 100; quarters is the chart number (4 = even). At least 1 unless quarters is 0.
static func damage(level: int, power: int, attack: int, defence: int, same_type: bool, quarters: int, crit: bool, roll: int) -> int:
	var d := (2 * level / 5 + 2) * power * attack / maxi(defence, 1) / 50 + 2
	if crit:
		d = d * 3 / 2
	d = d * roll / 100
	if same_type:
		d = d * 3 / 2
	d = d * quarters / MonData.EVEN
	return 0 if quarters == 0 else maxi(d, 1)


## A stat after stages: +1 is 3/2, +2 is 4/2 ... -1 is 2/3, -2 is 2/4.
static func staged(value: int, stage: int) -> int:
	return maxi(1, value * (2 + maxi(stage, 0)) / (2 + maxi(-stage, 0)))


func stat(who: int, name: String) -> int:
	var b := sides[who].beast()
	var v := staged(b.stats[MonData.STATS.find(name)], sides[who].stages[name])
	return maxi(1, v / 2) if name == "speed" and b.status == "chill" else v


## Damage one move of a side would do now, before chance. The AI uses it too, so both always agree.
func expected(who: int, move: String, roll: int = 92, crit: bool = false, against: MonBeast = null) -> int:
	var m: Dictionary = data.moves[move]
	if int(m.power) == 0:
		return 0
	var me := sides[who].beast()
	var foe := sides[1 - who].beast() if against == null else against
	var pair: Array = ["force", "guard"] if m.kind == "body" else ["voice", "calm"]
	var a_stage: int = sides[who].stages[pair[0]]
	var d_stage: int = sides[1 - who].stages[pair[1]] if against == null else 0
	if crit:
		a_stage = maxi(a_stage, 0)
		d_stage = mini(d_stage, 0)
	var a := staged(me.stats[MonData.STATS.find(pair[0])], a_stage)
	var d := staged(foe.stats[MonData.STATS.find(pair[1])], d_stage)
	var quarters := data.effect(m.type, foe.types()) if data.types.has(m.type) else MonData.EVEN
	var out := damage(me.level, int(m.power), a, d, m.type in me.types(), quarters, crit, roll)
	return maxi(1, out * 3 / 4) if me.status == "burn" and m.kind == "body" else out


## Chance in 1000 that a song brings the creature along: health left, its rate, status, reed and mood.
static func catch_permille(b: MonBeast, reed_percent: int, fits: bool) -> int:
	var share := (3 * b.max_hp() - 2 * b.hp) * 1000 / (3 * b.max_hp())
	var p := share * int(b.info().rate) / 255 * reed_percent / 100
	p = p * (FIT_PERCENT if fits else MISFIT_PERCENT) / 100
	if b.status != "":
		p = p * (200 if b.status == "sleep" else 150) / 100
	return clampi(p, 1, 1000)


# ---------------------------------------------------------------- a turn

func can_choose(who: int, c: Dictionary) -> bool:
	var s := sides[who]
	match c.get("do", ""):
		"move":
			return int(c.slot) >= 0 and int(c.slot) < s.beast().moves.size() \
				and (s.beast().moves[c.slot].breath > 0 or out_of_breath(who))
		"switch":
			return int(c.to) >= 0 and int(c.to) < s.party.size() and int(c.to) != s.active and s.party[c.to].alive()
		"item":
			return data.items.has(c.item) and int(c.to) >= 0 and int(c.to) < s.party.size()
		"sing":
			return who == 0 and wild and data.songs.has(c.song) and (soothe or data.items.get(c.reed, {}).get("kind", "") == "reed")
		"run":
			return wild and not soothe
	return false


func out_of_breath(who: int) -> bool:
	return sides[who].beast().moves.all(func(m: Dictionary) -> bool: return m.breath <= 0)


## Plays one turn. A choice that is not allowed counts as the first move that is.
func turn(choice_a: Dictionary, choice_b: Dictionary) -> Array[Dictionary]:
	_log = []
	if phase != Phase.CHOOSE:
		return _log
	turns += 1
	var choices: Array[Dictionary] = [choice_a, choice_b]
	for i in 2:
		sides[i].flinch = false
		if not can_choose(i, choices[i]):
			choices[i] = {"do": "move", "slot": _first_slot(i)}
	for who in _order(choices):
		if phase != Phase.CHOOSE:
			break
		if choices[who].do == "move" and not sides[who].beast().alive():
			continue
		_act(who, choices[who])
		_check_falls()
	if phase == Phase.CHOOSE:
		_turn_end()
	if phase == Phase.CHOOSE and (not sides[0].beast().alive() or not sides[1].beast().alive()):
		phase = Phase.REPLACE
	return _log


func needs_new(who: int) -> bool:
	return phase == Phase.REPLACE and not sides[who].beast().alive()


## After a fall: the side sends another one. When both have one again the next turn can begin.
func replace(who: int, to: int) -> Array[Dictionary]:
	_log = []
	if needs_new(who) and can_choose(who, {"do": "switch", "to": to}):
		_send(who, to)
		if sides[0].beast().alive() and sides[1].beast().alive():
			phase = Phase.CHOOSE
	return _log


func _first_slot(who: int) -> int:
	for i in sides[who].beast().moves.size():
		if sides[who].beast().moves[i].breath > 0:
			return i
	return 0


func _move_id(who: int, c: Dictionary) -> String:
	return MonData.FLAIL if out_of_breath(who) else sides[who].beast().moves[c.slot].id


## Everything that is not a move goes first; then the priority of the moves, then speed, then a coin.
func _order(choices: Array[Dictionary]) -> Array[int]:
	var rank: Array[int] = [0, 0]
	for i in 2:
		rank[i] = 100 if choices[i].do != "move" else int(data.moves[_move_id(i, choices[i])].get("first", 0))
	var coin := rng.randi_range(0, 1)
	if rank[0] == rank[1]:
		rank = [stat(0, "speed"), stat(1, "speed")]
	if rank[0] == rank[1]:
		rank[coin] += 1
	return [0, 1] if rank[0] > rank[1] else [1, 0]


func _act(who: int, c: Dictionary) -> void:
	match c.do:
		"move":
			_move(who, c)
		"switch":
			_say("recall", who, {"kind": sides[who].beast().kind})
			_send(who, int(c.to))
		"item":
			var b := sides[who].party[int(c.to)]
			var before := b.hp
			var worked := b.use(c.item)
			_say("item", who, {"item": c.item, "to": int(c.to), "worked": worked, "from": before, "hp": b.hp, "max": b.max_hp()})
		"sing":
			_sing(c)
		"run":
			tries_to_run += 1
			var odds := stat(0, "speed") * 100 / stat(1, "speed") + 25 * tries_to_run - 25
			if rng.randi_range(1, 100) <= maxi(odds, 25):   # as fast as the other: always
				_say("run", who, {})
				_end(2)
			else:
				_say("run_fail", who, {})


func _move(who: int, c: Dictionary) -> void:
	var me := sides[who].beast()
	if sides[who].flinch:
		_say("flinch", who, {})
		return
	if me.status == "sleep":
		me.nap -= 1
		if me.nap > 0:
			_say("asleep", who, {})
			return
		me.status = ""
		_say("wake", who, {})
	if me.status == "chill" and rng.randi_range(1, 100) <= CHILL_STUCK_PERCENT:
		_say("stuck", who, {})
		return
	var id := _move_id(who, c)
	if id != MonData.FLAIL:
		me.moves[c.slot].breath -= 1
	var m: Dictionary = data.moves[id]
	_say("move", who, {"move": id, "kind": me.kind})
	var foe := sides[1 - who].beast()
	var on_me: bool = int(m.power) == 0 and m.fx.all(func(fx: Dictionary) -> bool: return fx.get("to", "foe") == "me" or fx.has("mend"))
	if not on_me and not foe.alive():
		_say("miss", who, {})
		return
	if not on_me and rng.randi_range(1, 100) > int(m.get("hit", 100)):
		_say("miss", who, {})
		return
	var dealt := 0
	if int(m.power) > 0:
		var sharp: bool = m.get("fx", []).any(func(fx: Dictionary) -> bool: return fx.has("sharp"))
		var crit := rng.randi_range(1, CRIT_SHARP_ONE_IN if sharp else CRIT_ONE_IN) == 1
		var amount := expected(who, id, rng.randi_range(85, 100), crit)
		dealt = _hurt(1 - who, amount, "damage", {"crit": crit, "move": id,
			"quarters": data.effect(m.type, foe.types()) if data.types.has(m.type) else MonData.EVEN})
	for fx: Dictionary in m.get("fx", []):
		if rng.randi_range(1, 100) <= int(fx.get("chance", 100)):
			_effect(who, fx, dealt, int(m.power) == 0)


func _effect(who: int, fx: Dictionary, dealt: int, alone: bool) -> void:
	var me := sides[who].beast()
	var at := who if fx.get("to", "foe") == "me" else 1 - who
	if fx.has("status") and sides[at].beast().alive():
		give_status(at, fx.status, alone)
	if fx.has("stage") and sides[at].beast().alive():
		var was: int = sides[at].stages[fx.stage]
		sides[at].stages[fx.stage] = clampi(was + int(fx.by), -MAX_STAGE, MAX_STAGE)
		if sides[at].stages[fx.stage] != was or alone:
			_say("stage", at, {"stat": fx.stage, "by": sides[at].stages[fx.stage] - was, "up": int(fx.by) > 0})
	if fx.has("flinch") and dealt > 0:
		sides[at].flinch = true
	if fx.has("drain") and dealt > 0 and me.alive():
		_mend(who, maxi(1, dealt * int(fx.drain) / 100))
	if fx.has("mend"):
		_mend(who, me.max_hp() * int(fx.mend) / 100)
	if fx.has("recoil") and dealt > 0:
		_hurt(who, maxi(1, dealt * int(fx.recoil) / 100), "recoil", {})


## One status at a time; a flame creature does not burn and so on (types may name statuses they never get).
func give_status(who: int, status: String, tell: bool = true) -> bool:
	var b := sides[who].beast()
	var safe := b.types().any(func(t: String) -> bool: return status in data.types[t].get("never", []))
	if b.status != "" or safe:
		if tell:
			_say("no_effect", who, {})
		return false
	b.status = status
	b.nap = rng.randi_range(2, 4) if status == "sleep" else 0
	_say("status", who, {"status": status})
	return true


func _mend(who: int, amount: int) -> void:
	var b := sides[who].beast()
	var before := b.hp
	b.hp = mini(b.max_hp(), b.hp + amount)
	_say("mend", who, {"from": before, "hp": b.hp, "max": b.max_hp()})


func _hurt(who: int, amount: int, id: String, extra: Dictionary) -> int:
	var b := sides[who].beast()
	var before := b.hp
	var least := 1 if soothe and who == 1 else 0
	b.hp = maxi(least, b.hp - amount)
	extra.merge({"from": before, "hp": b.hp, "max": b.max_hp()})
	_say(id, who, extra)
	return before - b.hp


func _sing(c: Dictionary) -> void:
	var b := sides[1].beast()
	var fits: bool = data.songs[c.song] == mood
	_say("sing", 0, {"song": c.song, "reed": c.get("reed", ""), "fits": fits})
	if soothe:
		trust = trust + 1 if fits else maxi(0, trust - 1)
		_say("trust", 1, {"trust": trust, "fits": fits})
		if trust >= NOTES:
			_end(0, "soothed")
		return
	var chance := catch_permille(b, int(data.items[c.reed].percent), fits)
	var one := pow(chance / 1000.0, 1.0 / NOTES)
	for n in NOTES:
		var holds := rng.randf() < one
		_say("note", 1, {"n": n, "holds": holds})
		if not holds:
			_say("not_caught", 1, {"n": n})
			return
	caught = b
	_say("caught", 1, {"kind": b.kind})
	_end(0, "caught")


func _send(who: int, to: int) -> void:
	sides[who].active = to
	_reset(who)
	var b := sides[who].beast()
	_say("send", who, {"to": to, "kind": b.kind, "hp": b.hp, "max": b.max_hp(), "level": b.level, "status": b.status})
	if who == 1:
		sides[0].met = [sides[0].active]
	elif not to in sides[0].met:
		sides[0].met.append(to)


func _reset(who: int) -> void:
	for s in MonData.STATS.slice(1):
		sides[who].stages[s] = 0


## Falls, experience for everyone of side 0 who met the fallen one, and the end of the battle.
func _check_falls() -> void:
	for who in 2:
		var s := sides[who]
		if s.beast().alive() or _told_fall(who):
			continue
		s.beast().status = ""
		_say("fall", who, {"kind": s.beast().kind, "to": s.active})
		if who == 1:
			_share_points(s.beast())
	var lost := [not sides[0].able(), not sides[1].able()]
	if lost[0] or lost[1]:
		_end(1 if lost[0] else 0)


func _told_fall(who: int) -> bool:
	return _log.any(func(e: Dictionary) -> bool: return e.id == "fall" and e.who == who)


func _share_points(fallen: MonBeast) -> void:
	var here: Array = sides[0].met.filter(func(n: int) -> bool: return sides[0].party[n].alive())
	var share := maxi(1, points_for(fallen, not wild) * learn_percent / 100 / maxi(1, here.size()))
	for n in sides[0].party.size():
		var b := sides[0].party[n]
		var amount := share if n in here else share * bench_percent / 100
		if amount < 1 or not b.alive():
			continue
		_say("points", 0, {"to": n, "amount": amount, "level": b.level})
		for e in b.gain(amount):
			e["to"] = n
			e["hp"] = b.hp
			e["max"] = b.max_hp()
			_say(e.id, 0, e)


## Experience for a fallen creature: its worth x level / 7, half more when it belonged to somebody.
static func points_for(fallen: MonBeast, owned: bool) -> int:
	var p := int(fallen.info().exp) * fallen.level / 7
	return p * 3 / 2 if owned else p


func _turn_end() -> void:
	for who in _order([{"do": "run"}, {"do": "run"}]):
		var b := sides[who].beast()
		if b.alive() and b.status in ["burn", "thorn"]:
			_hurt(who, maxi(1, b.max_hp() / (16 if b.status == "burn" else 8)), "ache", {"status": b.status})
	_check_falls()
	if phase == Phase.CHOOSE and wild and not moods.is_empty() and sides[1].beast().alive():
		if rng.randi_range(1, 100) > MOOD_STAYS_PERCENT:
			mood = moods[rng.randi_range(0, moods.size() - 1)]
		_say("mood", 1, {"mood": mood})


func _end(who_won: int, how: String = "") -> void:
	if phase == Phase.OVER:
		return
	phase = Phase.OVER
	winner = who_won
	_say("end", maxi(who_won, 0), {"winner": who_won, "how": how})


func _say(id: String, who: int, more: Dictionary) -> void:
	var e := {"id": id, "who": who}
	for key: String in more:
		if key != "id" and key != "who":
			e[key] = more[key]
	_log.append(e)
