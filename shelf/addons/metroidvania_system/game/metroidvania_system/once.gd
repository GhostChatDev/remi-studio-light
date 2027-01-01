extends Area2D
## A thing that is taken once in a whole game, also after save and load, with its sign on the map. A direct child of its room, with the room as owner.

signal taken


func _ready() -> void:
	if MetSys.register_storable_object_with_marker(self):      # taken long ago: the add-on frees it
		return
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	add_child(shape)
	body_entered.connect(func(who: Node2D) -> void:
		if who != owner.get_parent().get("player"):            # the house knows its hero; walls and foes take nothing
			return
		MetSys.store_object(self)
		taken.emit()
		queue_free())


func _draw() -> void:
	draw_circle(Vector2.ZERO, 6.0, Color("ffd24a"))
