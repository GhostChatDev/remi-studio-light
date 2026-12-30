class_name TalLoot
extends RefCounted
## What a beaten foe leaves: chances with a guard against bad luck, so nobody hunts for ever for one scale.
##   TalLoot.roll(book.foes.nibbler, "nibbler", tale) -> {"coins": 3, "items": {"scale": 1}}
##   TalLoot.usual_wait(drop) -> float                     beaten foes for one of it, on the average; the count of the economy uses it


static func roll(foe: Dictionary, name_: String, g: TalGame) -> Dictionary:
	var out := {"coins": g.between(foe.coins[0], foe.coins[1]), "items": {}}
	for d: Dictionary in foe.drops:
		var key := "%s.%s" % [name_, d.item]
		var misses: int = g.now.luck.get(key, 0)
		if g.luck() < d.chance or misses + 1 >= sure_after(d):
			out.items[d.item] = out.items.get(d.item, 0) + d.n
			g.now.luck.erase(key)
		else:
			g.now.luck[key] = misses + 1
	return out


## The foe that brings it for sure, counted from the last one that did.
static func sure_after(d: Dictionary) -> int:
	return d.sure_after if d.sure_after > 0 else maxi(ceili(2.0 / maxf(d.chance, 0.01)), 1)


static func usual_wait(d: Dictionary) -> float:
	var p: float = clampf(d.chance, 0.0, 1.0)
	var most := sure_after(d)
	return most if p <= 0.0 else (1.0 - pow(1.0 - p, most)) / p
