class_name TalTrade
extends RefCounted
## Shops and crafting. A shop has so many of each thing a day. Sell it a material for the first time and it keeps some of it from then on.
##   tale.trade.stock("cobb") -> {"bread": 5}       .buy("cobb", "bread")      .sell("cobb", "scale", 2)        "" when it was done, else why not
##   tale.trade.patterns("ada") -> ["coat"]           .make("coat")            .missing("coat") -> {"scale": 1, "coins": 40}
## Why not is a name of the language file: no.coins, no.stock, no.material ...

var _g: TalGame


func _init(tale: TalGame) -> void:
	_g = tale


# --- shop ------------------------------------------------------------------------------------------------------------------------------------------

## What is there today.
func stock(shop: String) -> Dictionary:
	if _g.now.stock_day.get(shop, -1) != _g.now.day:
		_g.now.stock_day[shop] = _g.now.day
		var s: Dictionary = _g.book.shops[shop]
		var fresh: Dictionary = s.sells.duplicate()
		for item: String in _g.now.fills.get(shop, []):
			fresh[item] = maxi(fresh.get(item, 0), s.fills)
		_g.now.stock[shop] = fresh
	return _g.now.stock[shop]


func price(shop: String, item: String) -> int:
	var s: Dictionary = _g.book.shops[shop]
	var usual: int = _g.book.items[item].price
	return usual if s.sells.has(item) else ceili(usual * s.asks)


## What the shop pays for one. 0: it does not want it.
func pays(shop: String, item: String) -> int:
	var it: Dictionary = _g.book.items[item]
	return 0 if it.kind in ["key", "thing"] or it.price <= 0 else maxi(floori(it.price * _g.book.shops[shop].pays), 1)


func buy(shop: String, item: String) -> String:
	var here := stock(shop)
	if here.get(item, 0) <= 0:
		return "no.stock"
	if _g.now.coins < price(shop, item):
		return "no.coins"
	here[item] -= 1
	_g.bag.pay_in(-price(shop, item))
	_g.bag.add(item)
	return ""


func sell(shop: String, item: String, n: int = 1) -> String:
	var gives := pays(shop, item)
	if gives == 0:
		return "no.want"
	var here := stock(shop)
	if not _g.bag.take(item, n):
		return "no.material"
	here[item] = here.get(item, 0) + n
	_g.bag.pay_in(gives * n)
	var known: Array = _g.now.fills.get_or_add(shop, [])
	if _g.book.items[item].kind == "material" and _g.book.shops[shop].fills > 0 and not item in known and not _g.book.shops[shop].sells.has(item):
		known.append(item)
		here[item] = maxi(here[item], _g.book.shops[shop].fills)
		_g.told.emit("shop_new", {"id": item, "what": _g.book.t("item." + item)})
	return ""


# --- crafting --------------------------------------------------------------------------------------------------------------------------------------

## Patterns she knows and this person can make.
func patterns(who: String = "") -> Array:
	return _g.book.patterns.keys().filter(func(id: String) -> bool: return id in _g.now.patterns and (_g.book.patterns[id].at in ["", who] or who == ""))


## What is not there yet, "coins" too. Empty: it can be made.
func missing(pattern: String) -> Dictionary:
	var p: Dictionary = _g.book.patterns[pattern]
	var out := {}
	for item: String in p.of:
		if _g.bag.count(item) < p.of[item]:
			out[item] = p.of[item] - _g.bag.count(item)
	if _g.now.coins < p.coins:
		out["coins"] = p.coins - _g.now.coins
	return out


func make(pattern: String) -> String:
	var lacks := missing(pattern)
	if not pattern in _g.now.patterns:
		return "no.pattern"
	if not lacks.is_empty():
		return "no.coins" if lacks.keys() == ["coins"] else "no.material"
	var p: Dictionary = _g.book.patterns[pattern]
	for item: String in p.of:
		_g.bag.take(item, p.of[item])
	_g.bag.pay_in(-p.coins)
	_g.now.made[p.makes] = _g.now.made.get(p.makes, 0) + p.n
	_g.told.emit("craft", {"id": p.makes, "what": _g.book.t("item." + p.makes)})
	_g.bag.add(p.makes, p.n, true)
	return ""
