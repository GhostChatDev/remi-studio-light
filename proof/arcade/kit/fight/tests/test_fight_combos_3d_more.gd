extends "res://kit/fight/tests/test_fight_combos.gd"
## The same search for the other fighters of the arena rules.


func run() -> void:
	look_at("arena_3d", 2, FightData.ids("arena_3d").size())
