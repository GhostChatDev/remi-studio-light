extends TestKit
## The screens with real keys, a real controller, a mouse and a finger; three windows and three sizes of letters: nothing sticks out, nothing is cut off.

const LONG: String = "There was a mill on the river once, and the miller knew every stone in it by name. Then the water went away, and the stones forgot their names, one by one, until only the smallest one remembered."

var tale: TalGame
var screens: TalScreens
var opened: Array = []


func steps(n: int) -> void:
	await frames(n)
	await process_frame


func key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await steps(2)
	await steps(2)


func pad(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		Input.parse_input_event(e)
		await steps(2)
	await steps(2)


## Where a place of the picture is in the window: that is what a mouse and a finger tell.
func at_window(at: Vector2) -> Vector2:
	return root.get_final_transform() * at


func click(at: Vector2, finger: bool = false) -> void:
	for down: bool in [true, false]:
		var e: InputEvent
		if finger:
			e = InputEventScreenTouch.new()
			e.index = 0
		else:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.global_position = at_window(at)
		e.position = at_window(at)
		e.pressed = down
		Input.parse_input_event(e)
		await steps(2)
	await steps(2)


func press(id: String, finger: bool = false) -> void:
	var b := screens.top.by_id(id)
	if b == null:
		return check(false, "there is a button %s" % id)
	await click(b.get_global_rect().get_center(), finger)


func run() -> void:
	root.size = Vector2i(1280, 720)
	TalSettings.now = TalSettings.USUAL.duplicate()
	TalSettings.file = ""
	var files := TalSmall.files()
	var text: String = files["talks.txt"] + "\n== long\nmiller: %s\n> %s\n> Yes.\n> No.\n" % [LONG, LONG.left(90)]
	files["shops.json"].shops.mill.sells["flour"] = 9
	tale = TalGame.new(TalSmall.book({"talks.txt": text, "shops.json": files["shops.json"]}))
	tale.slots.folder = "user://tal_screens_"
	for n in [1, 2, 3]:
		tale.slots.remove(n)
	root.add_child(tale)
	screens = TalScreens.make(tale)
	root.add_child(screens)
	screens.opened.connect(func(is_open: bool) -> void: opened.append(is_open))
	await steps(3)
	await _title()
	await _talk()
	await _keys()
	await _pointer()
	await _pad()
	await _remark()
	await _lock()
	await _windows()
	await _long_names()
	await _through_a_message()
	await _tabs_by_their_buttons()
	screens.free()
	tale.free()
	TchPad.finish()
	TchPad.fingers = false
	for n in [1, 2, 3]:
		MonSave.remove("user://tal_screens_small_%d.save" % n)


func _title() -> void:
	screens.open("title")
	await steps(3)
	check(screens.top is TalTitle and screens.top.by_id("load") == null and screens.top.by_id("go_on") == null, "without a saved game there is nothing to load")
	await key(KEY_Z)
	check((screens.top as TalTitle).mode == "new" and root.gui_get_focus_owner() == screens.top.by_id("slot_1"), "yes on New game asks for a slot")
	await key(KEY_C)
	check((screens.top as TalTitle).mode == "", "the roll goes one step back")
	await key(KEY_DOWN)
	await key(KEY_Z)
	check(screens.top.what == "settings", "settings from the title")
	await key(KEY_ESCAPE)
	check(screens.top is TalTitle, "and back to it")
	var said := []
	var hear := func(what: String, slot: int) -> void: said.append([what, slot])
	screens.chosen.connect(hear)
	screens.start("new", 2)
	await steps(2)
	check(said == [["new", 2]] and not screens.is_open() and tale.now.room == "mill" and tale.slots.look(2).is == "good", "a new game in slot 2 is begun and saved")
	tale.bag.pay_in(5)
	tale.slots.save()
	screens.open("title")
	await steps(2)
	(screens.top as TalTitle)._to("new")
	(screens.top as TalTitle)._pick(2)
	await steps(3)
	check(screens.top is TalAskBox and tale.now.coins == 15, "a slot that is used: it asks first")
	await key(KEY_C)
	check(screens.top is TalTitle and tale.slots.look(2).is == "good", "back: nothing is lost")
	screens.close()
	screens.chosen.disconnect(hear)


func _talk() -> void:
	var clock: int = tale.now.steps
	screens.talk(tale.talk_to("miller"))
	await steps(3)
	var box := screens.top as TalTalkBox
	check(box.shown == "Rats in the flour." and not box.whole(), "the words come one letter after the other")
	await key(KEY_X)
	check(box.whole() and box.choices.is_empty(), "a press shows them all")
	await key(KEY_X)
	check(box.choices == ["I will help.", "No."], "the next one brings the answers; the one that does not fit is not there")
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner() == box.by_id("answer_1"), "down goes to the second")
	await key(KEY_UP)
	await key(KEY_Z)
	check(box.shown == "Good!" and tale.quests.is_in("rats", "on"), "the first begins the job")
	screens.open("log")
	await steps(3)
	check(screens.top.what == "log" and paused and tale.said.size() == 3, "the log lies over it")
	await key(KEY_C)
	check(screens.top == box and box.shown == "Good!", "and gives it back")
	await key(KEY_V)
	await steps(3)
	check(not screens.is_open() and not paused, "skip runs to the end")
	check(tale.now.steps > clock, "the world went on while they talked")
	screens.talk(TalTalk.new(tale, "guard_day"))
	await steps(2)
	await key(KEY_V)
	check(screens.is_open() and screens.top.what == "craft", "what the talk asks for opens after it")
	await key(KEY_C)
	check(screens.is_open() and screens.top.what == "shop", "and the next after that")
	await key(KEY_C)
	check(not screens.is_open(), "then it is the game's turn")


