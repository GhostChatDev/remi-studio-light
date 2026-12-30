class_name GameStory
extends Node
## The two scenes of the boss (game/story/talks.txt), shown with the talk box of kit tale: "before" when you first walk up to it, "after" when it
## has fallen. Each is told once, until the game is closed; SKIP and the pause button run through it.

static var on: bool = true             # false: no talking (a test or the test player, who have nothing to read)
static var heard: Array[String] = []

var screens: TalScreens


## True when the scene is over or was not to be told; false while it runs (the first call starts it).
func done(scene: String) -> bool:
	if screens != null and screens.is_open():
		return false
	if not on or scene in heard:
		return true
	heard.append(scene)
	if screens == null:
		var tale := TalGame.new(TalBook.open("res://game/story"))
		screens = TalScreens.make(tale)
		screens.may_open = false           # no bag, no map: only talk
		screens.talk_above = true          # the two who speak stay in sight
		add_child(screens)
	screens.talk(TalTalk.new(screens.tale, scene))
	return false


func talking() -> bool:
	return screens != null and screens.is_open()
