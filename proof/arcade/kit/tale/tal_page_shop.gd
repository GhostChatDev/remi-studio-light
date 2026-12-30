class_name TalPageShop
extends TalPage
## The shop: buy what is there today, sell what is in the bag. Gear shows its comparison before one pays.


func modes() -> Array[String]:
	return ["buy", "sell"]


func fill() -> void:
	var shop := frame.id
	if mode == "buy":
		var here := g.trade.stock(shop)
		for item: String in g.book.items:
			if here.has(item):
				line(item, TalIcon.of(g.book.items[item], look.px(1.5)), t("item." + item), t("ui.costs", {"n": g.trade.price(shop, item)}), false, here[item] <= 0 or g.now.coins < g.trade.price(shop, item))
		return
	for item: String in g.bag.list():
		if g.trade.pays(shop, item) > 0:
			line(item, TalIcon.of(g.book.items[item], look.px(1.5)), "%s x%d" % [t("item." + item), g.bag.count(item)], t("ui.costs", {"n": g.trade.pays(shop, item)}))


func detail(item: String) -> void:
	var it: Dictionary = g.book.items[item]
	var buys := mode == "buy"
	item_head(item, t("ui.left_today", {"n": g.trade.stock(frame.id).get(item, 0)}) if buys else t("ui.have", {"n": g.bag.count(item)}))
	if it.kind == "gear":
		comparison(item)
	elif it.kind == "food":
		_detail.add_child(look.label(t("ui.gives", {"n": it.heals}), 1.0, look.good))
	if buys:
		_detail.add_child(look.label(t("ui.have", {"n": g.bag.count(item)}), 0.9, look.soft))
		action("%s: %s" % [t("ui.buy"), t("ui.costs", {"n": g.trade.price(frame.id, item)})], act.bind(item), "act")
	else:
		action("%s: %s" % [t("ui.sell"), t("ui.costs", {"n": g.trade.pays(frame.id, item)})], act.bind(item), "act")


func act(item: String) -> void:
	did(g.trade.buy(frame.id, item) if mode == "buy" else g.trade.sell(frame.id, item), "coin")
