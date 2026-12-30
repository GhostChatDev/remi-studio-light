extends TestKit
## The wind of a spin: it grows, dries, stays behind her and clear of her face.

const TALL: float = 240.0


func run() -> void:
	var s := PntStorm.new()
	root.add_child(s)
	s.step(false, TALL, 1.0)
	check(not s.visible and s.power == 0.0, "no spin, no wind")
	s.step(true, TALL, 1.0)
	check(s.power < 0.1, "it does not stand there at once")
	var high := INF
	var low := -INF
	var deep := 0.0                         # how far under the back half of a ring anything lies
	for i in int(PntStorm.GROWS):
		s.step(true, TALL, 1.0)
		for n in PntStorm.BANDS.size():
			for poly: PackedVector2Array in s.band(n).poly:
				for at in poly:
					high = minf(high, at.y)
					low = maxf(low, at.y)
					deep = maxf(deep, at.y + (PntStorm.BANDS[n][0] - PntStorm.BANDS[n][2]) * TALL)
	check(s.power == 1.0, "whole after half a second")
	check(high > -TALL * 1.45 and low < 0.0, "it stays over the floor and by her: %.2f to %.2f" % [high / TALL, low / TALL])
	check(deep < 2.0, "only the half behind her is painted")
	for i in int(PntStorm.DRIES):
		s.step(false, TALL, 1.0)
	check(not s.visible and s.power == 0.0, "dry after ten steps")
	s.free()
	var holder := Node2D.new()
	root.add_child(holder)
	var skin := PntSkin.wear(holder, "res://kit/paint/cast/kesra", TALL)
	check(skin.storm.get_index() < skin.body.get_index() and skin.storm.z_index <= skin.body.z_index, "it is painted before her body, so it lies behind her")
	holder.free()
	PntMoves.forget()
