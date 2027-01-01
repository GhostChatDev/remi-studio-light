extends TestKit
## The add-on State Charts with our start file: parts side by side, ways that wait, guards, back to where it was, and the hit stop.

const Chart = preload("res://game/state_charts/chart.gd")


func run() -> void:
	await _hero()
	await _flow()
	await _many()


## Legs and arms of one body at the same time.
func _hero() -> void:
	var chart := Chart.make(Chart.one("Life", [
		Chart.all("Well", [
			Chart.one("Legs", [Chart.leaf("Ground", [Chart.way("Air", "jump")]), Chart.leaf("Air", [Chart.way("Ground", "landed")])]),
			Chart.one("Arms", [Chart.leaf("Free", [Chart.way("Blow", "hit")]), Chart.leaf("Blow", [Chart.way("Again", "hit"), Chart.way("Free", "", 0.3)]), Chart.leaf("Again", [Chart.way("Free", "", 0.4)])]),
			Chart.way("Hurt", "hurt")]),
		Chart.leaf("Hurt", [Chart.way("Well", "", 0.5)])]))
	var swings: Array[int] = [0]
	Chart.find(chart, "Blow").state_entered.connect(func() -> void: swings[0] += 1)
	root.add_child(chart)
	await frames(2)
	check(_now(chart) == "Ground+Free", "both parts begin with their first state: " + _now(chart))
	chart.send_event("jump")
	chart.send_event("hit")
	check(_now(chart) == "Air+Blow" and swings[0] == 1, "a blow in the air: " + _now(chart))
	near(await _until(chart, "Free"), 18.0, 2.0, "the blow ends by itself after 0.3 s (steps)")
	check(_now(chart) == "Air+Free", "the legs know nothing of it")
	chart.send_event("hit")
	await frames(8)
	chart.send_event("hit")
	await frames(16)
	check(_now(chart) == "Air+Again", "the second blow cuts off the end that waited in the first: " + _now(chart))
	chart.send_event("hurt")
	check(_now(chart) == "Hurt", "a hit ends legs and arms together")
	await frames(5)
	chart.freeze()
	await frames(60)
	check(_now(chart) == "Hurt", "freeze() holds the time: still hurt after 60 steps of hit stop")
	chart.thaw()
	near(await _until(chart, "Ground"), 25.0, 3.0, "thaw(): the rest of the 0.5 s goes on (steps)")
	chart.free()


## The way through a game: title, play, pause and back, the end only with the last life.
func _flow() -> void:
	var flow := Chart.make(Chart.one("Game", [
		Chart.leaf("Title", [Chart.way("Play", "start")]),
		Chart.one("Play", [Chart.leaf("Walk", [Chart.way("Fight", "meet")]), Chart.leaf("Fight"), Chart.last("Last", "Walk"), Chart.way("Pause", "pause"), Chart.way("Over", "died", 0.0, "lives == 0")]),
		Chart.leaf("Pause", [Chart.way("Play/Last", "pause")]),
		Chart.leaf("Over", [Chart.way("Title", "", 0.5)])]), {"lives": 1})
	root.add_child(flow)
	await frames(2)
	var seen: Array[String] = [_now(flow)]
	for event: String in ["start", "meet", "pause", "pause", "died"]:
		flow.send_event(event)
		seen.append(_now(flow))
	check(seen == (["Title", "Walk", "Fight", "Pause", "Fight", "Fight"] as Array[String]), "pause goes back into the fight, and one life is left: " + " > ".join(seen))
	flow.set_expression_property("lives", 0)
	flow.send_event("died")
	check(_now(flow) == "Over", "with the last life it is over")
	await frames(40)
	check(_now(flow) == "Title", "and then the title comes by itself")
	flow.free()


func _many() -> void:
	var charts: Array[StateChart] = []
	for i in 50:
		charts.append(Chart.make(Chart.one("A", [Chart.leaf("B", [Chart.way("C", "go")]), Chart.leaf("C", [Chart.way("B", "", 0.1)])])))
		root.add_child(charts[i])
	await frames(2)
	var from := Time.get_ticks_usec()
	for i in 100:
		for chart in charts:
			chart.send_event("go")
		await frames(1)
	print("NOTE: 50 charts, one event each in every step: %.2f ms a step on this machine" % ((Time.get_ticks_usec() - from) / 100000.0))
	for chart in charts:
		chart.free()


func _until(chart: StateChart, called: String) -> int:
	var steps := 0
	while not Chart.find(chart, called).active and steps < 200:
		await frames(1)
		steps += 1
	return steps


func _now(chart: StateChart) -> String:
	return "+".join(chart.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is AtomicState and n.active).map(func(n: Node) -> String: return n.name))
