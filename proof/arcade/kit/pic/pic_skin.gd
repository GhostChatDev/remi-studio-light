class_name PicSkin
extends PicDoll
## Dresses a hero or a foe in his painted pieces, in one line, and he moves live:
##   var skin := PicSkin.wear(hero, "res://art/hero")               as tall as his box: 240 px with ActFeel.preset("painted")
##   var skin := PicSkin.wear(foe, "res://art/guard", 300.0)        or as tall as you say
##   skin.light(Color("#ffe9d0"), Color("#7fd0ff"), Vector2(0.8, -0.6))      the light of the room, see PicDoll
## All moves come from kit draw. The blows of ActFeel.preset("pixel480").scaled(hero_px / 72.0) fit them step by step.
## Feel, sound and the motion viewer get true answers from him: look_points(), look_body(), look_over(). He looks at the nearest foe before him.
## A pixel hero is a baked sheet instead:  SprSkin.wear(hero, SprSheet.open("res://art/hero_px"))      made with tools/hero.gd
## null: the pack can't be shown, and one line in the log says why; he keeps the picture he has.

const SEES: float = 5.0                # body heights ahead he looks for a foe

var watches: bool = true               # false: gaze() is yours
var _who: ActBody


static func wear(who: ActBody, folder: String, how_tall: float = 0.0) -> PicSkin:
	var from := PicPack.open(folder)
	if not from.is_whole():
		push_error("PicSkin: this hero can't be shown: " + from.problems[0])
		return null
	for said in from.problems + from.notes:
		push_warning("PicSkin: " + said)
	var skin := PicSkin.new()
	skin.name = "skin"
	skin._who = who
	skin._dress(from, how_tall if how_tall > 0.0 else who.height())
	who.set_skin(skin)
	skin.show_state(who.state())
	return skin


func show_state(state: Dictionary) -> void:
	if watches:
		gaze(_nearest())
	super(state)


func _feet() -> Vector2:
	return _who.drawn_at()


## The head of the nearest one of another side who stands before him.
func _nearest() -> Vector2:
	var team := -1
	for b in ActBox.all:
		if b.body == _who:
			team = b.team
	var found := Vector2.INF
	for b in ActBox.all:
		if b.team == team or b.team == ActBox.NEUTRAL or not is_instance_valid(b.body):
			continue
		var head := b.body.position - Vector2(0, b.body.size.y * 0.85)
		var ahead := (head.x - _who.position.x) * _who.facing
		if ahead > 0.0 and ahead < tall * SEES and head.distance_squared_to(_who.position) < found.distance_squared_to(_who.position):
			found = head
	return found


## Where hand, tip, neck, foot_l ... are in this picture, in world px, and "feet", where he stands.
func look_points() -> Dictionary:
	var feet := _feet()
	var out := {"feet": feet}
	var there := shape.points(now)
	for id: String in there:
		out[id] = feet + there[id] * Vector2(shown.facing, 1)
	return out


func look_body() -> CanvasItem:
	return body


func look_over() -> CanvasItem:
	return over


## The light of the blade, if something that hangs on him draws one (FxFeel).
func look_smear() -> CanvasItem:
	for n in _who.get_children():
		if n.get("trail") is CanvasItem:
			return n.get("trail")
	return null
