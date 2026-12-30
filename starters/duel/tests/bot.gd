class_name DuelBot
extends RefCounted
## Fights with the buttons of a player and with eyes like his: he sees the rival as he was `late` steps ago. Goes near, cuts in rows, taps guard just before a
## blow lands (that is a repel), sways aside from the red one, and ends it when the other one staggers. `late` and `spread` say how good he is: test op=playtest sets them.
##   bot = DuelBot.new(ring)      keep it in a variable of the script
##   ring.hero.control = bot.think

const LEAD: int = 3                    # steps before a blow lands at which he means to tap guard
const GUARDS: float = 0.65             # so often he thinks of guarding when a blow comes
const NEAR: int = 1450                 # mm between the two at which a cut reaches

var late: int = 14                     # steps until he has understood what he sees
var spread: int = 4                    # steps by which his tap comes too early or too late
var ring: GameRing
var steps: int = 0
var _seen: Array[Dictionary] = []
var _plan: Array[int] = []             # buttons of the next steps
var _came: int = -1                    # when the blow began that he has thought about
var _awake: bool = false               # and he thought of guarding
var _tap: int = 0                      # the step at which he taps it
var _dice := RandomNumberGenerator.new()


func _init(of: GameRing, number: int = 1) -> void:
	ring = of
	_dice.seed = number


func think() -> int:
	steps += 1
	var sim := ring.sim
	var me := sim.fighters[0]
	var foe := sim.fighters[1]
	var strikes := foe.state == FightBody.State.ATTACK and foe.t < foe.move().startup + foe.move().active
	_seen.append({"began": sim.step_no - foe.t if strikes else -1, "lands": sim.step_no - foe.t + foe.move().startup if strikes else -1, "red": strikes and sim.is_red(foe.move()), "low": strikes and foe.move().level == FightMove.Level.LOW, "guards": foe.state == FightBody.State.BLOCK,
		"gap": sim.gap, "down": foe.state in [FightBody.State.DOWN, FightBody.State.GETUP], "weak": sim.broken[1] > 0})
	var saw: Dictionary = _seen.pop_front() if _seen.size() > late else _seen[0]
	var on := ActInput.RIGHT if me.x < foe.x else ActInput.LEFT
	var back := ActInput.LEFT + ActInput.RIGHT - on
	if saw.weak and sim.broken[1] > 0:
		_plan.clear()
		return on if sim.gap > int(GameBout.POSTURE.finish_near) - 100 else (ActInput.ATTACK if steps % 8 < 2 else 0)
	if saw.began >= 0 and saw.gap < NEAR + 700:
		if saw.began != _came:
			_came = saw.began
			_awake = _dice.randf() < GUARDS
			_tap = int(saw.lands) - LEAD + _dice.randi_range(-spread, spread)     # he knows his blows: when this one will land
			if _awake:
				_plan.clear()
		if _awake and saw.red:
			return back if steps % 10 < 3 else 0
		if _awake:
			return ActInput.SPECIAL if steps > _tap else 0    # `steps` is one ahead of the step of the fight
	if not _plan.is_empty():
		return _plan.pop_front()
	if saw.down:
		return on if sim.gap > NEAR + 300 else 0
	if sim.gap > NEAR:
		return on
	if saw.guards and _dice.randf() < 0.3:                 # he only guards: a few steps nearer, and he flies
		for i in clampi((sim.gap - 860) / me.data.walk_f, 0, 40):
			_plan.append(on)
		_plan.append_array([ActInput.SHOOT, ActInput.SHOOT] as Array[int])
		_wait(24)
		return on
	match _dice.randi() % 6:
		0, 1, 2:                       # a row, three to five cuts
			for i in _dice.randi_range(3, 5):
				_plan.append_array([ActInput.ATTACK, ActInput.ATTACK, 0, 0, 0, 0, 0, 0] as Array[int])
			_wait(16)
			if _dice.randf() < 0.8:                # and now and then a few steps away: not everything happens nose to nose
				for i in 30:
					_plan.append(back)
		3: return _press(ActInput.DASH, 34)
		4: return _press(ActInput.DOWN | ActInput.ATTACK, 24)
	_wait(14)
	return 0


## Two steps the button, then so many without one.
func _press(what: int, wait: int) -> int:
	_plan = [what]
	_wait(wait)
	return what


func _wait(n: int) -> void:
	for i in n:
		_plan.append(0)
