extends Node2D
## A heap of boxes and balls that falls down steps, and twenty walkers that push through it.

var walkers: Array[CharacterBody2D] = []


func _ready() -> void:
	for i in 12:
		_floor(Vector2(i * 100, 500 + (i % 3) * 30), Vector2(110, 40))
	_floor(Vector2(-80, 200), Vector2(40, 800))
	_floor(Vector2(1220, 200), Vector2(40, 800))
	for i in 520:
		var body := RigidBody2D.new()
		body.position = Vector2(20 + (i % 26) * 44, 440 - (i / 26) * 34)
		body.rotation = i * 0.4
		var shape := CollisionShape2D.new()
		if i % 3 == 0:
			shape.shape = CircleShape2D.new()
			shape.shape.radius = 14.0
		else:
			shape.shape = RectangleShape2D.new()
			shape.shape.size = Vector2(30, 24)
		body.add_child(shape)
		add_child(body)
	for i in 20:
		var walker := CharacterBody2D.new()
		walker.position = Vector2(40 + i * 56, 60)
		var shape := CollisionShape2D.new()
		shape.shape = CapsuleShape2D.new()
		walker.add_child(shape)
		add_child(walker)
		walkers.append(walker)


func _physics_process(delta: float) -> void:
	for i in walkers.size():
		var walker := walkers[i]
		walker.velocity.x = 120.0 if i % 2 == 0 else -120.0
		walker.velocity.y += 900.0 * delta
		walker.move_and_slide()


func _floor(at: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = at
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	body.add_child(shape)
	add_child(body)
