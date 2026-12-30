extends TestKit
## What the arts look like, with a screen:  xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 60 -s kit/art/tests/test_art_screen.gd
## Off is the usual look to the pixel, people stand out as well as they do there, and what is painted on the land goes with the land.

const Stage: Script = preload("../tools/art_stage.gd")
const HOURS: Array[float] = [12.0, 22.0]
const STEP: int = 64                      # px the camera goes

var stage: RefCounted


func run() -> void:
	if DisplayServer.get_name() == "headless":
		print("NOT CHECKED: pictures need a screen: xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 60 -s kit/art/tests/test_art_screen.gd")
		check(ResourceLoader.exists("res://kit/art/tools/arts.gd"), "the tool that makes the pictures is there")
		return
	stage = Stage.new()
	await stage.build(self, {"place": "meadow", "at": 1000.0})
	stage.foe("nibbler", 1330.0)
	stage.foe("hulk", 1600.0)
	await stage.steps(40)
	paused = true
	var usual: Image = await _shot("", 12.0)
	var least := {}
	for hour in HOURS:
		for word: String in [""] + Array(ArtLook.names()):
			var by := await _stands_out(word, hour)
			if word == "":
				least[hour] = by
			else:
				check(by.mean >= least[hour].mean - 0.01 and by.least >= minf(least[hour].least, WldSee.FAINT) - 0.01 and by.least > WldSee.WEAK,
					"%s at %d: people stand out by %.3f, the faintest by %.3f (usual look %.3f, %.3f)" % [word, hour, by.mean, by.least, least[hour].mean, least[hour].least])
	var again: Image = await _shot("", 12.0)
	check(again.get_data() == usual.get_data(), "off: the usual look, to the pixel")
	for word in ArtLook.names():
		await _hangs(word)


func _shot(word: String, hour: float) -> Image:
	stage.place.hour = hour
	var look := ArtLook.put(stage.view.world, word)
	stage.place._follow()
	if look != null:
		look._follow()
	return await stage.picture()


func _stands_out(word: String, hour: float) -> Dictionary:
	var with := await _shot(word, hour)
	var sum := 0.0
	var least := 1.0
	var people: Array = [stage.hero] + stage.foes
	for who: Node2D in people:
		who.visible = false
		var bare: Image = await stage.picture()
		who.visible = true
		var at: Vector2 = who.position - stage.place.corner
		var by: float = WldSee.stands_out(with, bare, Rect2i(Vector2i(at) - Vector2i(170, 270), Vector2i(340, 290))).by
		sum += by
		least = minf(least, by)
	return {"mean": sum / people.size(), "least": least}


## The camera goes a little: the paint on the ground must go the same way. A pattern that stands still on the glass would not.
func _hangs(word: String) -> void:
	var a := await _shot(word, 12.0)
	var c := ActWorld.camera
	c.position.x += STEP
	var b := await _shot(word, 12.0)
	c.position.x -= STEP
	var with_land := 0.0
	var with_glass := 0.0
	for y in range(860, 1000, 3):
		for x in range(300, 1500, 3):
			with_land += absf(WldSee.bright(a.get_pixel(x + STEP, y)) - WldSee.bright(b.get_pixel(x, y)))
			with_glass += absf(WldSee.bright(a.get_pixel(x, y)) - WldSee.bright(b.get_pixel(x, y)))
	check(with_land < with_glass * 0.6, "%s: the paint goes with the land: %.0f, on the glass it would be %.0f" % [word, with_land, with_glass])
