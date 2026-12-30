class_name FightMove
extends RefCounted
## One move, read from its data into plain whole numbers so the fight can use it fast.
## Step 1 is the first step of the move; it can hit from step `startup` on, for `active` steps, then `recovery` steps follow.

enum Kind { NORMAL, COMMAND, STRING, SPECIAL, SUPER, THROW, LANTERN, SNUFF, GETUP }
enum Level { HIGH, MID, LOW, OVERHEAD, THROW }
enum Effect { NONE, LAUNCH, KNOCKDOWN, CRUMPLE, SPLAT, BOUND }
enum From { STAND = 1, CROUCH = 2, RISE = 4, AIR = 8, RUN = 16, SIDE = 32, DOWN = 64 }

const KINDS: Array[String] = ["normal", "command", "string", "special", "super", "throw", "lantern", "snuff", "getup"]
const LEVELS: Array[String] = ["high", "mid", "low", "overhead", "throw"]
const EFFECTS: Array[String] = ["none", "launch", "knockdown", "crumple", "splat", "bound"]
const FROMS: Dictionary = {"stand": 1, "crouch": 2, "rise": 4, "air": 8, "run": 16, "side": 32, "down": 64, "string": 0}
const KEYS: Array[String] = ["name", "cmd", "from", "kind", "clip", "frames", "level", "damage", "weight", "adv", "box", "wide", "effect", "vy", "ch", "ch_vy",
	"push", "track", "go", "rise", "duck", "hop", "low", "armor", "safe", "cancel", "next", "cost", "gain", "break", "window", "hold", "swap", "shot", "ground",
	"pop", "points", "shove", "want"]
const BOX_HEIGHTS: Array = [[1150, 1650], [450, 1500], [0, 420], [350, 1750], [600, 1400]]

var index: int = -1
var id: String = ""
var name: String = ""
var cmd: String = ""
var clip: String = ""
var kind: Kind = Kind.NORMAL
var level: Level = Level.MID
var weight: int = 1                 # 1 light, 2 middle, 3 heavy, 4 super: hit pause and size of the spark
var from: int = 1
var motion: int = 0
var dir: int = 5
var buttons: int = 0
var score: int = 0                  # the more exact command wins

var startup: int = 10
var active: int = 2
var recovery: int = 15
var total: int = 26
var damage: int = 0
var adv_hit: int = 0                # steps the attacker may act before the other one
var adv_block: int = 0
var hitstun: int = 0
var blockstun: int = 0
var effect: Effect = Effect.NONE
var vy: int = 0                     # mm per step upward for launch
var counter_effect: Effect = Effect.NONE
var counter_vy: int = 0
var push: int = 300                 # mm the other one slides on hit
var push_block: int = 200
var pop: int = 60                   # mm per step upward when it hits a body in the air
var want: int = 0                   # how much the computer player likes this move, on top of what it is worth; 10 is an ordinary move
var points: int = 1                 # juggle points it uses
var shove: int = 14                 # mm per step a body in the air is carried along

var near: int = 0                   # box in front of the attacker, mm
var far: int = 900
var low_y: int = 0
var high_y: int = 0
var wide: int = 160                 # half width across the line of attack
var track_left: int = 0             # how fast it turns after a side step, 1/1000 of the distance per step
var track_right: int = 0

var go: PackedInt32Array = []       # from step, to step, mm per step forward; three numbers each
var rise_from: int = 0
var rise_to: int = -1
var rise_height: int = 0
var duck_from: int = 0
var duck_to: int = -1
var hop_from: int = 0
var hop_to: int = -1
var safe_from: int = 0
var safe_to: int = -1
var low_body: bool = false          # done crouching, ends crouching
var armor_from: int = 0
var armor_to: int = -1
var armor_hits: int = 0
var hits_down: bool = false         # can hit someone who lies on the floor

var cancel_kinds: int = 0           # bits 1 << Kind
var cancel_ids: PackedInt32Array = []
var next: Array[PackedInt32Array] = []   # buttons, dir, target move, first step, last step, step it starts, only on hit
var meter_cost: int = 0
var meter_gain: int = 0

var break_buttons: int = 0
var break_window: int = 0
var hold_steps: int = 60
var swap: bool = false              # throw that changes sides

var shot_speed: int = 0             # more than 0: it sends a shot at the first active step
var shot_life: int = 0
var shot_y: int = 0
var shot_size: int = 0


static func pair(value: Variant, a: int, b: int) -> PackedInt32Array:
	if value is Array and value.size() >= 2:
		return [int(value[0]), int(value[1])]
	return [a, b]


