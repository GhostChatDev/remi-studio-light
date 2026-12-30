class_name CmbBench
extends TestKit
## Base of the tests of this kit: a yard, a hero moved by lists of buttons, and dummies.
##   await yard();  var foe := s.foe("dummy", at(0.8));  await go([[A, 2], [0, 10], [UP | A, 2]])      [buttons, steps] one after the other

const A: int = ActInput.ATTACK
const J: int = ActInput.JUMP
const S: int = ActInput.SHOOT
const SPIN: int = ActInput.SPECIAL
const ROLL: int = ActInput.DASH
const UP: int = ActInput.UP
const DOWN: int = ActInput.DOWN
const R: int = ActInput.RIGHT
const L: int = ActInput.LEFT

var s: CmbScene
var bits: int = 0
var blows: Array[String] = []          # the moves that began
var each: Callable = Callable()        # called after every step


func yard(options: Dictionary = {}, wide: int = 60) -> void:
	each = Callable()
	if s != null:
		s.clear()
	s = CmbScene.make(root, CmbScene.yard(wide), {"camera": false, "feel": false}.merged(options, true))
	s.hero.control = func() -> int: return bits
	blows = []
	s.hero.attacked.connect(func(id: String) -> void: blows.append(id))
	bits = 0
	await frames(4)


## A place on the floor, so many body heights to the right of the hero.
func at(bodies: float) -> Vector2:
	return Vector2(s.hero.position.x + bodies * s.tall, s.map.spawn("P").y)


func go(todo: Array) -> void:
	for t: Array in todo:
		bits = t[0]
		for i in int(t[1]):
			await physics_frame
			await process_frame
			if each.is_valid():
				each.call()
	bits = 0


## Presses the button of a way as soon as the blow lets it in, `gap` steps later.
func tap_when_open(buttons: int, gap: int = 0, most: int = 90) -> void:
	for i in most:
		var h := s.hero
		if h.attack == null or h.attack.allows("next", h.t + 1, h.connected):
			break
		await go([[0, 1]])
	if gap > 0:
		await go([[0, gap]])
	await go([[buttons, 2], [0, 1]])
