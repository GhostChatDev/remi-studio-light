extends CmbBench
## The small words for painted figures: steps of wind-up of the spin as a number, and rings that stay away when a skin paints its own. Unsaid, nothing is other than before.


class Paints extends Node2D:
	var paints_spin: bool = true

	func show_state(_s: Dictionary) -> void:
		pass


func run() -> void:
	await _windup()
	await _rings()
	s.clear()


func _first(windup: int) -> int:
	await yard()
	if windup > 0:
		s.hero.spin.numbers["windup"] = windup
	var foe := s.foe("dummy", at(0.6), {"health": 9999, "patience": 999})
	await go([[0, 3]])
	for i in 30:
		await go([[SPIN, 1]])
		if foe.hp < 9999:
			return s.hero.spin.t
	return -1


func _windup() -> void:
	var usual: int = CmbList.open(CmbList.DEFAULT).data.spin.get("windup", 0)
	var plain := await _first(0)
	check(usual == 0 and plain == 1, "unsaid the spin hits in its first step: %d" % plain)
	var late := await _first(7)
	check(late == 8, "with 7 steps of wind-up it hits in step %d" % late)


func _rings() -> void:
	await yard()
	var show := CmbShow.new(s.hero)
	check(not show._paints_itself(), "a hero without a skin of that kind has the rings")
	var skin := Paints.new()
	s.hero.set_skin(skin)
	check(show._paints_itself(), "a skin that says paints_spin has none over it")
	show.free()
