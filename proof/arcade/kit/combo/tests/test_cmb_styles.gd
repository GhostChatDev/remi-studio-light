extends CmbBench
## Bots play the same waves: using everything beats every single trick, and the check says so when one trick wins. Slow: about 15 s.


func run() -> void:
	var list := CmbList.open()
	var got := await CmbStyles.compare(self, list)
	print("\n".join(CmbStyles.told(got)))
	check(CmbStyles.problems(got).is_empty(), "nothing is out of balance: %s" % [CmbStyles.problems(got)])
	check(got.mixed.points > got.spin.points * 1.3 and got.mixed.points > got.mash.points * 1.15, "everything together (%d) beats only spinning (%d) and only one button (%d) clearly" % [got.mixed.points, got.spin.points, got.mash.points])
	for way: String in got:
		check(got[way].waves == 6, "\"%s\" gets through all the waves too: it is no wrong way, only a slower one" % way)
	list.data.spin.damage = 14
	list.data.spin.refills = 200.0
	var strong := await CmbStyles.compare(self, list, ["spin", "mixed"], [1])
	check("spin" in str(CmbStyles.problems(strong)), "a spin that is too strong is found out: %s" % [CmbStyles.told(strong)])
