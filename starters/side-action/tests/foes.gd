extends RefCounted
## Whoever tests a blow needs somebody to strike. A room may have been drawn with one foe, or with none: here the ones that are missing come in.

static func at_least(room: GameRoom, many: int) -> Array[GameFoe]:
	while room.foes.size() < many:
		var one := GameFoe.make_at(room.hero.position)
		room.foes.append(one)
		room.add_child(one)
		one.place(room.hero.position)
	return room.foes
