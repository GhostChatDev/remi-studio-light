class_name GameMind
extends RefCounted
## The head of the rival. He comes near, strikes in short rows, and answers yours: guards, repels, sways. LEVELS says how often he does what; a row in it is one
## level, 1 to 5, and `RIVAL` in bout.gd picks it. He presses the same buttons as you: think() gives them, step by step.
##   mind = GameMind.new(3, 7)       sim.step(my_buttons, mind.think(sim, 1))

## wait: steps between two rows, from .. to. row: how many blows. slow: steps more to wind up (bout.gd). guard, repel, sway: how often, 0 .. 1, when a blow
## comes. back: how often he strikes at once after a repel. go_on: how often he goes on after his blow was repelled. red, low, great, throw: how often a row begins with
## one. learns: how often he is out of the way of a blow that you do again and again. punish: how often he uses an opening. window: the steps in which YOUR tap repels him.
const LEVELS: Array[Dictionary] = [{},
	{"wait": [50, 105], "row": [1, 2], "slow": 18, "guard": 0.16, "repel": 0.00, "sway": 0.00, "back": 0.0, "go_on": 0.8, "red": 0.03, "low": 0.05, "great": 0.15, "throw": 0.00, "learns": 0.0, "punish": 0.05, "window": 8},
	{"wait": [36, 76], "row": [2, 3], "slow": 12, "guard": 0.32, "repel": 0.22, "sway": 0.05, "back": 0.5, "go_on": 0.6, "red": 0.09, "low": 0.08, "great": 0.15, "throw": 0.06, "learns": 0.3, "punish": 0.3, "window": 7},
	{"wait": [30, 66], "row": [2, 3], "slow": 10, "guard": 0.36, "repel": 0.38, "sway": 0.08, "back": 0.7, "go_on": 0.5, "red": 0.11, "low": 0.10, "great": 0.14, "throw": 0.07, "learns": 0.65, "punish": 0.5, "window": 6},
	{"wait": [16, 44], "row": [2, 5], "slow": 7, "guard": 0.34, "repel": 0.42, "sway": 0.12, "back": 0.75, "go_on": 0.35, "red": 0.14, "low": 0.12, "great": 0.13, "throw": 0.10, "learns": 0.75, "punish": 0.75, "window": 5},
	{"wait": [8, 30], "row": [3, 5], "slow": 4, "guard": 0.28, "repel": 0.56, "sway": 0.14, "back": 0.9, "go_on": 0.2, "red": 0.15, "low": 0.13, "great": 0.12, "throw": 0.12, "learns": 0.85, "punish": 0.95, "window": 4}]
const SORE: float = 0.35               ## so much more often he guards for each blow that he took just now
const ROOM_: int = 1900                ## mm that he likes between the two while he waits
const NEAR: int = 1500                 ## mm between the two from which he begins a row
const S := FightBody.State

var level: int
var _is: Dictionary
var _dice := RandomNumberGenerator.new()
var _wait: int = 40                    # steps until his next row
var _left: int = 0                     # blows still to come in this row
var _plan: Array[int] = []             # buttons of the next steps
var _seen: int = 0                     # how far the blow was that he has already thought about, and which it is
var _blow: String = ""
var _answer: String = ""
var _sore: float = 0.0                 # how much he was struck in the last seconds: the more, the more careful
var _known: Dictionary = {}            # your blows, and how much he expects each
var _way: int = 0                      # left or right, held now; the last one, and when he let it go
var _last_way: int = 0
var _let_go: int = -99
var _down: bool = false                # he pressed cut in the last step: a button counts when it comes down


func _init(a_level: int, number: int) -> void:
	level = clampi(a_level, 1, 5)
	_is = LEVELS[level]
	_dice.seed = number


func think(sim: GameFight, who: int) -> int:
	var out := _think(sim, who)
	var way := out & (FightInput.LEFT | FightInput.RIGHT)
	if way != 0 and way != _way and way == _last_way and sim.step_no - _let_go < 12 and _answer != "sway":
		out &= ~way                            # twice the same way in a hurry would be a dash: he means a step
		way = 0
	if _way != 0 and way != _way:
		_last_way = _way
		_let_go = sim.step_no
	_way = way
	return out


