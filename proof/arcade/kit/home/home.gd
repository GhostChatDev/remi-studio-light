class_name HomHome
extends Node3D
## A house in a scene: name a text file with a plan, and it stands there when the game runs. In code: `HomHouse.new(HomPlan.read(text))` does the same.
## Whoever is in the group `guest` (put your hero into it) opens its doors and is seen inside.

@export_file("*.txt") var plan: String = ""

var house: HomHouse


func _ready() -> void:
	house = HomHouse.new(HomPlan.read(FileAccess.get_file_as_string(plan)))
	for line in house.plan.problems():
		push_warning("%s: %s" % [plan, line])
	add_child(house)


func _process(_delta: float) -> void:
	house.watch = get_tree().get_first_node_in_group("guest")
