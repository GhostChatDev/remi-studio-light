class_name GameBout
extends RefCounted
## THE DUEL as numbers: both fighters, their moves, the rounds, the rival. The rules themselves are the kit `fight` and stay as they are.
## Here lengths are mm (he is 1,750 tall), speeds mm a step, times steps (60 a second). What the words of a move mean: chapter 32, section 2.

const PX: float = 0.0412               ## px of the picture for one mm: 1,750 mm are the 72 px that he is tall
const EDGE: float = 66.0               ## px from the end of ROOM to where nobody gets any further
const RIVAL: int = 2                   ## how good the other one is, 1 to 5: 1 loses to anybody, 3 wants guarding, 5 hardly forgives (LEVELS in mind.gd)

## All of it at once, how many times what stands below: health and damage of both, the clock, the width of the stage.
const TIMES: Dictionary = {"health": 1.0, "harm": 1.0, "clock": 1.0, "stage": 1.0}

## What is different from the rules of the kit (kit/fight/fight_rules.gd): any of its numbers may stand here. pause_steps: how long the world stands still
## after a hit, by weight.
const RULES: Dictionary = {"rounds_to_win": 2, "round_steps": 60 * 60, "start_gap": 2600, "push_radius": 470, "ko_steps": 96, "pause_steps": [0, 4, 6, 9, 13], "stun_decay_after": 5}

## Posture, the real fight (fight.gd). most: how much one can lose. guard, hit, repel: percent of the "posture" of a blow that costs whoever guards it, is hit by it,
## or whose blow is repelled. sore: after so many hits without an answer his next blow goes through; answer: the steps after a repel in which it does too; shrug: percent of a hit that he does not feel meanwhile. cross: mm between both when blade meets blade. repel_stop: steps of standstill by weight. repel_free: when he who repelled may act. back_light, back_heavy: when the other one may. hasty: a tap so soon after
## the last one halves the window. rest: quiet steps until posture comes back, back: how much a step.
const POSTURE: Dictionary = {
	"most": 1000, "guard": 110, "hit": 42, "repel": 150, "repel_cost": 25, "rest": 50, "back": 3, "hasty": 18,
	"cross": 1240, "repel_stop": [0, 7, 8, 9, 11], "repel_free": 8, "back_light": 12, "back_heavy": 26,
	"sway_steps": 24, "sway_free": 9, "sway_safe": 17, "sway_near": 350, "swayed": 90, "edge": 60, "edge_steps": 45,
	"stagger": 84, "break_stop": 14, "finish_near": 1900, "sore": 4, "answer": 30, "shrug": 70}

