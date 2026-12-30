class_name CmbMote
extends Node2D
## The companion: a small light that follows softly, throws the sparks the hero asks for, and notices things. What she says is an id; the game has the words.
##   var mote := CmbMote.new(); world.add_child(mote); mote.follow(hero)
##   mote.said.connect(func(id: String, how: Dictionary) -> void: ...)      ids: SAYS. Each at most once in `every` steps, so she is no chatterbox
## Her picture: `painter` = func(mote: CmbMote) -> void, or the moth of this file.

signal said(id: String, how: Dictionary)
signal threw(kind: String)

## id -> steps until she may say it again. A game leaves out what it does not want: mote.quiet = ["full"]
const SAYS: Dictionary = {
	"behind": 240,                     # a foe behind the hero is about to strike: how.foe
	"five": 600,                       # a foe carries all the marks it can: now the spin
	"full": 900,                       # the meter is full again
	"low": 1200,                       # the hero has a quarter of her health
	"open": 300,                       # a guard broke: how.foe
	"chain": 60,                       # a reward of the counter: how.reward
	"empty": 300,                      # she wants to spin and the meter is not full enough
}
const SPRING: float = 0.03
const KEEP: float = 0.84

var hero: CmbHero = null
var vel: Vector2 = Vector2.ZERO
var steps: int = 0
var quiet: Array[String] = []
var flash: int = 0                     # steps she shines after a throw
var painter: Callable = Callable()
var _told: Dictionary = {}
var _was_full: bool = true


func _init() -> void:
	z_index = 21
	process_physics_priority = 2       # after the hero, before the sparks


func follow(who: CmbHero) -> void:
	hero = who
	position = _place()
	hero.spark_wanted.connect(_throw)
	if CmbSparks.current != null:
		CmbSparks.current.stuck.connect(func(foe: CmbFoe, _kind: String, marks: int) -> void:
			if marks >= int(hero.list.data.sparks.most_marks) and hero.spin.ready():
				say("five", {"foe": foe}))
	if CmbCounter.current != null:
		CmbCounter.current.reached.connect(func(r: Dictionary) -> void: say("chain", {"reward": r.id, "at": int(r.at)}))


func say(id: String, how: Dictionary = {}) -> void:
	if id in quiet or steps < int(_told.get(id, 0)):
		return
	_told[id] = steps + int(SAYS.get(id, 60))
	said.emit(id, how)


## Over the shoulder that she does not look over; in the spin right above her.
func _place() -> Vector2:
	var h := float(hero.feel.size.y)
	if hero.st == "spin":
		return hero.position + Vector2(sin(steps * 0.3) * 0.3, -1.45) * h
	return hero.position + Vector2(-hero.facing * 0.42 + sin(steps / 31.0) * 0.06, -1.12 + sin(steps / 19.0) * 0.05) * h


func _throw(kind: String) -> void:
	if CmbSparks.current == null:
		return
	flash = 10
	CmbSparks.current.throw(kind, position, hero.facing, hero.st == "spin")
	vel += Vector2(hero.facing * 0.02, 0) * hero.feel.size.y
	threw.emit(kind)


func _physics_process(_delta: float) -> void:
	if ActStep.running() and is_instance_valid(hero):
		steps += 1
		flash = maxi(flash - 1, 0)
		vel = (vel + (_place() - position) * SPRING) * KEEP
		position += vel
		if position.distance_to(hero.position) > hero.feel.size.y * 6.0:
			position = _place()        # the hero was put elsewhere
		_notice()
	queue_redraw()


func _notice() -> void:
	if hero.hp > 0 and hero.hp * 4 <= hero.feel.max_hp:
		say("low")
	var full: bool = hero.spin.meter >= float(hero.spin.numbers.meter)
	if full and not _was_full:
		say("full")
	_was_full = full
	if hero.held & ActInput.SPECIAL and hero.st in ["stand", "air"] and not hero.spin.ready():
		say("empty")
	for f in CmbFoe.all:
		if f.st == "warn" and (f.position.x - hero.position.x) * hero.facing < 0.0:
			say("behind", {"foe": f})
		if f.st == "dizzy" and f.t == 1:
			say("open", {"foe": f})


func _draw() -> void:
	if painter.is_valid():
		painter.call(self)
	elif is_instance_valid(hero):
		CmbDoll.moth(self, hero.feel.size.y, steps, Color(hero.list.data.sparks.kinds[hero.spark_kind].colour), flash)
