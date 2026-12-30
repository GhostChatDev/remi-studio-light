extends Node2D
## The stage of kit combo with everybody painted, for kit/look (needs the kits combo and look in the project):
##   kit/look/film.sh row rise_row spin run crowd stage=kit/paint wear=res://art/kesra
## More words: mote=res://art/mote   foes=grunt:res://art/lancer,plated:res://art/hulk   (kind:folder; dummy:... is the one that is hit)

const YARD: String = "res://kit/combo/tools/look_stage.gd"

var words: Dictionary = {}
var yard: Node2D = null
var folders: Dictionary = {}


func _init() -> void:
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.substr(word.find("=") + 1)
	for pair in String(words.get("foes", "")).split(",", false):
		folders[pair.get_slice(":", 0)] = pair.substr(pair.find(":") + 1)
	if not ResourceLoader.exists(YARD):
		push_error("this stage needs the kit combo: copy it into kit/")
		return
	yard = (load(YARD) as GDScript).new()


func look_for(move: String) -> void:
	if yard != null:
		yard.call("look_for", move)


func _ready() -> void:
	process_physics_priority = -90
	if yard == null:
		return
	add_child(yard)
	var s: Object = yard.get("hands").s
	var skin := PntSkin.wear(s.get("hero"), words.get("wear", "res://art/kesra"))
	if skin != null:
		_light(skin)
	if words.has("mote") and s.get("mote") != null:
		_light(PntSkin.wear(s.get("mote"), words.mote))


func _light(skin: PntSkin) -> void:
	skin.light(Color("#fff0de"), Color("#ffd9a0"), Vector2(-0.85, -0.5))


## Foes that came just now get their figure.
func _physics_process(_delta: float) -> void:
	if folders.is_empty() or yard == null:
		return
	for f: Node2D in _all():
		var folder: String = folders.get(f.get("kind_name"), "")
		if folder != "" and not f.has_meta("painted"):
			f.set_meta("painted", true)
			_light(PntSkin.wear(f, folder))


func _all() -> Array:
	return (load("res://kit/combo/cmb_foe.gd") as GDScript).get("all")