## frames: [startup, active, recovery]. adv: steps he may move sooner after it hit, and after it was guarded. box: [from, to] ahead and [low, high], mm: a blade
## reaches from the fist to its point less the half of a body. cmd: which buttons (BUTTONS), 2+ is down, 6+ towards the other one, "from": "air" in a jump. next: the same button again.
## clip: its picture. posture: how much it costs the other one. red: no guard stops it, only a sway or a jump.
const MOVES: Dictionary = {
	"cut": {"name": "Cut", "cmd": "LP", "clip": "row_1", "frames": [5, 2, 15], "level": "high", "damage": 24, "posture": 70, "adv": [3, -3], "push": [110, 90], "box": [0, 1690, 900, 1500], "go": [[1, 5, 44]], "next": [{"cmd": "LP", "to": "cut_2", "at": 9}], "cancel": ["heavy"]},
	"cut_2": {"name": "Back cut", "kind": "string", "clip": "row_2", "frames": [5, 2, 15], "level": "high", "damage": 24, "posture": 70, "adv": [3, -3], "push": [110, 90], "box": [0, 1690, 900, 1500], "go": [[1, 5, 50]], "next": [{"cmd": "LP", "to": "hilt", "at": 9}], "cancel": ["heavy"]},
	"hilt": {"name": "Hilt", "kind": "string", "clip": "row_3", "frames": [5, 3, 15], "level": "high", "damage": 28, "posture": 90, "adv": [3, -3], "push": [90, 80], "box": [0, 1050, 1080, 1500], "go": [[1, 5, 70]], "next": [{"cmd": "LP", "to": "knee", "at": 10}], "cancel": ["heavy"]},
	"knee": {"name": "Knee", "kind": "string", "clip": "row_4", "frames": [6, 3, 15], "level": "mid", "weight": 2, "damage": 32, "posture": 100, "adv": [3, -4], "push": [90, 80], "box": [0, 980, 600, 1200], "go": [[1, 6, 66]], "next": [{"cmd": "LP", "to": "kick", "at": 10}], "cancel": ["heavy"]},
	"kick": {"name": "Kick", "kind": "string", "clip": "row_5", "frames": [6, 3, 26], "level": "mid", "weight": 3, "damage": 50, "posture": 170, "adv": [-3, -10], "push": [1150, 700], "box": [0, 920, 700, 1400], "go": [[1, 6, 40]]},
	"heavy": {"name": "Great cut", "cmd": "RP", "clip": "great", "frames": [18, 3, 30], "level": "overhead", "weight": 3, "damage": 95, "posture": 220, "adv": [0, -14], "box": [0, 1730, 200, 1700], "go": [[4, 18, 18]]},
	"thrust": {"name": "Red thrust", "cmd": "6+RP", "clip": "thrust", "frames": [28, 4, 32], "level": "mid", "weight": 3, "damage": 120, "posture": 260, "adv": [0, -18], "box": [0, 1740, 700, 1400], "go": [[24, 29, 62]], "red": true},
	"low": {"name": "Low cut", "cmd": "2+LP", "clip": "crouch_kick", "frames": [12, 3, 20], "level": "low", "weight": 2, "damage": 44, "posture": 110, "adv": [1, -8], "box": [0, 1670, 0, 450], "low": true},
	"rise": {"name": "Rising cut", "cmd": "2+RP", "clip": "crouch_upper", "frames": [9, 5, 26], "level": "mid", "weight": 3, "damage": 90, "posture": 150, "adv": [0, -12], "effect": "knockdown", "box": [0, 1030, 500, 2500], "low": true},
	"air_cut": {"name": "Air cut", "cmd": "LP", "from": "air", "clip": "sword_air", "frames": [6, 8, 8], "level": "overhead", "damage": 50, "posture": 100, "adv": [6, 2], "box": [-200, 1590, -300, 1100]},
	"air_heavy": {"name": "Falling cut", "cmd": "RP", "from": "air", "clip": "sword_air", "frames": [9, 7, 10], "level": "overhead", "weight": 3, "damage": 85, "posture": 180, "adv": [8, 4], "box": [0, 1590, -400, 1100]},
	"throw": {"name": "Throw", "cmd": "RK", "kind": "throw", "level": "throw", "clip": "throw", "frames": [7, 2, 28], "damage": 90, "posture": 150, "box": [0, 750], "break": "RK", "window": 10, "hold": 60, "swap": true},
	# hand and foot, and the blade drawn from behind him: pictures of moves.gd
	"wheel": {"name": "Wheel kick", "cmd": "RK", "from": "air", "clip": "wheel_kick", "frames": [5, 8, 9], "level": "overhead", "weight": 2, "damage": 60, "posture": 130, "adv": [7, 3], "box": [-700, 950, -200, 1000]},
	"sweep": {"name": "Leg sweep", "cmd": "2+RK", "clip": "leg_sweep", "frames": [12, 3, 34], "level": "low", "weight": 2, "damage": 38, "posture": 100, "adv": [0, -20], "effect": "knockdown", "box": [0, 790, 0, 420], "low": true, "go": [[2, 12, 20]]},
	"shove": {"name": "Shove", "cmd": "4+RK", "clip": "shove", "frames": [13, 3, 24], "level": "mid", "weight": 3, "damage": 20, "posture": 260, "adv": [2, -8], "push": [1300, 1100], "box": [0, 900, 600, 1400], "go": [[8, 14, 60]]},
	"drawn": {"name": "Drawn cut", "cmd": "4+RP", "clip": "draw_cut", "frames": [22, 4, 32], "level": "mid", "weight": 3, "damage": 110, "posture": 220, "adv": [0, -16], "box": [0, 1690, 500, 1600], "go": [[18, 25, 120]]},
	# the end of whoever staggers: no button of their own, fight.gd begins them and SCENES says what one sees
	"finish_pass": {"name": "Through", "kind": "throw", "level": "throw", "clip": "throw", "frames": [5, 2, 24], "damage": 400, "box": [0, 640], "hold": 78, "swap": true},
	"finish_three": {"name": "Three blows", "kind": "throw", "level": "throw", "clip": "throw", "frames": [5, 2, 24], "damage": 400, "box": [0, 640], "hold": 80},
	"finish_turn": {"name": "The last word", "kind": "throw", "level": "throw", "clip": "throw", "frames": [5, 2, 24], "damage": 460, "box": [0, 640], "hold": 92},
}
const COMBOS: Array[Dictionary] = [{"start": ["cut"], "then": ["heavy"]}]
const FINISHES: Array[String] = ["finish_pass", "finish_three", "finish_turn"]