func _keys() -> void:
	opened.clear()
	tale.bag.add("cap")
	await key(KEY_TAB)
	check(screens.top.what == "bag" and paused and opened == [true], "Tab opens the bag, the world stands still")
	screens.top.choose("line_cap")
	await key(KEY_Z)
	check(tale.bag.worn("hat") == "cap", "yes puts it on")
	await key(KEY_Z)
	check(tale.bag.worn("hat") == "", "yes again takes it off")
	for word: String in ["jobs", "map", "level", "settings", "bag"]:
		await key(KEY_E)
		check(screens.top.what == word, "E turns to %s" % word)
	await key(KEY_R)
	check(screens.top.what == "settings", "R turns back")
	screens.top.choose("more_big")
	var before := screens.look.size
	await key(KEY_Z)
	check(TalSettings.now.big == 2 and screens.look.size > before and root.gui_get_focus_owner() == screens.top.by_id("more_big"), "larger letters at once, and the same button stays chosen")
	await key(KEY_LEFT)
	await key(KEY_Z)
	check(TalSettings.now.big == 1, "and smaller again")
	await key(KEY_ESCAPE)
	check(not screens.is_open() and not paused and opened == [true, false], "Escape shuts it")
	await key(KEY_M)
	check(screens.top.what == "map", "M opens the map")
	await key(KEY_M)
	await key(KEY_C)
	tale.now.health = 50
	await key(KEY_Q)
	check(tale.now.health == 70, "Q eats a bun: %d" % tale.now.health)
	tale.levels.add(40)
	await key(KEY_TAB)
	screens.open("level")
	await steps(2)
	await key(KEY_DOWN)
	await key(KEY_Z)
	check(tale.now.points == {"attack": 1} and tale.now.free == 0, "a point goes to Attack")
	screens.close()
	await steps(3)


## The first tap only chooses, the button at the right does it.
func _pointer() -> void:
	tale.bag.pay_in(60)
	for finger: bool in [false, true]:
		var by := "finger" if finger else "mouse"
		screens.open("shop", "mill")
		await steps(4)
		var had := tale.bag.count("flour")
		await press("line_flour", finger)
		check(tale.bag.count("flour") == had and (screens.top as TalFrame).page.picked == "flour", "%s: a tap chooses" % by)
		await press("act", finger)
		check(tale.bag.count("flour") == had + 1, "%s: the button buys" % by)
		await press("mode_sell", finger)
		await press("line_flour", finger)
		await press("act", finger)
		check(tale.bag.count("flour") == had, "%s: and sells" % by)
		await press("close", finger)
		check(not screens.is_open(), "%s: Close closes" % by)
		screens.talk(TalTalk.new(tale, "long"))
		await steps(2)
		var box := screens.top as TalTalkBox
		await click(Vector2(200, 100), finger)
		check(box.whole(), "%s: a tap anywhere shows all words" % by)
		await click(Vector2(200, 100), finger)
		await press("answer_2", finger)
		await steps(3)
		check(not screens.is_open(), "%s: an answer is a button" % by)