## Reads one entry of the data. Links to other moves are filled in later by FightData.
static func read(move_id: String, d: Dictionary, pauses: PackedInt32Array) -> FightMove:
	var m := FightMove.new()
	m.id = move_id
	m.name = d.get("name", move_id)
	m.cmd = d.get("cmd", "")
	m.clip = d.get("clip", "")
	m.kind = maxi(0, KINDS.find(d.get("kind", "normal"))) as Kind
	m.level = maxi(0, LEVELS.find(d.get("level", "mid"))) as Level
	m.weight = clampi(int(d.get("weight", 1)), 1, 4)
	var command: Dictionary = FightInput.parse(m.cmd)
	if not command.is_empty():
		m.motion = command.motion
		m.dir = command.dir
		m.buttons = command.buttons
	m.from = 0
	for word in String(d.get("from", "stand,crouch" if m.dir <= 3 else "stand")).split(",", false):
		m.from |= int(FROMS.get(word, 0))
	var length: int = String(FightInput.MOTIONS.find_key(m.motion)).replace("[", "").replace("]", "").length() if m.motion != 0 else 0
	var pressed: int = 0
	for bit: int in FightInput.NAMES.values():
		pressed += 1 if m.buttons & bit else 0
	m.score = length * 100 + pressed * 30 + (0 if m.dir == 5 else (12 if m.dir % 2 == 1 else 10))
	var frames: Array = d.get("frames", [10, 2, 15])
	m.startup = int(frames[0])
	m.active = int(frames[1])
	m.recovery = int(frames[2])
	m.total = m.startup - 1 + m.active + m.recovery
	m.damage = int(d.get("damage", 0))
	var adv := pair(d.get("adv"), 0, 0)
	m.adv_hit = adv[0]
	m.adv_block = adv[1]
	var left: int = m.total - m.startup
	if d.has("shot"):
		left -= pauses[m.weight]   # a shot stops only the one it hits, the thrower goes on
		var shot: Dictionary = d.shot
		m.shot_speed = int(shot.get("speed", 60))
		m.shot_life = int(shot.get("life", 90))
		m.shot_y = int(shot.get("y", 1050))
		m.shot_size = int(shot.get("size", 180))
	m.hitstun = left + m.adv_hit
	m.blockstun = left + m.adv_block
	m.effect = maxi(0, EFFECTS.find(d.get("effect", "none"))) as Effect
	m.vy = int(d.get("vy", 130))
	m.counter_effect = maxi(0, EFFECTS.find(d.get("ch", "none"))) as Effect
	m.counter_vy = int(d.get("ch_vy", m.vy))
	var push := pair(d.get("push"), 180 + 130 * m.weight, 140 + 110 * m.weight)
	m.push = push[0]
	m.push_block = push[1]
	m.pop = int(d.get("pop", 52 + 6 * m.weight))
	m.points = int(d.get("points", 1))
	m.want = int(d.get("want", 0))
	m.shove = int(d.get("shove", 4 + 5 * m.weight))
	var box: Array = d.get("box", [0, 900])
	var heights: Array = [-150, 900] if m.from == From.AIR else BOX_HEIGHTS[m.level]
	m.near = int(box[0])
	m.far = int(box[1])
	m.low_y = int(box[2] if box.size() > 3 else heights[0])
	m.high_y = int(box[3] if box.size() > 3 else heights[1])
	m.wide = int(d.get("wide", 160))
	var track := pair(d.get("track"), 0, 0)
	m.track_left = track[0]
	m.track_right = track[1]
	for part: Array in d.get("go", []):
		m.go.append_array([int(part[0]), int(part[1]), int(part[2])])
	if m.kind == Kind.STRING and not d.has("go"):
		m.go = [2, m.startup - 1, 15]   # a follow-up always steps in a little
	var rise: Array = d.get("rise", [0, -1, 0])
	m.rise_from = int(rise[0])
	m.rise_to = int(rise[1])
	m.rise_height = int(rise[2])
	var span := pair(d.get("duck"), 0, -1)
	m.duck_from = span[0]
	m.duck_to = span[1]
	span = pair(d.get("hop"), 0, -1)
	m.hop_from = span[0]
	m.hop_to = span[1]
	span = pair(d.get("safe"), 0, -1)
	m.safe_from = span[0]
	m.safe_to = span[1]
	m.low_body = d.get("low", false)
	var armor: Array = d.get("armor", [0, -1, 0])
	m.armor_from = int(armor[0])
	m.armor_to = int(armor[1])
	m.armor_hits = int(armor[2])
	m.hits_down = d.get("ground", false)
	m.meter_cost = int(d.get("cost", 0))
	m.meter_gain = int(d.get("gain", 15 + 15 * m.weight))
	if m.level == Level.THROW:
		m.break_window = int(d.get("window", 0))
		m.break_buttons = FightInput.parse(d.get("break", "")).get("buttons", 0)
		m.hold_steps = int(d.get("hold", 60))
		m.swap = d.get("swap", false)
	return m


func launches() -> bool:
	return effect == Effect.LAUNCH


## True when the follow-up `adv_hit` means something: the other one stays on its feet.
func keeps_standing() -> bool:
	return effect == Effect.NONE and level != Level.THROW


## Mm it goes forward by itself until its first active step.
func travel() -> int:
	var sum: int = 0
	for i in range(0, go.size(), 3):
		sum += maxi(0, mini(go[i + 1], startup) - go[i] + 1) * go[i + 2]
	return sum


## From how far away (middle to middle) it can hit someone who stands still.
func reach(hurt_radius: int) -> int:
	return travel() + far + hurt_radius if shot_speed == 0 else 3000


## The presses that make this move: arrays of [direction, buttons, steps], first to last.
func presses() -> Array:
	var out: Array = []
	match FightInput.MOTIONS.find_key(motion):
		"66": out = [[6, 0, 2], [5, 0, 2], [6, buttons, 2]]
		"44": out = [[4, 0, 2], [5, 0, 2], [4, buttons, 2]]
		"[4]6": out = [[1, 0, FightInput.CHARGE_STEPS + 2], [6, buttons, 2]]
		"[2]8": out = [[1, 0, FightInput.CHARGE_STEPS + 2], [8, buttons, 2]]
		null: out = [[dir, buttons, 2]]
		var text:
			for letter in String(text):
				out.append([letter.to_int(), 0, 2])
			out[-1][1] = buttons
	return out
