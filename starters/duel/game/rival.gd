class_name GameRival
extends GameFoe
## The other one of the duel. As with the hero, the ring says what he does; how well he fights: GameBout.RIVAL.

var figure: GameFigure
var trail := FxTrail.new()             # the light of his blade: the hero has the whole feel of the kit, he this
var clock: int = 40                    # he does not breathe in time with the hero


static func enter() -> GameRival:
	var f := GameRival.new()
	f.setup(GameData.FOE.kind, (KINDS[GameData.FOE.kind] as Dictionary).merged(GameData.FOE, true))
	SprSkin.wear(f, SprSheet.open(GameData.PLACE.get_base_dir().path_join("foe")))       # it lies beside the pictures of the place
	SndLayers.listen(f, {"as": "foe", "foe_land_3": "thud_3 | cloth_big"})
	return f


func _ready() -> void:
	trail.colours = FxStyle.ramp(GameBout.RIVAL_LIGHT)
	moved.connect(func(what: String, how: Dictionary) -> void:
		if what == "swing" and not how.move in ["hilt", "knee", "kick"]:
			trail.begin(how.weight))


func _physics_process(_delta: float) -> void:
	clock += int(ActStep.running())
	show_picture()
	var at := look_points()
	if not ActStep.running():
		trail.wait()
	elif at.has("tip") and at.has("base"):
		trail.ground = position.y
		trail.step(at.base, at.tip, st == "attack" and state().phase == "active")
	else:
		trail.forget()


func state() -> Dictionary:
	return figure.state(clock) if figure != null else super()


func take(_hit: Dictionary) -> String:
	return "miss"


## The kit draws signs for foes with a pattern; here the ring does (red over a blow that no guard stops).
func _draw() -> void:
	pass
