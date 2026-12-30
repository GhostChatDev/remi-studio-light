class_name CmbCounter
extends Node
## Counts the hits of a chain, gives rewards for long ones and a rank for changing moves. All numbers: "counter" in the list of the hero.
##   var counter := CmbCounter.new(); world.add_child(counter); counter.follow(hero)     it hears every CmbFoe by itself
##   counter.reached.connect(func(reward: Dictionary) -> void: ...)                      a chime, a picture, a word: reward.id
## A chain ends after `lasts` steps without a hit, or when she is hurt; then `ended` tells the hits and the extra XP for those beaten in it.

signal grew(count: int)
signal reached(reward: Dictionary)
signal ranked(rank: int)               # 0 to 4, by variety
signal ended(count: int, xp: int, by_hurt: bool)

static var current: CmbCounter = null

var count: int = 0
var left: int = 0
var best: int = 0
var xp: int = 0                        # all of it so far, with the extra of the chains that are over
var bonus: float = 0.0                 # extra part of the XP of this chain
var style: float = 0.0
var rank: int = 0
var best_rank: int = 0
var numbers: Dictionary = {}
var hero: ActHero = null
var _chain_xp: int = 0
var _last: Array[String] = []          # the moves that hit last, one entry for each blow
var _heard: Dictionary = {}


func _init() -> void:
	process_physics_priority = 30


func _enter_tree() -> void:
	current = self
	get_tree().node_added.connect(_meet)
	for f in CmbFoe.all:
		_meet(f)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_meet)
	if current == self:
		current = null


func _meet(n: Node) -> void:
	if n is CmbFoe and not n.is_connected("struck", _struck):
		n.connect("struck", _struck)
		n.connect("died", _beaten)


func follow(who: ActHero) -> void:
	hero = who
	if who is CmbHero:
		numbers = (who as CmbHero).list.data.counter
	who.was_hurt.connect(func(_damage: int) -> void: lose(true))


func _struck(_foe: CmbFoe, hit: Dictionary, _guarded: bool) -> void:
	hit_by(hit.get("name", "hit"))


## One hit. Two foes in one blow are two hits, but for the rank only one move.
func hit_by(move: String) -> void:
	count += 1
	left = int(numbers.get("lasts", 120))
	best = maxi(best, count)
	_style_of(move)
	grew.emit(count)
	for r: Dictionary in numbers.get("rewards", []):
		if int(r.at) == count:
			_reward(r)


func _reward(r: Dictionary) -> void:
	bonus = maxf(bonus, r.get("xp", 0.0))
	if hero != null:
		if r.get("heal", 0.0) > 0.0:
			hero.heal(ceili(hero.feel.max_hp * float(r.heal)))
		if hero is CmbHero and r.has("meter"):
			(hero as CmbHero).spin.fill(r.meter)
	reached.emit(r)


## A move counts full when it is new, less for each time it is among the last ones.
func _style_of(move: String) -> void:
	var now := Engine.get_physics_frames()
	if _heard.get("move", "") == move and now - int(_heard.get("at", -99)) < 4:
		return
	_heard = {"move": move, "at": now}
	style += 10.0 / pow(1.0 + _last.count(move), 1.5)
	_last.append(move)
	while _last.size() > int(numbers.get("looks_back", 8)):
		_last.pop_front()
	_rank()


func _rank() -> void:
	var is_ := 0
	var steps: Array = numbers.get("ranks", [0])
	for i in steps.size():
		if style >= float(steps[i]):
			is_ = i
	if is_ != rank:
		rank = is_
		best_rank = maxi(best_rank, rank)
		ranked.emit(rank)


## A beaten foe that falls out of the world says it twice.
func _beaten(foe: ActFoe) -> void:
	if foe.has_meta("counted"):
		return
	foe.set_meta("counted", true)
	_chain_xp += int(foe.data.get("xp", 0))


func lose(by_hurt: bool = false) -> void:
	if count == 0:
		return
	var n := count
	var gain := roundi(_chain_xp * (1.0 + bonus))
	xp += gain
	count = 0
	left = 0
	bonus = 0.0
	_chain_xp = 0
	style = 0.0
	_last.clear()
	_heard = {}
	_rank()
	ended.emit(n, gain, by_hurt)


func _physics_process(_delta: float) -> void:
	if count == 0 or not ActStep.running():
		return
	left -= 1
	style = maxf(style - float(numbers.get("fades", 6.0)) / 60.0, 0.0)
	_rank()
	if left <= 0:
		lose()
