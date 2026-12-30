class_name TalScreens
extends CanvasLayer
## All screens of an adventure above the game: talk, bag, jobs, map, level, settings, shop, workbench, lock, title; words that pop up, remarks on the way.
##   var screens := TalScreens.make(tale, func() -> bool: return is_fighting); add_child(screens)
##   screens.talk(tale.talk_to("dorrit"))      screens.open("bag")      screens.pick_lock(2, func() -> void: tale.open("reeds.C"))
##   screens.opened.connect(func(is_open: bool) -> void: ...)           the game mutes its buttons meanwhile; the world stands still by itself
## Keys, controller, mouse and touch: up, down, left, right choose; jump or attack says yes; roll goes back; Tab opens the bag, M the map, Q eats.

signal opened(is_open: bool)
signal chosen(what: String, slot: int)               # from the title and the settings: new, load, leave
signal ate(amount: int)

const TABS: Array[String] = ["bag", "jobs", "map", "level", "settings"]
## action -> [keys, button of a controller]
const ACTIONS: Dictionary = {"act_pause": [[KEY_ESCAPE], JOY_BUTTON_START], "tal_book": [[KEY_TAB, KEY_B], JOY_BUTTON_BACK], "tal_map": [[KEY_M], JOY_BUTTON_LEFT_STICK], "tal_eat": [[KEY_Q], JOY_BUTTON_RIGHT_STICK],
	"tal_next": [[KEY_E, KEY_PAGEDOWN], JOY_BUTTON_RIGHT_SHOULDER], "tal_before": [[KEY_R, KEY_PAGEUP], JOY_BUTTON_LEFT_SHOULDER]}
const WAIT: int = 22                                 # steps a way is held before it repeats
const REPEAT: int = 6
const CALM: int = 40                                 # steps after a fight before somebody speaks

var tale: TalGame
var look: TalLook
var fighting: Callable = Callable()                  # func() -> bool: then nobody makes remarks
var may_open: bool = true                            # false: Tab, M and Q do nothing (title, a cut scene)
var talk_stops_world: bool = false                   # true: the world stands still while people talk, too
var talk_above: bool = false                         # true: the box for talk stands at the top, so the people below stay in sight
var travel_from: String = "stone"                    # or "everywhere"
var at_stone: bool = false                           # she stands at one; TalRoom writes it
var stands: Vector2 = Vector2.INF                    # where she is in the room, 0 to 1, for the map; TalRoom writes it
var by_touch: bool = false                           # a finger or a mouse was used last
var by_pad: bool = false
var top: TalScreen = null
var tab: String = "bag"
var toasts: TalToasts
var remark: TalRemark
var hud: TalHud
var _below: Array[TalScreen] = []                    # what waits under the open one
var _muted: int = 0                                  # buttons that were pressed for a screen; they count again once they were let go
var _root: Control
var _held: Dictionary = {}
var _calm: int = 0
var _quiet: int = 0                                  # steps in which the press that opened a screen does not count


static func make(of: TalGame, is_fighting: Callable = Callable()) -> TalScreens:
	var s := TalScreens.new()
	s.tale = of
	s.fighting = is_fighting
	return s


func _init() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	ActInput.setup()
	_actions()
	look = TalLook.open(tale.book.folder, get_viewport())
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	hud = TalHud.new()
	remark = TalRemark.new()
	toasts = TalToasts.new()
	for c: Control in [hud, remark, toasts]:
		c.set("host", self)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		_root.add_child(c)
	_dress()
	get_viewport().size_changed.connect(relook)
	tale.asks.connect(_asked)


func _exit_tree() -> void:
	get_tree().paused = false


static func _actions() -> void:
	for action: String in ACTIONS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in ACTIONS[action][0]:
			var k := InputEventKey.new()
			k.physical_keycode = key
			InputMap.action_add_event(action, k)
		var b := InputEventJoypadButton.new()
		b.device = -1
		b.button_index = ACTIONS[action][1]
		InputMap.action_add_event(action, b)


## After another window or another size of letters.
func relook() -> void:
	look.measure(get_viewport())
	_dress()
	if top != null:
		top.rebuild()


