class_name GameAir
extends Node3D
## Shafts of light, a sea that mirrors, haze and a soft distance. Off as long as GameData.AIR is false; GameMain.build() hangs it into each land.
##   strong: what the phone can carry. 2 everything, 1 no blur and a small mirror, 0 only haze and shafts

const OWN: int = 2                       # layer of the shafts, the sea and the lens: the mirror does not see them
const BEAMS: int = 16
const SEED: int = 7                      # the same land has the same shafts each time

static var strong: int = 2

var _lens: ShaderMaterial = ShaderMaterial.new()
var _pane: MeshInstance3D = MeshInstance3D.new()
var _under: SubViewport = null           # what the camera under the sea sees
var _eye: Camera3D = null
var _sea: MeshInstance3D = null
var _dry: Material = null                # the sea as it was
var _was: int = -1


func _ready() -> void:
	process_priority = 10                # after the camera
	var sky: Dictionary = GameData.SKIES[GameData.SKY]
	var land: GameLand = get_parent()
	_sea = land.sea
	_dry = _sea.material_override
	_beams(land, Basis.from_euler(Vector3(deg_to_rad(sky.down), deg_to_rad(sky.round), 0)).z, sky)
	var pane := QuadMesh.new()
	pane.size = Vector2(2, 2)
	pane.flip_faces = true
	_lens.shader = preload("res://game/lens.gdshader")
	_lens.render_priority = 10
	_lens.set_shader_parameter("haze", sky.low)
	_pane.mesh = pane
	_pane.material_override = _lens
	_pane.layers = OWN
	_pane.extra_cull_margin = 16384.0
	_pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pane)


func _beams(land: GameLand, up: Vector3, sky: Dictionary) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = SEED
	var ground: Array[Vector2i] = []
	for z in GameData.LAND.size():
		for x in GameData.LAND[z].length():
			if GameLand.height(x, z) > GameLand.DEEP:
				ground.append(Vector2i(x, z))
	var side := up.cross(Vector3.FORWARD).normalized()
	for i in BEAMS:
		var on := ground[dice.randi() % ground.size()]
		var long := dice.randf_range(11.0, 15.0)
		var m := ShaderMaterial.new()
		m.shader = preload("res://game/beam.gdshader")
		m.render_priority = 20
		m.set_shader_parameter("light", sky.sun)
		m.set_shader_parameter("seed", i * 1.7)
		m.set_shader_parameter("strength", dice.randf_range(0.18, 0.40))
		var beam := MeshInstance3D.new()
		beam.mesh = QuadMesh.new()
		beam.material_override = m
		beam.layers = OWN
		beam.extra_cull_margin = 20.0
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.transform = Transform3D(Basis(side * dice.randf_range(0.8, 2.4), up * long, side.cross(up)), Vector3((on.x + 0.5) * GameData.TILE, GameLand.height(on.x, on.y), (on.y + 0.5) * GameData.TILE) + up * long * 0.45)
		add_child(beam)


func _process(_delta: float) -> void:
	var main := get_viewport().get_camera_3d()
	if main == null or GameMain.hero == null:
		return
	if _was != strong:
		_was = strong
		_mirror(strong > 0)
	_pane.global_position = main.global_position
	_lens.set_shader_parameter("focus", main.global_position.distance_to(GameMain.hero.global_position))
	_lens.set_shader_parameter("wide", 0.008 if strong > 1 else 0.0)
	if _under != null:
		_under.size = Vector2i((get_viewport().get_visible_rect().size * (0.6 if strong > 1 else 0.35)).max(Vector2(16, 16)))
		_eye.fov = main.fov
		_eye.far = main.far
		_eye.global_transform = turned(main.global_transform, _sea.global_position.y)


## The camera turned over at the height of the sea. Its picture comes out left for right: the sea reads it that way.
static func turned(from: Transform3D, high: float) -> Transform3D:
	var over := Vector3(1, -1, 1)
	return Transform3D(Basis(-from.basis.x * over, from.basis.y * over, from.basis.z * over), Vector3(from.origin.x, 2.0 * high - from.origin.y, from.origin.z))


func _mirror(on: bool) -> void:
	if on == (_under != null):
		return
	if not on:
		_under.queue_free()
		_under = null
		_sea.material_override = _dry
		_sea.layers = 1
		return
	_under = SubViewport.new()
	_under.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_under.positional_shadow_atlas_size = 0
	_eye = Camera3D.new()
	_eye.cull_mask = 1
	_under.add_child(_eye)
	add_child(_under)
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/mirror.gdshader")
	m.set_shader_parameter("mirror", _under.get_texture())
	for name: String in ["deep", "foam"]:
		m.set_shader_parameter(name, (_dry as ShaderMaterial).get_shader_parameter(name))
	_sea.material_override = m
	_sea.layers = OWN
