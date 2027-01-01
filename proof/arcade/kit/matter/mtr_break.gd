class_name MtrBreak
extends Node2D
## What a hand of matter leaves on a foe: it runs over him from the point of the blow, cracks in the hit stop and shatters. One line:
##   MtrBreak.strike(foe, at, way, "ice")           at: the point that was touched, way: where the blow goes, both as the foe's parent sees them; or hand.breaks_on(foe) (MtrHand)
## how: box Rect2 of the foe (else foe.box(), or round him), tall: body height of the hero in px, floor: y of the ground the pieces come down on, stop: steps both stand still
## (MtrRules.BLOW; 0: the game stops by itself), room: the light of the place, hard: true for a pixel hero
## All six take as long, stop as long and hurt as much (MtrRules.harm says how much). They differ only in how they go to pieces:
##   ice long crystals snap, turn and lie down     fire a black crust bursts along its glowing cracks     earth blunt clods fall short     light a pane flies apart in slivers
##   water a skin bulges and a crown shoots up     wind torn arcs draw in and a whirl lets go, with leaves
## Every breaking is a node of its own (MtrBurst) with ONE list of triangles of one painted sheet. Nothing is left afterwards.

const MOST: int = 3                        # breakings at once; the oldest goes

static var current: MtrBreak = null

var list: Array[MtrBurst] = []
var made: int = 0
var room: Color = Color.WHITE              # the light of the place
var glows: bool = true                     # fire and light shine on him while they crack
var packets: int = 0                       # lists of triangles in the last picture, for tests


static func strike(foe: Node2D, at: Vector2, way: Vector2, matter: String, how: Dictionary = {}) -> MtrBreak:
	var home := foe.get_parent()
	if not is_instance_valid(current) or current.get_parent() != home:
		current = MtrBreak.new()
		current.name = "matter_breaks"
		current.z_index = foe.z_index + 2
		home.add_child(current)
	current.begins(foe, at, way, matter, how)
	return current


func _init() -> void:
	process_physics_priority = 96              # after the hands (MtrHand, 95)


static func box_of(foe: Node2D, tall: float) -> Rect2:
	if foe != null and foe.has_method("box"):
		return Rect2(foe.call("box"))
	return Rect2((foe.position if foe != null else Vector2.ZERO) + Vector2(-0.22, -0.95) * tall, Vector2(0.44, 0.95) * tall)


func begins(foe: Node2D, at: Vector2, way: Vector2, matter: String, how: Dictionary = {}) -> void:
	var m := MtrMatter.open(matter)
	if m == null:
		return
	var told := {"tall": 240.0, "room": room, "stop": MtrRules.BLOW.stop, "hard": false}
	told.merge(how, true)
	if not told.has("box"):
		told["box"] = box_of(foe, told.tall)
	if not told.has("floor"):
		told["floor"] = (told.box as Rect2).end.y
	made += 1
	var b := MtrBurst.new(m, foe, at, way, told, made)
	b.glows = glows
	add_child(b)
	list.append(b)
	if list.size() > MOST:
		(list.pop_front() as MtrBurst).queue_free()
	ActStep.freeze(int(told.stop))


func _physics_process(_delta: float) -> void:
	step(ActStep.running())


func step(running: bool) -> void:
	for b: MtrBurst in list.duplicate():
		if not b.step(running):
			list.erase(b)
			b.queue_free()
	packets = list.size()