func _pad() -> void:
	await pad(JOY_BUTTON_BACK)
	check(screens.is_open() and screens.by_pad, "a controller: Back opens the bag")
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(screens.top.what in TalScreens.TABS and screens.button_name("act_jump") == "A", "the shoulder turns the page, hints name its buttons")
	await pad(JOY_BUTTON_B)
	check(not screens.is_open(), "B goes back")
	Input.action_press("act_jump")
	screens.open("bag")
	await steps(3)
	screens.close()
	check(screens.buttons() & ActInput.JUMP == 0, "a button that was held while a screen shut is no jump")
	Input.action_release("act_jump")
	await steps(3)
	screens.buttons()
	Input.action_press("act_jump")
	check(screens.buttons() & ActInput.JUMP != 0, "the next press is one")
	Input.action_release("act_jump")
	await steps(2)


func _remark() -> void:
	var fights := [true]
	screens.fighting = func() -> bool: return fights[0]
	tale.enter("yard", "D")
	await steps(400)
	check(screens.remark.talk == null, "in a fight the companion is silent")
	tale.ask_for("talk", "gift")
	await steps(60)
	check(not screens.is_open(), "and no talk opens in the middle of it")
	fights[0] = false
	await steps(60)
	check(screens.is_open() and screens.top.what == "talk", "it opens when the fight is over")
	await key(KEY_V)
	await key(KEY_V)
	for i in 400:
		await steps(1)
		if screens.remark.says != "":
			break
	check(screens.remark.says == "Look!", "after it she says it")
	fights[0] = true
	await steps(2)
	check(screens.remark.talk == null and not tale.now.remarks.has("gift"), "a fight cuts her short: then it is not said yet")
	fights[0] = false
	await steps(900)
	check(tale.now.remarks.has("gift") and screens.remark.talk == null, "she says it again, to the end, once")
	screens.fighting = Callable()


func _lock() -> void:
	var done := [0]
	screens.pick_lock(0, func() -> void: done[0] += 1)
	check(done[0] == 1 and not screens.is_open(), "no pins: open at once")
	screens.pick_lock(2, func() -> void: done[0] += 1)
	for i in 60 * 30:
		await steps(1)
		if not screens.is_open():
			break
		var s := screens.top as TalLockScreen
		if s.lock.is_over() and s._end == 0:
			s.yes()
	check(done[0] == 2, "two pins in the gap: open")


## Every screen in every window with every size of letters.
func _windows() -> void:
	screens.set_physics_process(false)
	tale.now.stones = ["yard.S"]
	tale.learn_pattern("helm")
	for i in 3:
		tale.bag.add("pie")
	tale.bag.add("helm")
	TchPad.begin({"play": {"move": "cross", "buttons": [["A", "JUMP"]]}})
	var was := root.size
	for spec: Array in [[Vector2i(1920, 1080), false], [Vector2i(1280, 720), false], [Vector2i(844, 390), true]]:
		TchPad.fingers = spec[1]
		root.size = spec[0]
		await steps(2)
		for big in [1, 2, 3]:
			TalSettings.now.big = big
			screens.relook()
			var out: Array[String] = []
			for what: String in ["title", "bag", "jobs", "map", "level", "settings", "shop", "craft", "log"]:
				screens.open(what, {"shop": "mill", "craft": "guard"}.get(what, ""))
				await steps(4)
				out.append_array(_sticks_out(what))
			for id: String in ["long", "miller_first"]:
				var talk := TalTalk.new(tale, id)
				screens.talk(talk)
				await steps(4)
				out.append_array(_sticks_out(id))
				screens.top.yes()
				screens.top.yes()
				await steps(4)
				out.append_array(_sticks_out(id + ", answers"))
			screens.close()
			var points := screens.look.size / TchPad.point_of(screens.look.view, Vector2(root.size), 1.0)
			check(out.is_empty(), "%s, letters %d: %.0f points high, all in the picture %s" % [spec[0], big, points, out])
			check(points >= 14.0, "and never smaller than 14 points")
	TchPad.fingers = false
	root.size = was
	TalSettings.now.big = 1
	screens.relook()
	screens.set_physics_process(true)


