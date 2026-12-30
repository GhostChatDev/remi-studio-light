class_name GameMoment
extends Node
## The two moments that pay, made big: a blow thrown back (REPEL: slow, a sword move of its own, a sweep of light and sparks) and a dash through
## one in the last moment (PERFECT: only a little slower). The room turns blue and after-images follow him. It only shows and slows: what hurts and what is blocked is decided by the rules.
## The hero's own short slow motion (game/hero.gd) gives way to this one.

const SLOW: Dictionary = {"repel": 56, "perfect": 48}      # steps of real time (60 are a second); the first 8 of a repel stand still
const SPEED: Dictionary = {"repel": 0.25, "perfect": 0.85}      # of full speed
const ART: String = "res://art/repel"
const PAINTED_BY: String = "res://game/repel_bones.gd"      # how ART is made anew: the top of that file
const EVERY: int = 3                   # steps from one after-image to the next
const FADE: int = 24                   # steps one of them is seen
const TINT: Color = Color(0.05, 0.1, 0.35, 0.34)

var room: GameRoom
var left: int = 0                      # steps the moment still lasts
var said: String = ""                  # the last one, for tests
var _shade := ColorRect.new()
var _images: Array[Sprite2D] = []
var _word := Control.new()
var _arc := Node2D.new()               # the sweep of the blade that throws the blow back
var _swing: float = -1.0               # how far that move has come, 0 to 1
var _own: SprSheet                     # his sheet, while the repel's lies on him
var _sparked: bool = false


func _ready() -> void:
	_arc.z_index = 1
	_arc.draw.connect(_draw_arc)
	room.add_child.call_deferred(_arc)          # the room is still being set up
	var over := CanvasLayer.new()
	over.layer = 0
	add_child(over)
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.color = Color.TRANSPARENT
	over.add_child(_shade)
	_word.set_anchors_preset(Control.PRESET_FULL_RECT)
	_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_word.draw.connect(func() -> void:          # in the letters of the screen around it
		var high := _word.size.y
		SprFont.draw(_word, said.to_upper() + "!", Vector2(_word.size.x / 2.0, high * 0.16), Color("#dff2ff"), {"scale": roundf(high / 80.0), "align": 0.5, "outline": Color("#140c1c")}))
	over.add_child(_word)
	room.hero.parried.connect(func(_from: Node) -> void: start("repel"))
	room.hero.moved.connect(func(what: String, _how: Dictionary) -> void:
		if what == "slip":
			start("perfect"))


func start(what: String) -> void:
	said = what
	left = SLOW[what]
	ActStep.slow(left, SPEED[what])
	if what == "repel":
		_wear(true)
	_word.queue_redraw()


## The repel's pictures on him, or his own again.
func _wear(repel: bool) -> void:
	var skin := room.hero.skin as SprSkin
	if skin == null or repel == (_own != null) or repel and (GameCast.playing != "" or not FileAccess.file_exists(ART + ".json")):
		return
	if repel:
		_own = skin.sheet
		skin.sheet = SprSheet.open(ART)
		_sparked = false
	else:
		skin.sheet = _own
		_own = null
	room.hero.show_picture()


## It counts in real time: the slow motion does not slow it.
func _physics_process(_delta: float) -> void:
	for image in _images.duplicate():
		image.modulate.a -= 0.6 / FADE
		if image.modulate.a <= 0.0:
			image.queue_free()
			_images.erase(image)
	left = maxi(left - 1, 0)
	var shows: Dictionary = room.hero.state()
	_swing = float(shows.t) if said == "repel" and left > 0 and shows.clip == "turned" else -1.0
	if _own != null and shows.clip != "turned":
		_wear(false)
	if _swing >= 0.25 and not _sparked:      # the throw: what the blades strike off flies up and away
		_sparked = true
		var at := room.hero.position + Vector2(room.hero.facing * room.hero.size.x * 1.6, -room.hero.size.y * 1.3)
		ActJuice.burst(at, 18, Color("#fff0b0"))
		ActJuice.burst(at, 10, Color("#86c4ec"))
		ActJuice.shake(0.35)
	_arc.queue_redraw()
	_shade.color = TINT if left > 0 and not ActJuice.calm else Color.TRANSPARENT
	_word.visible = left > 0
	if left > 0 and left % EVERY == 0 and not ActJuice.calm and room.hero.skin is SprSkin:
		var from: Sprite2D = (room.hero.skin as SprSkin).body
		var image := from.duplicate() as Sprite2D
		image.material = null                       # its own colours, tinted
		image.modulate = Color(0.4, 0.9, 1.6, 0.75)
		room.add_child(image)
		room.move_child(image, room.hero.get_index())      # behind him, before the walls
		image.global_transform = from.global_transform
		_images.append(image)


## A crescent from low in front to high behind his head, thick at its head, gone soon after.
func _draw_arc() -> void:
	if _swing < 0.22 or _swing > 0.62:
		return
	var hero := room.hero
	var f := float(hero.facing)
	var head := clampf((_swing - 0.22) / 0.2, 0.0, 1.0)
	var fade := 1.0 - clampf((_swing - 0.42) / 0.2, 0.0, 1.0)
	var around := hero.position + Vector2(f * hero.size.x * 0.3, -hero.size.y * 0.85)
	var reach := hero.size.y * 1.05
	for layer: Array in [[1.0, 0.34, Color("#3f6fb8")], [1.0, 0.22, Color("#86c4ec")], [1.0, 0.09, Color("#ffffff")]]:
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 15:
			var k := i / 14.0 * head                   # 0 where it began, low in front
			var way := Vector2.from_angle(deg_to_rad(lerpf(30.0, -115.0, k)))
			way.x *= f
			var thick: float = reach * float(layer[1]) * sin(PI * clampf(k / maxf(head, 0.01) * 0.85 + 0.05, 0.0, 1.0))
			outer.append(around + way * reach)
			inner.append(around + way * (reach - maxf(thick, 1.0)))
		inner.reverse()
		var shape := outer + inner
		if head > 0.15 and not Geometry2D.triangulate_polygon(shape).is_empty():
			_arc.draw_colored_polygon(shape, Color(layer[2], fade))
