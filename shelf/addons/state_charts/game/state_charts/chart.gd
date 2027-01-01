extends RefCounted
## Charts of states made in a few lines of code, for the add-on State Charts. Yours now: change it.
##   const Chart = preload("res://game/state_charts/chart.gd")
##   var door := Chart.make(Chart.one("Door", [Chart.leaf("Shut", [Chart.way("Open", "pushed")]), Chart.leaf("Open", [Chart.way("Shut", "", 2.0)])]))
##   add_child(door)
## `one`: exactly one of its parts is active, first the first. `all`: all its parts are active, side by side. `leaf`: a state without parts.
## `last`: goes back to the part that was active when the state around it was left. `find(door, "Open")` gives a state: .active, .state_entered, .state_exited.


static func make(first: StateChartState, values: Dictionary = {}) -> StateChart:
	var chart := StateChart.new()
	chart.initial_expression_properties = values       # each value that an only_if asks for must stand here
	chart.add_child(first)
	return chart


static func one(called: String, inside: Array) -> CompoundState:
	var state: CompoundState = _with(CompoundState.new(), called, inside)
	state.initial_state = NodePath(str(inside[0].name))
	return state


static func all(called: String, inside: Array) -> ParallelState:
	return _with(ParallelState.new(), called, inside)


static func leaf(called: String, ways: Array = []) -> AtomicState:
	return _with(AtomicState.new(), called, ways)


static func last(called: String, else_to: String) -> HistoryState:
	var state := HistoryState.new()
	state.name = called
	state.default_state = NodePath("../" + else_to)
	return state


## From the state it is put into to a sister state ("Air"), a part of a sister ("Play/Last") or, with "../", one floor up.
## Without an event it goes by itself, after so many seconds. only_if is a sentence on the values of the chart: "lives == 0".
static func way(to: String, event: String = "", after: float = 0.0, only_if: String = "") -> Transition:
	var out := Transition.new()
	out.name = ("%s_%s" % [event if event != "" else "then", to.get_file()]).validate_node_name()
	out.to = NodePath("../../" + to)
	out.event = event
	out.delay_in_seconds = str(after)
	if only_if != "":
		var guard := ExpressionGuard.new()
		guard.expression = only_if
		out.guard = guard
	return out


static func find(chart: StateChart, called: String) -> StateChartState:
	return chart.find_child(called, true, false)


static func _with(state: StateChartState, called: String, inside: Array) -> StateChartState:
	state.name = called
	for part: Node in inside:
		state.add_child(part)
	return state
