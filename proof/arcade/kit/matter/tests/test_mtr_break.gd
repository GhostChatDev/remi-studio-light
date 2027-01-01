extends TestKit
## The breaking: the six are as long, stop as long and take nothing by themselves; one list of triangles each; still in a hit stop; half the pieces with less motion; nothing is left.

const TALL: float = 240.0
const FLOOR: float = 400.0


class Foe:
	extends Node2D
	var hp: int = 50
	func box() -> Rect2:
		return Rect2(position + Vector2(-50, -220), Vector2(100, 220))


var foe: Foe


func run() -> void:
	foe = Foe.new()
	foe.position = Vector2(500, FLOOR)
	root.add_child(foe)
	await frames(2)
	var first: Array = []
	for id in MtrMatter.ORDER:
		var got := await _one(id, false)
		if first.is_empty():
			first = got.same
		check(got.same == first, "%s stops, holds and lasts like the others: %s steps" % [id, got.same])
		check(got.most > 10 and got.most < 400, "%s: one list of %d triangles at the most" % [id, got.most])
		check(got.deep <= 1.0, "%s: nothing goes through the floor: %.1f px" % [id, got.deep])
		check(got.thorns == 0, "%s: no long piece stands in the ground" % id)
		var left := await _one(id, false, Vector2(-1, 0.4))
		check(left.thorns == 0 and left.deep <= 1.0, "%s: nor when he strikes to the left and down" % id)
		var less := await _one(id, true)
		check(less.same == first, "%s with less motion: as long" % id)
		check(absf(less.fly / float(got.fly) - MtrRules.CALM) < 0.13, "%s: and half the pieces: %d of %d" % [id, less.fly, got.fly])
	check(foe.hp == 50, "it is a look: what it costs him the game says (MtrRules.harm)")
	await _holds()
	await _many()
	await _left()
	await _high()


func _one(id: String, calm: bool, way: Vector2 = Vector2(1, 0.1)) -> Dictionary:
	ActJuice.calm = calm
	ActStep.reset()
	var b := MtrBreak.strike(foe, Vector2(450, 250), way, id, {"tall": TALL})
	var stood := 0
	var held := 0
	var lasts := 0
	var most := 0
	var deep := 0.0
	var fly := 0
	var thorns := 0
	for i in 200:
		await frames(1)
		if b.list.is_empty():
			break
		var o := b.list[0]
		stood += int(not ActStep.running())
		held += int(o.off < 0)
		lasts += int(o.off >= 0)
		most = maxi(most, o.packet.count())
		if o.off == 4:
			fly = (o.pieces as Array).filter(func(p: MtrBurst.Piece) -> bool: return p.kind != MtrBurst.Piece.SMALL).size()
		for p in o.pieces:
			if o.off >= 0:
				deep = maxf(deep, o.at.y + p.mid.y - FLOOR)
				if p.lies and p.kind == MtrBurst.Piece.CRUST and o.off > p.landed + 6 and absf(sin(p.turn + p.long_way)) > 0.25:
					thorns += 1
	ActJuice.calm = false
	check(b.list.is_empty() and b.get_child_count() == 0 or b.get_children().all(func(n: Node) -> bool: return n.is_queued_for_deletion()), "%s: afterwards nothing of it is left" % id)
	return {"same": [stood, held, lasts], "most": most, "deep": deep, "fly": fly, "thorns": thorns}


func _holds() -> void:
	for id in MtrMatter.ORDER:
		ActStep.reset()
		var b := MtrBreak.strike(foe, Vector2(450, 250), Vector2.RIGHT, id, {"tall": TALL, "stop": 0})
		await frames(MtrRules.HOLDS + 8)
		check(not b.list.is_empty() and b.list[0].off > 0, "%s breaks without a hit stop too" % id)
		ActStep.freeze(10)
		await frames(2)
		var o := b.list[0]
		var was := [o.off, o.packet.points.duplicate()]
		await frames(6)
		check(was == [o.off, o.packet.points], "%s: a hit stop holds its pieces in the air" % id)
		await frames(MtrRules.LASTS + 12)
		check(b.list.is_empty(), "%s: and then it is over" % id)


func _many() -> void:
	ActStep.reset()
	var b: MtrBreak = null
	for id in MtrMatter.ORDER:
		b = MtrBreak.strike(foe, Vector2(450, 250), Vector2.RIGHT, id, {"tall": TALL, "stop": 0})
	check(b.list.size() == MtrBreak.MOST and b.list[-1].matter.name == "light", "six at once: the newest %d stay" % b.list.size())
	await frames(2)
	check(b.packets == MtrBreak.MOST, "one list of triangles each: %d" % b.packets)
	await frames(MtrRules.HOLDS + MtrRules.LASTS + 6)
	check(b.list.is_empty() and b.get_child_count() == 0, "and then none")


## To the left all of it is the other way round.
func _left() -> void:
	ActStep.reset()
	var b := MtrBreak.strike(foe, Vector2(550, 250), Vector2.LEFT, "earth", {"tall": TALL, "stop": 0})
	var mid := 0.0
	for p in b.list[0].pieces:
		mid += p.home.x / b.list[0].pieces.size()
	check(mid < 0.0, "struck to the left it grows to the left: %.0f px" % mid)
	var from: float = b.list[0].at.x
	foe.position.x -= 30.0
	await frames(2)
	near(b.list[0].at.x, from - 30.0, 0.5, "and it stays on him when he is shoved")


## Struck in the air: what falls goes past his feet, down to the ground it is told.
func _high() -> void:
	ActStep.reset()
	foe.position = Vector2(500, FLOOR - 160)
	for id in ["ice", "water"]:
		var b := MtrBreak.strike(foe, Vector2(450, 100), Vector2.RIGHT, id, {"tall": TALL, "stop": 0, "floor": FLOOR})
		var low := 0.0
		for i in MtrRules.HOLDS + MtrRules.LASTS - 4:
			await frames(1)
			for p in b.list[0].pieces:
				low = maxf(low, b.list[0].at.y + p.mid.y)
			for s in b.list[0].spots:
				low = maxf(low, b.list[0].ground)
		check(low > FLOOR - 40.0 and low <= FLOOR + 1.0, "%s: struck high, it comes down to the ground: %.0f of %.0f" % [id, low, FLOOR])
		await frames(8)
