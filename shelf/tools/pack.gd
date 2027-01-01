extends SceneTree
## Fills art/shelf/ again from the pinned clones named in shelf.json:
##   godot --headless --path shelf -s tools/pack.gd -- <folder with the clones>     (KayKit-Game-Assets_KayKit-Character-Pack-Adventures-1.0 and so on)
## A model is taken as it is, but for three things: its animations go out (all bodies share one library, the item `moves`), the picture stands
## beside the file instead of inside it (one picture for all pieces: change it, and all of them change), and .gltf + .bin become one .glb.
## Pictures and licences are copied byte for byte. No script of a source is run.

const KIT: String = "KayKit-Game-Assets_KayKit-"
const HEROES: String = KIT + "Character-Pack-Adventures-1.0/addons/kaykit_character_pack_adventures/"
const BONES: String = KIT + "Character-Pack-Skeletons-1.0/addons/kaykit_character_pack_skeletons/"
const DUNGEON: String = KIT + "Dungeon-Remastered-1.0/addons/kaykit_dungeon_remastered/"
const LIGHTS: String = "RPicster_Godot-particle-and-vfx-textures/"

## Item -> source folder, models (without ending), pictures, licence.
const MODELS: Array[Dictionary] = [
	{"item": "knight", "from": HEROES, "in": "Characters/gltf", "models": ["Knight"], "pictures": ["knight_texture"]},
	{"item": "rogue", "from": HEROES, "in": "Characters/gltf", "models": ["Rogue_Hooded"], "pictures": ["rogue_texture"]},
	{"item": "skeleton_warrior", "from": BONES, "in": "Characters/gltf", "models": ["Skeleton_Warrior"], "pictures": ["skeleton_texture"]},
	{"item": "skeleton_minion", "from": BONES, "in": "Characters/gltf", "models": ["Skeleton_Minion"], "pictures": ["skeleton_texture"]},
	{"item": "weapons", "from": HEROES, "in": "Assets/gltf", "models": ["sword_1handed", "sword_2handed", "dagger", "axe_1handed", "axe_2handed", "crossbow_1handed", "crossbow_2handed",
		"arrow", "staff", "wand", "spellbook_open", "shield_round", "shield_square", "shield_badge", "shield_spikes"], "pictures": ["knight_texture", "rogue_texture", "barbarian_texture", "mage_texture"]},
	{"item": "bone_weapons", "from": BONES, "in": "Assets/gltf", "models": ["Skeleton_Blade", "Skeleton_Axe", "Skeleton_Staff", "Skeleton_Crossbow", "Skeleton_Arrow", "Skeleton_Shield_Large_A",
		"Skeleton_Shield_Small_A", "Skeleton_Shield_Small_B"], "pictures": ["skeleton_texture"]},
	{"item": "dungeon", "from": DUNGEON, "in": "Assets/gltf", "models": ["wall", "wall_half", "wall_corner", "wall_Tsplit", "wall_endcap", "wall_pillar", "wall_doorway", "wall_gated", "wall_archedwindow_gated",
		"wall_broken", "wall_cracked", "wall_shelves", "pillar", "pillar_decorated", "column", "barrier", "stairs", "floor_tile_large", "floor_tile_small", "floor_tile_small_broken_A", "floor_tile_small_weeds_A",
		"floor_tile_big_grate", "floor_tile_big_spikes", "floor_wood_large", "rubble_half", "torch_mounted", "candle_triple", "candle_lit", "banner_red", "banner_shield_red", "barrel_large", "barrel_small_stack",
		"box_large", "box_stacked", "crates_stacked", "chest_gold", "coin", "coin_stack_medium", "key", "keg", "table_long_decorated_A", "table_medium_broken", "chair", "stool", "sword_shield"], "pictures": ["dungeon_texture"]},
]
const LIGHT_NAMES: Dictionary = {"effect_1": "burst_thin", "effect_2": "burst_full", "effect_3": "burst_few", "effect_4": "swirl", "spotlight_1": "glow", "spotlight_2": "glow_wide", "spotlight_3": "glow_cross",
	"spotlight_4": "star_four", "spotlight_5": "star_eight", "spotlight_8": "glint", "floaty_64": "sparks_7x7", "random_selection": "bursts_3x1"}
