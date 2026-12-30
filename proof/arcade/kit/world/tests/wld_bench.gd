class_name WldBench
extends TestKit
## Base of the tests of this kit: a small ground from a text, and a body of the hero's size that walks on it.

const FLAT: String = "wide: 3000\nstart: 300\nground: 0 0, 3000 0"

var ground: WldGround
var body: ActBody


func lay(text: String, at: float = 300.0) -> void:
	for n: Node in [body, ground]:
		if is_instance_valid(n):
			n.free()
	ground = WldGround.of(WldLevel.of_text(text))
	root.add_child(ground)
	body = ActBody.new()
	body.size = Vector2i(84, 240)
	root.add_child(body)
	body.place(Vector2(at, ground.stands(at, -100000)))


## Walks so many steps with that speed; a jump is an upward speed at the first step. -> how many steps it was in the air
func walk(steps: int, speed: float, jump: float = 0.0) -> int:
	var air := 0
	body.vel = Vector2(speed, -jump)
	for i in steps:
		body.vel.x = speed
		body.move(body.vel)
		if body.on_floor:
			body.vel.y = 0.0
		else:
			body.vel.y = minf(body.vel.y + 1.2, 30.0)
			air += 1
	return air