## Where the game goes on after the title: a new game, a saved one, or away.
func start(what: String, slot: int) -> void:
	if what == "leave":
		return chosen.emit(what, slot)
	toasts.clear()
	tale.slots.use(slot)
	if what == "new":
		tale.begin()
		tale.slots.save(slot, true)
	else:
		var is_: String = tale.slots.look(slot).is
		var why := tale.slots.load(slot)
		if why != "":
			return toasts.say(tale.book.t(why))
		if is_ == "second":
			toasts.say(tale.book.t("save.second"))
	TalSettings.put("slot", slot)
	close()
	chosen.emit(what, slot)


func _dress() -> void:
	_root.theme = look.theme
	for c: Control in [hud, remark, toasts]:
		c.call("relook")


# --- open and shut ---------------------------------------------------------------------------------------------------------------------------------

func is_open() -> bool:
	return top != null


func open(what: String, id: String = "") -> void:
	var s: TalScreen
	if what == "shop" and not tale.book.shops.has(id):
		push_warning("TalScreens: there is no shop \"%s\"" % id)
		return
	var over := what == "log" or what == "settings" and top != null and top.what == "title"
	match what:
		"title": s = TalTitle.new()
		"bag", "jobs", "map", "level", "settings", "shop", "craft", "log": s = TalFrame.new()
		_:
			push_warning("TalScreens: there is no screen \"%s\"" % what)
			return
	if what in TABS and what != "settings":
		tab = what
	s.what = what
	s.id = id
	_show(s, over)


## A question with a few answers, over whatever is open: ask("Put it on?", [["Yes", func() -> void: ...], ["No", Callable()]]). Back is the answer that does nothing.
func ask(question: String, answers: Array) -> void:
	var s := TalAskBox.new()
	s.what = "ask"
	s.question = question
	s.answers = answers
	_show(s, true)


## The buttons for the hero, as ActInput.read(): nothing while a screen is open, and the press that shut it is no jump.
func buttons() -> int:
	var now := ActInput.read()
	if top != null:
		_muted = ~0
		return 0
	_muted &= now
	return now & ~_muted


func talk(t: TalTalk) -> void:
	if t == null:
		return
	var s := TalTalkBox.new()
	s.what = "talk"
	s.talk = t
	_show(s)


## The small game of a lock; `then` is called when it is open. 0 pins: at once.
func pick_lock(pins: int, then: Callable) -> void:
	if pins <= 0:
		then.call()
		return
	var s := TalLockScreen.new()
	s.what = "lock"
	s.lock = TalLock.new(pins, tale.now.steps, ActJuice.calm)
	s.then = then
	_show(s)


func _show(s: TalScreen, over: bool = false) -> void:
	var was := top != null
	if was and over:
		top.remember()
		top.visible = false
		_below.append(top)
	elif was:                                      # out of sight at once, gone a moment later: its own button may be what called this
		top.visible = false
		_root.remove_child(top)
		top.queue_free()
	top = s
	s.host = self
	s.g = tale
	_root.add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.rebuild()
	_quiet = 2
	_stand_still()
	_root.move_child(toasts, -1)
	if not was:
		TchPad.use("tale")                 # a layout that is not there: the thumbs touch the screens themselves
		opened.emit(true)


## Shuts the open one: then comes what lay under it, or what was asked for meanwhile, or the game.
func close() -> void:
	if top == null:
		return
	top.queue_free()
	top.visible = false
	top = null
	_quiet = 2
	if not _below.is_empty():
		top = _below.pop_back()
		top.visible = true
		top.rebuild()
	elif not _waiting().is_empty() and not is_fighting():
		_serve_next()
	_stand_still()
	_muted = ~0
	if top == null:
		TchPad.use("play")
		opened.emit(false)


func _stand_still() -> void:
	var still := top != null and (not top.what in ["talk", "title"] or talk_stops_world)
	get_tree().paused = still
	tale.time_runs = top == null


func _asked(what: String, id: String) -> void:
	if not what in ["shop", "craft", "talk"]:
		return
	if top != null or is_fighting():
		_waiting().append([what, id])
		_calm = CALM
	else:
		_serve(what, id)


func is_fighting() -> bool:
	return fighting.is_valid() and fighting.call()


