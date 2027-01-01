extends SceneTree
## For test_body.gd: asks a body for a joint that is none. The error is what is wanted.


func _initialize() -> void:
	var b := ShfBody.make(load("res://art/shelf/knight/Knight.glb"))
	b.joint("tip_x")
	b.free()
	quit()
