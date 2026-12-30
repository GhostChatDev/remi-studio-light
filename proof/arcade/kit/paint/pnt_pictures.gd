class_name PntPictures
extends Node2D
## Own drawings for a blow, instead of the live body: a folder  <figure>/blows/<blow>/  with 01.png, 02.png ... and a short text  timing.txt:
##   tall 480             px from sole to crown in the drawings
##   feet 300 610         where the feet stand in them
##   startup 1 2          these drawings, spread over the steps of the wind-up
##   active 3 4           the first of these is the contact, it stays while the hit stops the time
##   recovery 5 6
## They look to the right. tools/pictures/pnt_blow.py makes such a folder from your pictures and checks it. No screen is needed to read it.

const PHASES: Array[String] = ["startup", "active", "recovery"]

var blows: Dictionary = {}                 # name -> {tall, feet, startup: [Texture2D], ...}
var problems: Array[String] = []
var tall: float = 240.0
var _now: Texture2D = null
var _blow: Dictionary = {}


## null: this figure has none.
static func of(folder: String, how_tall: float) -> PntPictures:
	var at := folder.path_join("blows")
	if not DirAccess.dir_exists_absolute(at) and ResourceLoader.list_directory(at).is_empty():
		return null
	var p := PntPictures.new()
	p.tall = how_tall
	for name in ResourceLoader.list_directory(at):
		if name.ends_with("/"):
			p.read(at.path_join(name.trim_suffix("/")), name.trim_suffix("/"))
	for s in p.problems:
		push_warning("PntPictures: " + s)
	return p if not p.blows.is_empty() else null


func read(folder: String, name: String) -> void:
	var file := folder.path_join("timing.txt")
	if not FileAccess.file_exists(file):
		problems.append("%s: timing.txt is missing" % name)
		return
	var b := {"tall": 0.0, "feet": Vector2.INF}
	for line in FileAccess.get_file_as_string(file).split("\n"):
		var w := line.get_slice("//", 0).strip_edges().split(" ", false)
		if w.is_empty():
			continue
		if w[0] == "tall" and w.size() == 2:
			b.tall = float(w[1])
		elif w[0] == "feet" and w.size() == 3:
			b.feet = Vector2(float(w[1]), float(w[2]))
		elif w[0] in PHASES:
			var list := []
			for i in range(1, w.size()):
				var t := _picture(folder.path_join("%02d" % int(w[i])))
				if t == null:
					problems.append("%s: there is no drawing %02d" % [name, int(w[i])])
				else:
					list.append(t)
			b[w[0]] = list
		else:
			problems.append("%s: timing.txt does not know \"%s\". It knows tall, feet, startup, active, recovery" % [name, line.strip_edges()])
	if b.tall <= 0.0 or b.feet == Vector2.INF:
		problems.append("%s: timing.txt must say  tall <px>  and  feet <x> <y>" % name)
	elif (b.get("active", []) as Array).is_empty():
		problems.append("%s: no contact drawing: the line  active  must name at least one" % name)
	else:
		blows[name] = b


static func _picture(path: String) -> Texture2D:
	for ending: String in [".png", ".webp"]:
		if ResourceLoader.exists(path + ending):
			return load(path + ending)
		if FileAccess.file_exists(path + ending):
			var img := Image.load_from_file(path + ending)
			return ImageTexture.create_from_image(img) if img != null else null
	return null


## Which drawing of a phase stands at t: 0 to 1. The first of "active" only at t 0 or for its share.
static func which(count: int, t: float) -> int:
	return clampi(int(t * count), 0, count - 1)


## True: a drawing is shown, so the body is not.
func show_blow(blow: String, state: Dictionary, facing: float) -> bool:
	var old := _now
	_now = null
	if blows.has(blow):
		_blow = blows[blow]
		var list: Array = _blow.get(state.phase, [])
		if not list.is_empty():
			_now = list[which(list.size(), state.t)]
	scale = Vector2(facing, 1)
	if _now != old:
		queue_redraw()
	return _now != null


func _draw() -> void:
	if _now != null:
		var k: float = tall / float(_blow.tall)
		draw_set_transform(-(_blow.feet as Vector2) * k, 0.0, Vector2.ONE * k)
		draw_texture(_now, Vector2.ZERO)
