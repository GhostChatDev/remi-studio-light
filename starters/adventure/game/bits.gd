class_name GameBits
extends RefCounted
## Small pieces that fly: from a blow, a barrel, a step. All of them on the processor, so that every phone can do it.


static func burst(near: Node, at: Vector3, colour: Color, many: int = 10, fast: float = 4.0, size: float = 0.09) -> void:
	var p := CPUParticles3D.new()
	var box := BoxMesh.new()
	box.size = Vector3.ONE * size
	p.mesh = box
	p.material_override = GameToon.of(colour, "glow" if fast < 0.0 else "", false)
	p.one_shot = true
	p.amount = many
	p.explosiveness = 0.95                       # nearly all at once. At 1.0 Godot lets none of them out before a second round, and there is none
	p.lifetime = 0.55
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = absf(fast) * 0.5
	p.initial_velocity_max = absf(fast)
	p.gravity = Vector3(0, -12, 0)
	var small := Curve.new()
	small.add_point(Vector2(0, 1))
	small.add_point(Vector2(1, 0))
	p.scale_amount_curve = small
	near.get_tree().current_scene.add_child(p) if near.get_tree().current_scene != null else near.get_tree().root.add_child(p)
	p.global_position = at
	p.emitting = true
	p.finished.connect(p.queue_free)
