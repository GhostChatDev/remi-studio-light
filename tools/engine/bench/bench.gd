extends Node
## Measures how many steps per second an engine manages when nothing makes it wait, and says which classes it has.
## Every part runs the same steps several times; of each step the fastest time counts, so that other
## programs on the machine disturb little. The numbers go to the console as "BENCH <part> <steps per second>".

const STEPS: int = 200
const AGAIN: int = 5
const LONG: int = 9000               # ms at least for a part: the browser compiles what is used much a second time, better, and that takes a while
const WARM: int = 20                 # steps at the start of a run that do not count: things fall into place

var world: Node
var best := PackedFloat64Array()
var step: int = 0
var last: int = 0
var frame: int = -1


func _ready() -> void:
	print("STARTED")
	for named in ClassDB.get_class_list():
		var members := ClassDB.class_get_method_list(named, true).map(func(m: Dictionary) -> String: return m.name)
		members.append_array(ClassDB.class_get_property_list(named, true).map(func(m: Dictionary) -> String: return m.name))
		print("CLASS %s %s" % [named, ",".join(members.filter(func(m: String) -> bool: return m.is_valid_ascii_identifier()))])
	set_physics_process(false)
	await get_tree().create_timer(1.5).timeout       # the browser finishes its own work first
	_chunks("logic", _logic.bind(_crowd()))
	await _steps("solid2d", load("res://bench_2d.gd"))
	if ClassDB.class_exists("Node3D"):
		await _steps("solid3d", load("res://bench_3d.gd"))
		var people: Object = load("res://bench_3d.gd").new()
		people.set("heap", false)
		add_child(people)
		people.call("make_people")
		_chunks("bodies3d", Callable(people, "move_people"))
		people.queue_free()
	print("BENCH done 0")


## Work of our own, one call after the other.
func _chunks(part: String, work: Callable) -> void:
	best.resize(STEPS / 4)
	best.fill(INF)
	var began := Time.get_ticks_msec()
	var run := 0
	while run < AGAIN or Time.get_ticks_msec() - began < LONG:
		run += 1
		for i in best.size():
			var from := Time.get_ticks_usec()
			work.call(i)
			best[i] = minf(best[i], Time.get_ticks_usec() - from)
	_say(part)


## Steps of the engine: 1/60 s each, as many in one picture as go in.
func _steps(part: String, made: GDScript) -> void:
	Engine.physics_ticks_per_second = 6000
	Engine.time_scale = 100.0
	Engine.max_physics_steps_per_frame = 40
	best.resize(STEPS)
	best.fill(INF)
	var began := Time.get_ticks_msec()
	var run := 0
	while run < AGAIN or Time.get_ticks_msec() - began < LONG:
		run += 1
		world = made.new()
		add_child(world)
		step = -WARM
		frame = -1
		set_physics_process(true)
		while step < STEPS:
			await get_tree().process_frame
		set_physics_process(false)
		world.queue_free()
		await get_tree().process_frame
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	_say(part)


## The time from one step to the next holds all of a step: scripts, solids, contacts. Not counted: the first step of a picture.
func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	if frame == Engine.get_process_frames() and step >= 0 and step < STEPS:
		best[step] = minf(best[step], now - last)
	step += 1
	frame = Engine.get_process_frames()
	last = Time.get_ticks_usec()


func _say(part: String) -> void:
	var sum := 0.0
	var counted := 0
	for time in best:
		if time < INF:
			sum += time
			counted += 1
	print("BENCH %s %.2f" % [part, counted * 1e6 / sum])


func _crowd() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in 160:
		out.append({"at": Vector2(i % 16, i / 16) * 20.0, "way": Vector2.RIGHT.rotated(i), "life": 100, "name": "foe_%d" % i})
	return out


## What scripts of games do all day: vectors, arrays, dictionaries, calls, a little text.
func _logic(_i: int, crowd: Array[Dictionary]) -> void:
	for me in crowd:
		var push := Vector2.ZERO
		for other in crowd:
			var away: Vector2 = me.at - other.at
			var far := away.length_squared()
			if far > 0.0 and far < 900.0:
				push += away / far
		me.way = (me.way + push).limit_length(3.0)
		me.at += _kept(me.at, me.way)
		if me.life > 0 and me.name.begins_with("foe_"):
			me.life = maxi(1, me.life - int(push.length()))


func _kept(at: Vector2, way: Vector2) -> Vector2:
	return Vector2(-way.x if absf(at.x + way.x) > 400.0 else way.x, -way.y if absf(at.y + way.y) > 400.0 else way.y)