## What waits until nothing is open, [what, id]. It is a part of the tale, so a surprise that did not come yet is saved, too.
func _waiting() -> Array:
	return tale.now.waits


func _serve_next() -> void:
	var next: Array = _waiting().pop_front()
	_serve(next[0], next[1])


## What was asked for in a fight comes when it is over and she has landed.
func _serve_later() -> void:
	_calm = CALM if is_fighting() else _calm - 1
	if _calm <= 0:
		_serve_next()


func _serve(what: String, id: String) -> void:
	if what == "talk":
		talk(TalTalk.new(tale, id))
	else:
		open(what, id)


# --- buttons ---------------------------------------------------------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		by_touch = true
	elif event is InputEventKey:
		by_touch = false
		by_pad = false
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		by_touch = false
		by_pad = true
	if TchPad.on() != (look.finger > 0.0):
		relook.call_deferred()
	if top == null or event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
		return
	for action: String in ["ui_up", "ui_down", "ui_left", "ui_right", "ui_accept", "ui_cancel", "ui_focus_next", "ui_focus_prev", "ui_page_up", "ui_page_down"]:
		if event.is_action(action):                      # read below, in steps, the same way for all
			get_viewport().set_input_as_handled()
			return


static func pressed(actions: Array) -> bool:
	return actions.any(func(a: String) -> bool: return InputMap.has_action(a) and Input.is_action_just_pressed(a))


func _physics_process(_delta: float) -> void:
	if top == null:
		_quiet -= int(_quiet > 0)
		if not _waiting().is_empty() and tale.now.room != "":
			_serve_later()
		if top == null and may_open and _quiet == 0 and tale.now.room != "":
			_play_buttons()
		return
	_quiet -= int(_quiet > 0)
	if _quiet > 0:
		return
	if pressed(["act_pause"]):
		if top.what == "title":
			return start("leave", 0)
		if top.what == "talk":                           # never cut off: what it gives would be lost
			return top.more()
		return close()
	if pressed(["act_dash", "ui_cancel"]):
		if not top.back() and top.what != "title":
			close()
		return
	if pressed(["act_jump", "act_attack", "ui_accept"]):
		return top.yes()
	if pressed(["act_shoot"]):
		return top.more()
	if top.what in TABS and tale.now.room != "":
		if pressed(["tal_book"]):
			return close()
		var by := int(pressed(["tal_next"])) - int(pressed(["tal_before"]))
		if by != 0:
			return open(TABS[posmod(TABS.find(top.what) + by, TABS.size())])
	for way: Array in [["act_up", SIDE_TOP], ["act_down", SIDE_BOTTOM], ["act_left", SIDE_LEFT], ["act_right", SIDE_RIGHT]]:
		_held[way[0]] = _held.get(way[0], 0) + 1 if Input.is_action_pressed(way[0]) else 0
		var t: int = _held[way[0]]
		if pressed([way[0]]) or t > WAIT and (t - WAIT) % REPEAT == 0:
			top.move(way[1])


func _play_buttons() -> void:
	if pressed(["tal_book"]):
		open(tab)
	elif pressed(["tal_map"]):
		open("map")
	elif pressed(["act_pause"]):
		open("settings")
	elif pressed(["tal_eat"]):
		quick_eat()


## The button for food: the best that is there, or a word why not.
func quick_eat() -> void:
	var food := tale.bag.best_food()
	if food == "":
		toasts.say(tale.book.t("no.whole" if tale.now.health >= tale.most_health() else "no.food"))
		SndBox.play("menu")
		return
	var got := tale.bag.eat(food)
	SndBox.play("heal")
	ate.emit(got)


## The name of a button on what the player holds: keys, controller or thumbs.
func button_name(action: String) -> String:
	var spec: Array = ACTIONS[action] if ACTIONS.has(action) else [ActInput.ACTIONS[action][1], ActInput.ACTIONS[action][2]]
	if TchPad.on():
		return TchPad.word_of(spec[1])
	if by_pad:
		return {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_BACK: "Back", JOY_BUTTON_START: "Start",
			JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_DPAD_UP: "Up"}.get(spec[1], "")
	return OS.get_keycode_string(spec[0][0])
