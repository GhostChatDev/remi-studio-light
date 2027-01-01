extends TestKit
## Sparks and dust: with explosiveness at exactly 1.0 Godot lets none out before a second round, and a burst has only one. So nobody saw a spark.


func run() -> void:
	var place := Node3D.new()
	root.add_child(place)
	GameBits.burst(place, Vector3(3, 2, 1), Color.RED, 12, 4.0, 0.2)
	var bits := root.find_children("*", "CPUParticles3D", true, false)
	check(bits.size() == 1, "a burst is one node")
	var one: CPUParticles3D = bits[0]
	check(one.one_shot and one.emitting and one.explosiveness > 0.8 and one.explosiveness < 1.0, "its bits fly at once, and they do fly: %.2f" % one.explosiveness)
	await frames(90)
	check(not is_instance_valid(one), "and it takes itself away")
	place.queue_free()
	await frames(2)