## What one sees of a finish, step by step. me, they: [from step, clip, phase, from, to] of the picture. way: [step, mm] of the one who does it, from where the other one stands; minus: before him.
## strikes: [step, weight, height in mm]. The world stands still at each. near: how much closer the picture comes, 1.5 if nothing is said.
const SCENES: Dictionary = {
	"finish_pass": {
		"me": [[0, "thrust", "startup", 0.55, 1.0], [10, "pass", "active", 0.0, 1.0]],
		"they": [[0, "stagger", "loop", 0.0, 0.2], [13, "hurt_mid", "stun", 0.0, 0.3], [34, "sink", "stun", 0.0, 1.0]],
		"way": [[10, -1100], [15, 1300], [78, 1300]], "strikes": [[13, 4, 1100]], "line": 13},
	"finish_three": {
		"me": [[0, "row_3", "startup", 0.0, 1.0], [6, "row_3", "active", 0.0, 1.0], [12, "row_4", "startup", 0.0, 1.0], [18, "row_4", "active", 0.0, 1.0], [25, "rising_cut", "startup", 0.0, 1.0], [33, "rising_cut", "active", 0.0, 1.0], [48, "rising_cut", "recovery", 0.0, 1.0]],
		"they": [[0, "stagger", "loop", 0.0, 0.1], [6, "hurt_high", "stun", 0.0, 0.4], [18, "hurt_mid", "stun", 0.0, 0.5], [33, "launched", "stun", 0.1, 1.0], [56, "knockdown", "stun", 0.0, 1.0]],
		"near": 1.25, "way": [[6, -1000], [18, -960], [33, -1000], [80, -1000]], "strikes": [[6, 2, 1400], [18, 3, 1000], [33, 4, 1300]], "lift": [[33, 0], [44, 260], [56, 0]]},
	"finish_turn": {
		"me": [[0, "low_cut", "startup", 0.0, 1.0], [8, "low_cut", "active", 0.0, 1.0], [14, "low_cut", "recovery", 0.0, 0.8], [30, "pin", "startup", 0.0, 1.0], [46, "pin", "active", 0.0, 1.0], [66, "pin", "recovery", 0.0, 1.0]],
		"they": [[0, "stagger", "loop", 0.0, 0.1], [8, "hurt_low", "stun", 0.0, 0.3], [13, "sink", "stun", 0.62, 1.0], [27, "sink", "stun", 1.0, 1.0]],
		"way": [[8, -1100], [30, -1200], [46, -1060], [66, -1060], [92, -1200]], "strikes": [[8, 3, 300], [46, 4, 250]]},
}

## Two people. Everything that is not named is the same for both; "moves" changes single numbers of a move above.
const PEOPLE: Array[Dictionary] = [
	{"id": "hero", "name": "Hero", "hp": 1000, "walk_f": 38, "walk_b": 30, "dash": 110, "backdash": 100, "jump_f": 48, "jump_b": 42, "moves": {}},
	{"id": "rival", "name": "Rival", "hp": 1000, "walk_f": 33, "walk_b": 26, "dash": 96, "backdash": 88, "jump_f": 42, "jump_b": 38,
		"moves": {"cut": {"box": [0, 1780, 900, 1500]}, "cut_2": {"box": [0, 1780, 900, 1500]}, "heavy": {"damage": 105, "box": [0, 1830, 200, 1700]}, "low": {"box": [0, 1780, 0, 450]},
			"rise": {"box": [0, 1100, 500, 2500]}, "air_cut": {"box": [-200, 1700, -300, 1100]}, "air_heavy": {"box": [0, 1700, -400, 1100]}}},
]
## A picture that the rules ask for -> the one that these two have.
const CLIPS: Dictionary = {"guard_idle": "on_guard", "walk_b": "walk_f", "crouch_kick": "low_cut", "crouch_upper": "rising_cut", "hit_high": "hurt_high", "hit_mid": "hurt_mid", "hit_low": "hurt_low",
	"hit_crouch": "hurt_mid", "hit_air": "launched", "thrown": "launched"}
const RIVAL_LIGHT: Array[String] = ["3a1430", "8c2f4a", "e2604a", "ffb27a", "ffffff"]       # of his bar and his blade, dark to light
const RED: Color = Color("#ff3b30")                                                          # the sign of a blow that no guard stops