## Only these bones are kept in the moves; the others are handles of the animator.
const KEPT: Array[String] = ["root", "hips", "spine", "chest", "head", "upperarm", "lowerarm", "wrist", "hand", "handslot", "upperleg", "lowerleg", "foot", "toes"]
## Moves that go on and on. Every other one ends, and its last pose stays (aiming, blocking, lying dead).
const LOOPS: Array[String] = ["Idle", "Idle_B", "Idle_Combat", "Unarmed_Idle", "2H_Melee_Idle", "Walking_A", "Walking_B", "Walking_C", "Walking_D_Skeletons", "Walking_Backwards", "Running_A", "Running_B", "Running_C",
	"Running_Strafe_Left", "Running_Strafe_Right", "Jump_Idle", "Blocking", "1H_Ranged_Shooting", "2H_Ranged_Shooting", "2H_Melee_Attack_Spinning", "Spellcasting",
	"Lie_Idle", "Sit_Chair_Idle", "Sit_Floor_Idle"]
const MOVES_A_SECOND: int = 30

var clones: String


func _initialize() -> void:
	var words := OS.get_cmdline_user_args()
	if words.size() != 1 or not DirAccess.dir_exists_absolute(words[0]):
		print("Say where the clones are: -- <folder>")
		quit(2)
		return
	clones = words[0]
	for job in MODELS:
		_models(job)
	_moves()
	_lights()
	quit(0)


func _models(job: Dictionary) -> void:
	var to := _fresh(job.item)
	var from: String = clones.path_join(job.from)
	for name: String in job.models:
		var path := from.path_join(job["in"]).path_join(name)
		for ending: String in [".glb", ".gltf.glb", ".gltf"]:
			if FileAccess.file_exists(path + ending):
				path += ending
				break
		_store(to.path_join(name + ".glb"), _slim(path, job.pictures))
	for picture: String in job.pictures:
		for folder: String in ["Textures", "Assets/texture"]:
			if FileAccess.file_exists(from.path_join(folder).path_join(picture + ".png")):
				DirAccess.copy_absolute(from.path_join(folder).path_join(picture + ".png"), to.path_join(picture + ".png"))
	DirAccess.copy_absolute(clones.path_join((job.from as String).get_slice("/", 0)).path_join("LICENSE.txt"), to.path_join("LICENSE.txt"))
	print("%-18s %d models, %d kB" % [job.item, job.models.size(), _weight(to) / 1024])


## All moves of the skeleton pack (they hold those of the other pack too), without meshes, as one library.
func _moves() -> void:
	var to := _fresh("moves")
	var gltf := GLTFDocument.new()
	var state := GLTFState.new()
	gltf.append_from_file(clones.path_join(BONES + "Characters/gltf/Skeleton_Warrior.glb"), state)
	var body := gltf.generate_scene(state, MOVES_A_SECOND)
	var player: AnimationPlayer = body.find_child("AnimationPlayer", true, false)
	var library := AnimationLibrary.new()
	for name in player.get_animation_list():
		var move: Animation = player.get_animation(name).duplicate(true)
		for t in range(move.get_track_count() - 1, -1, -1):
			if not move.track_get_path(t).get_concatenated_subnames().get_slice(".", 0) in KEPT:
				move.remove_track(t)
		move.loop_mode = Animation.LOOP_LINEAR if str(name) in LOOPS else Animation.LOOP_NONE
		library.add_animation(name, move)
	# The rest pose of the rig goes along, so that a move can be read without any body: name -> [parent, rest].
	var skeleton: Skeleton3D = body.find_child("Skeleton3D", true, false)
	var rest: Dictionary = {}
	for i in skeleton.get_bone_count():
		if skeleton.get_bone_name(i).get_slice(".", 0) in KEPT:
			rest[skeleton.get_bone_name(i)] = [skeleton.get_bone_name(skeleton.get_bone_parent(i)) if skeleton.get_bone_parent(i) >= 0 else "", skeleton.get_bone_rest(i)]
	library.set_meta("rest", rest)
	ResourceSaver.save(library, to.path_join("moves.res"), ResourceSaver.FLAG_COMPRESS)
	DirAccess.copy_absolute(clones.path_join(KIT + "Character-Pack-Skeletons-1.0/LICENSE.txt"), to.path_join("LICENSE.txt"))
	print("%-18s %d moves, %d kB" % ["moves", library.get_animation_list().size(), _weight(to) / 1024])
	body.free()


