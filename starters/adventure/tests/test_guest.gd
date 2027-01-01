extends TestKit
## A hero from elsewhere gets every move the game asks for, each from the move of his that fits it best.

const MOVES: Array[String] = ["idle", "walk", "strike", "jab", "cross", "kick", "hit"]


func run() -> void:
	var all := _fitted(MOVES)
	for pair: Array in [["sword_1", "jab"], ["sword_2", "cross"], ["sword_3", "kick"], ["hurt", "hit"], ["flung_down", "hit"]]:
		check(_from(all, pair[0]) == pair[1], "with fighting moves of his own, %s is his %s (it is %s)" % [pair[0], pair[1], _from(all, pair[0])])
	var plain := _fitted(["idle", "walk", "strike"] as Array[String])
	for pair: Array in [["sword_1", "strike"], ["sword_2", "strike"], ["sword_3", "strike"], ["hurt", "idle"]]:
		check(_from(plain, pair[0]) == pair[1], "with idle, walk and strike only, %s is his %s (it is %s)" % [pair[0], pair[1], _from(plain, pair[0])])


## A body whose every move can be told from the others: each one holds a mark at its own number.
func _fitted(names: Array[String]) -> AnimationPlayer:
	var body := Node3D.new()
	var box := MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	body.add_child(box)
	var player := AnimationPlayer.new()
	body.add_child(player)
	var library := AnimationLibrary.new()
	for move: String in names:
		var one := Animation.new()
		one.length = 0.5
		one.add_track(Animation.TYPE_POSITION_3D)
		one.track_set_path(0, NodePath("mark"))
		one.position_track_insert_key(0, 0.0, Vector3(MOVES.find(move), 0, 0))
		library.add_animation(move, one)
	player.add_animation_library("", library)
	var out := GameGuest.fit(body, 1.6)
	var fitted: AnimationPlayer = out.find_children("*", "AnimationPlayer", true, false)[0]
	out.free.call_deferred()
	return fitted


func _from(player: AnimationPlayer, move: String) -> String:
	return MOVES[int((player.get_animation(move).track_get_key_value(0, 0) as Vector3).x)] if player.has_animation(move) else "nothing"