## Rows of the kit's strict test (FightCheck) that a small game does without.
const WITHOUT: Array[String] = ["lantern", "snuff", "command", "launch", "special", "super"]

## A button of the hero (kit/action/act_input.gd) -> a button of the rules. Jump is up.
const BUTTONS: Dictionary = {ActInput.LEFT: FightInput.LEFT, ActInput.RIGHT: FightInput.RIGHT, ActInput.UP: FightInput.UP, ActInput.DOWN: FightInput.DOWN, ActInput.JUMP: FightInput.UP,
	ActInput.ATTACK: FightInput.LP, ActInput.DASH: FightInput.RP, ActInput.SHOOT: FightInput.RK, ActInput.SPECIAL: GameFight.GUARD}


## His run and his jump stand in HERO in game/data.gd, in px like those of every hero of the studio: here they are turned into the measure of the rules.
static func rules() -> FightRules:
	var r := FightRules.classic_2d()
	for key: String in RULES:
		r.set(key, RULES[key])
	r.round_steps = roundi(r.round_steps * TIMES.clock)
	# the walls stand near the ends of ROOM, and both always fit into the picture: a camera shows nobody nearer to its edge than 12 % of it
	r.half_x = int((GameData.ROOM[0].length() * GameData.TILE * 0.5 - EDGE) / PX * TIMES.stage)
	r.max_gap = int(GameData.PICTURE.x * 0.75 / PX)
	var f := GameData.feel()
	var up := f.rise_steps * 0.95                      # a jump of a fighter is a little shorter than that of a runner
	r.gravity = maxi(roundi(2.0 * f.jump_height * 0.43 / PX / (up * up)), 2)
	r.jump_vy = roundi(sqrt(2.0 * r.gravity * f.jump_height * 0.43 / PX))
	r.hop_vy = roundi(r.jump_vy * 0.68)                # up only tapped: a small jump
	var cut: ActAttack = f.attacks.cut_3                # how much heavier than tested a blow feels, as everywhere in the studio
	var weight: float = cut.freeze / float(ActWeight.freeze(cut.felt())) if cut.freeze >= 0 else 1.0
	for i in r.pause_steps.size():
		r.pause_steps[i] = roundi(r.pause_steps[i] * weight)
	return r


## slow: steps more for the rival to wind up, so that a beginner sees his blows come.
static func fighter(who: int, slow: int = 0) -> FightData:
	var d: Dictionary = PEOPLE[who].duplicate(true)
	var own: Dictionary = d.moves
	d.merge({"kind": "classic_2d", "moves": MOVES.duplicate(true), "combos": COMBOS.duplicate(true)}, true)
	for id: String in own:
		d.moves[id].merge(own[id], true)
	d.hp = maxi(roundi(d.hp * TIMES.health), 100)
	for m: Dictionary in d.moves.values():
		m.damage = maxi(roundi(m.damage * TIMES.harm), 1)
		m.erase("red")                                  # these two are read by fight.gd
		m.erase("posture")
		if who == 1 and slow > 0 and m.get("kind", "") != "throw" and m.get("from", "") != "air":
			var part := slow if m.frames[0] < 10 else slow / 2
			m.frames[0] += part
			for go: Array in m.get("go", []):
				go[0] += part
				go[1] += part
			for way: Dictionary in m.get("next", []):
				way.at += part
		if m.get("kind", "") in ["", "string"]:
			m.armor = [1, m.frames[0], 0]             # fight.gd says when
	if who == 0:
		var f := GameData.feel()
		for one: Array in [["walk_f", f.run_speed / 5.75], ["walk_b", f.run_speed / 5.75], ["dash", f.dash_speed / 10.0], ["backdash", f.dash_speed / 10.0], ["jump_f", f.run_speed / 5.75], ["jump_b", f.run_speed / 5.75]]:
			d[one[0]] = maxi(roundi(d[one[0]] * one[1]), 6)
	return FightData.from_dict(d)


## level: of the rival, 1 to 5.
static func sim(number: int = 1, level: int = RIVAL) -> GameFight:
	var f := GameFight.new(rules(), fighter(0), fighter(1, GameMind.LEVELS[clampi(level, 1, 5)].slow), number)
	f.window = PackedInt32Array([GameMind.LEVELS[clampi(level, 1, 5)].window, 3])       # his own is short: he repels when he means to
	return f


## The buttons held in a step, as the rules want them.
static func bits(held: int) -> int:
	var out := 0
	for one: int in BUTTONS:
		if held & one:
			out |= BUTTONS[one]
	return out