func _think(sim: GameFight, who: int) -> int:
	if sim.phase_id != FightSim.FIGHT:
		_plan.clear()
		_left = 0
		_wait = _dice.randi_range(24, 60)      # nobody is struck in the first moment
		return 0
	var me := sim.fighters[who]
	var foe := sim.fighters[1 - who]
	_sore = maxf(_sore - 0.012, 0.0)
	if sim.events.any(func(e: Dictionary) -> bool: return e.who == foe.who and e.id in ["hit", "counter"]):
		_sore = minf(_sore + 1.0, 6.0)
		_wait -= 8                             # and he wants his turn
	if me.is_stunned() and me.state != S.BLOCK and sim.bounced[who] + sim.sway[who] == 0:
		_plan.clear()
		_left = 0
		return 0
	var on := FightInput.RIGHT if (me.x < foe.x) else FightInput.LEFT
	var back := FightInput.LEFT + FightInput.RIGHT - on
	if sim.broken[foe.who] > 0:                # he staggers: go there and end it
		_plan.clear()
		_left = 0
		return on if sim.gap > int(GameBout.POSTURE.finish_near) - 100 else _press(FightInput.LP if _dice.randf() < 0.5 else FightInput.RP)
	if sim.through(who) and _left <= 0 and me.state <= S.RUN and sim.gap < NEAR + 600:      # enough: now he strikes, whatever comes
		_plan.clear()
		_begin(sim, on)
	if not sim.through(who) and foe.state == S.ATTACK and sim.gap < foe.move().reach(sim.rules.hurt_radius) + 250:
		var out := _defend(sim, me, foe, back)
		if out >= 0:
			return out
	if not _plan.is_empty():
		return _plan.pop_front()
	if _left > 0:
		return _strike(sim, me, on)
	if me.state == S.ATTACK or me.state == S.HIT:
		return 0
	_wait -= 1
	if _wait > 0 and foe.state == S.ATTACK and foe.contact == 0 and foe.t > foe.move().startup + foe.move().active and sim.gap < NEAR and _dice.randf() < _is.punish * 0.4:
		_wait = 0
	if sim.gap > NEAR:
		if sim.gap > ROOM_ + 300 or _wait < 12:
			return on
		return [on, back, on, 0][_wait / 18 % 4]      # half a step in, half a step out: he looks for his moment
	if foe.state in [S.DOWN, S.GETUP]:
		return back if sim.gap < 1200 else 0
	if _wait <= 0:
		_begin(sim, on)
		return 0
	if _wait % 46 in range(20, 27) and sim.gap < ROOM_:
		return GameFight.GUARD             # his blade twitches: does he mean it?
	if _wait > 14 and sim.gap < ROOM_:     # between two rows he makes room, and comes again
		return back
	return 0


## A new row: mostly cuts, now and then something that a plain guard does not stop.
func _begin(sim: GameFight, on: int) -> void:
	_wait = _dice.randi_range(_is.wait[0], _is.wait[1])
	var dice := _dice.randf()
	for one: Array in [["red", on | FightInput.RP], ["low", FightInput.DOWN | FightInput.LP], ["great", FightInput.RP], ["throw", 0]]:
		if dice < _is[one[0]]:
			_plan.assign([one[1], one[1], 0] if one[0] != "throw" else _throw(sim, on))
			return
		dice -= _is[one[0]]
	_left = _dice.randi_range(_is.row[0], _is.row[1])


func _throw(sim: GameFight, on: int) -> Array[int]:
	var out: Array[int] = []
	for i in clampi((sim.gap - 800) / 33, 0, 24):
		out.append(on)
	out.append_array([FightInput.RK, FightInput.RK, 0])
	return out


## Cut after cut, each when the last one has landed. Was one repelled, he thinks about whether to go on.
func _strike(sim: GameFight, me: FightBody, on: int) -> int:
	if me.state == S.HIT and me.t == 0:
		if _dice.randf() > _is.go_on:
			_left = 0
		return 0
	if me.pause > 0 or me.state == S.ATTACK and (me.t < me.move().startup or me.queued >= 0):
		_down = false
		return 0
	if me.state == S.ATTACK and me.move().next.is_empty() and me.t > 3:
		_left = 0
		return 0
	if _down:
		_down = false
		return 0
	_down = true
	if me.state != S.HIT or me.t >= me.dur - 3:
		_left -= 1
		return FightInput.LP | (on if me.state <= S.RUN and sim.gap > 1300 else 0)
	return 0


## One thought for each blow that comes, then his hands do it in time.
func _defend(sim: GameFight, me: FightBody, foe: FightBody, back: int) -> int:
	var m := foe.move()
	if foe.t < _seen or m.id != _blow:
		_blow = m.id
		_thinks(sim, m)
	_seen = foe.t
	if foe.t > m.startup + m.active:
		if _answer == "repel" and me.state <= S.BLOCK and _dice.randf() < _is.back:
			_wait = 0
		if _answer == "sway" and sim.edge[me.who] > 0:
			_begin(sim, FightInput.LEFT + FightInput.RIGHT - back)       # out of the way, and now he
		_answer = ""
		return -1
	if me.state > S.RUN and me.state != S.BLOCK or _answer == "":
		return -1
	_left = 0
	match _answer:
		"guard":
			return GameFight.GUARD
		"repel":
			return GameFight.GUARD if foe.t >= m.startup - 2 else 0
		"sway":
			var way := FightInput.UP if m.level in [FightMove.Level.LOW, FightMove.Level.THROW] else back
			return way if foe.t >= m.startup - 4 else 0
	return -1


## How he takes this blow, by the odds of his level. Whoever struck him a lot makes him careful, and whoever always does the same is soon known.
func _thinks(sim: GameFight, m: FightMove) -> void:
	var dice := _dice.randf()
	_answer = ""
	for one: String in ["sway", "repel", "guard"]:
		var often: float = _is[one] * (1.0 + _sore * SORE)
		if dice < often:
			_answer = one
			break
		dice -= often
	for id: String in _known:
		_known[id] *= 0.85
	_known[m.id] = _known.get(m.id, 0.0) + 1.0
	var row := m.kind == FightMove.Kind.STRING or not m.next.is_empty()
	if _known[m.id] > 1.8 and _dice.randf() < _is.learns * (0.5 if row else 1.0):
		_answer = "repel" if row else "sway"
	if sim.is_red(m) and _answer in ["repel", "guard"]:
		_answer = "sway" if _dice.randf() < 0.5 else ""


func _press(what: int) -> int:
	_down = not _down
	return what if _down else 0