## Names of one word that never ends, everywhere, on a phone and in a small window: other languages do that.
func _long_names() -> void:
	var word := "Donaudampfschifffahrtsgesellschaftskapitaensmuetze"
	screens.set_physics_process(false)
	for id: String in tale.book.words.all:
		if not id.begins_with("miller") and id.get_slice(".", 0) in ["title", "item", "person", "quest", "foe", "shop", "area", "room", "slot", "skill"]:
			tale.book.words.all[id] = word
	var was := root.size
	for spec: Array in [[Vector2i(1280, 720), false, 1], [Vector2i(844, 390), true, 1], [Vector2i(844, 390), true, 3]]:
		TchPad.fingers = spec[1]
		root.size = spec[0]
		TalSettings.now.big = spec[2]
		await steps(2)
		screens.relook()
		var out: Array[String] = []
		for what: String in ["title", "bag", "jobs", "map", "level", "settings", "shop", "craft", "log"]:
			screens.open(what, {"shop": "mill", "craft": "guard"}.get(what, ""))
			await steps(4)
			out.append_array(_sticks_out(what))
		screens.talk(TalTalk.new(tale, "long"))
		await steps(4)
		out.append_array(_sticks_out("talk"))
		screens.close()
		screens.ask(tale.book.t("ui.wear_now", {"what": word}), [["Yes " + word, Callable()], ["No", Callable()]])
		await steps(4)
		out.append_array(_sticks_out("question"))
		screens.close()
		tale.bag.add("cap")
		tale.ask_for("nothing", "")
		screens.hud.prompt("Talk: " + word + " " + word, Callable())
		await steps(1)
		var view := Rect2(Vector2.ZERO, screens.look.view).grow(1.5)
		for c: Control in [screens.hud._offer, screens.toasts._box]:
			if not view.encloses(c.get_global_rect()):
				out.append("while one plays: %s" % c.get_global_rect())
		check(out.is_empty(), "endless words, %s, letters %d: all in the picture %s" % [spec[0], spec[2], out.slice(0, 8)])
	TchPad.fingers = false
	root.size = was
	TalSettings.now.big = 1
	screens.relook()
	screens.set_physics_process(true)


## Parts outside of the picture or of the list they are in may be scrolled to; all others have to be seen whole.
func _sticks_out(what: String) -> Array[String]:
	var out: Array[String] = []
	var view := Rect2(Vector2.ZERO, screens.look.view).grow(1.5)
	for c: Control in screens.top.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.size.x < 1.0:
			continue
		var up: Node = c.get_parent()
		while up != screens.top and not up is ScrollContainer:
			up = up.get_parent()
		if up is ScrollContainer:
			if c.get_global_rect().end.x > (up as Control).get_global_rect().end.x + 2.0:
				out.append("%s: %s is wider than its list by %.0f" % [what, _name(c), c.get_global_rect().end.x - (up as Control).get_global_rect().end.x])
		elif not view.encloses(c.get_global_rect()):
			out.append("%s: %s %s" % [what, _name(c), c.get_global_rect()])
		if c is Button and (c as Button).clip_text and c.get_theme_default_font().get_string_size((c as Button).text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x > c.size.x:
			out.append("%s: the word %s is cut off" % [what, (c as Button).text])
	return out


func _name(c: Control) -> String:
	return "\"%s\"" % c.get("text") if c is Label or c is Button else "%s of %d, %s" % [c.get_class(), c.get_child_count(), c.get_parent().get_class()]


## A tab is changed by its own button: the page it sits on may not be freed while the button is still sending (the engine says so in a red line).
func _tabs_by_their_buttons() -> void:
	screens.close()
	screens.open("bag")
	await steps(3)
	screens.top.by_id("tab_map").pressed.emit()
	await steps(3)
	check(screens.top != null and screens.top.what == "map", "a tab button goes to its page: %s" % [screens.top.what if screens.top != null else "none"])
	screens.close()


## A message lies over a button for three seconds: a click and a finger go through it.
func _through_a_message() -> void:
	screens.close()
	screens.open("bag")
	await steps(3)
	screens.toasts.say("A message as wide as it gets, right over the button below it")
	await steps(3)
	var button := screens.top.by_id("close")
	screens.toasts._box.global_position = button.get_global_rect().get_center() - screens.toasts._box.size * 0.5
	var found := 0
	for c: Control in screens.toasts._box.find_children("*", "Control", true, false):
		found += int(c.mouse_filter != Control.MOUSE_FILTER_IGNORE)
	check(found == 0, "nothing in a message catches a click (%d do)" % found)
	await click(button.get_global_rect().get_center())
	check(screens.top == null, "a click goes through a message to the button below it")