## Twelve pictures of light: white, the light in the alpha, so that they can be coloured and added or laid over.
func _lights() -> void:
	var to := _fresh("lights")
	for picture: String in ["effect_1", "effect_2", "effect_3", "effect_4", "spotlight_1", "spotlight_2", "spotlight_3", "spotlight_4", "spotlight_5", "spotlight_8"]:
		DirAccess.copy_absolute(clones.path_join(LIGHTS + "textures/256/alpha/%s.png" % picture), to.path_join(LIGHT_NAMES[picture] + ".png"))
	for picture: String in ["floaty_64", "random_selection"]:
		DirAccess.copy_absolute(clones.path_join(LIGHTS + "textures/particle_examples/alpha/%s.png" % picture), to.path_join(LIGHT_NAMES[picture] + ".png"))
	DirAccess.copy_absolute(clones.path_join(LIGHTS + "LICENSE"), to.path_join("LICENSE.txt"))
	print("%-18s 12 pictures, %d kB" % ["lights", _weight(to) / 1024])


## The model without animations and without the picture inside. The parts that nothing names any more go out with them.
func _slim(path: String, pictures: Array) -> PackedByteArray:
	var bytes := FileAccess.get_file_as_bytes(path)
	var data: Dictionary
	var old := PackedByteArray()
	if path.ends_with(".gltf"):
		data = JSON.parse_string(bytes.get_string_from_utf8())
		old = FileAccess.get_file_as_bytes(path.get_base_dir().path_join(data.buffers[0].uri))
	else:
		var long := bytes.decode_u32(12)
		data = JSON.parse_string(bytes.slice(20, 20 + long).get_string_from_utf8())
		old = bytes.slice(28 + long)
	data.erase("animations")
	for image: Dictionary in data.get("images", []):
		var picture := (image.get("name", (image.get("uri", "") as String).get_basename()) as String)
		if not picture in pictures:
			push_error("%s wants the picture '%s'" % [path.get_file(), picture])
		image.clear()
		image.uri = picture + ".png"
	var keep: Array = []
	for mesh: Dictionary in data.meshes:
		for part: Dictionary in mesh.primitives:
			for accessor: float in (part.attributes as Dictionary).values() + [part.indices]:
				if not accessor in keep:
					keep.append(accessor)
			for id: String in part.attributes:
				part.attributes[id] = keep.find(part.attributes[id])
			part.indices = keep.find(part.indices)
	for skin: Dictionary in data.get("skins", []):
		if not skin.inverseBindMatrices in keep:
			keep.append(skin.inverseBindMatrices)
		skin.inverseBindMatrices = keep.find(skin.inverseBindMatrices)
	var views: Array = []
	var body := PackedByteArray()
	var accessors: Array = []
	for i: float in keep:
		var accessor: Dictionary = data.accessors[int(i)]
		var view: Dictionary = (data.bufferViews[int(accessor.bufferView)] as Dictionary).duplicate()
		var from := int(view.get("byteOffset", 0))
		view.byteOffset = body.size()
		body.append_array(old.slice(from, from + int(view.byteLength)))
		while body.size() % 4 != 0:
			body.append(0)
		accessor.bufferView = views.size()
		views.append(view)
		accessors.append(accessor)
	data.accessors = accessors
	data.bufferViews = views
	data.buffers = [{"byteLength": body.size()}]
	var text := JSON.stringify(_whole(data), "", false, true).to_utf8_buffer()
	while text.size() % 4 != 0:
		text.append(0x20)
	var out := PackedByteArray()
	out.resize(20)
	out.encode_u32(0, 0x46546C67)
	out.encode_u32(4, 2)
	out.encode_u32(8, 28 + text.size() + body.size())
	out.encode_u32(12, text.size())
	out.encode_u32(16, 0x4E4F534A)
	out.append_array(text)
	var head := PackedByteArray()
	head.resize(8)
	head.encode_u32(0, body.size())
	head.encode_u32(4, 0x004E4942)
	return out + head + body


## Whole numbers stay whole: other programs do not take "3.0" for a place in a list.
func _whole(value: Variant) -> Variant:
	if value is Dictionary:
		for id: Variant in value:
			value[id] = _whole(value[id])
	elif value is Array:
		for i in value.size():
			value[i] = _whole(value[i])
	elif value is float and value == roundf(value) and absf(value) < 1e9:
		return int(value)
	return value


func _fresh(item: String) -> String:
	var to := ProjectSettings.globalize_path("res://art/shelf").path_join(item)
	DirAccess.make_dir_recursive_absolute(to)
	return to


func _store(path: String, bytes: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)


func _weight(folder: String) -> int:
	var sum := 0
	for file in DirAccess.get_files_at(folder):
		sum += FileAccess.open(folder.path_join(file), FileAccess.READ).get_length()
	return sum
