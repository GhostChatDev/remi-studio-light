class_name TalLockScreen
extends TalScreen
## The small game of a lock on the screen: a light glides over a row of reeds, press while it is over the gap. The rules are TalLock.
##   screens.pick_lock(2, func() -> void: tale.open("reeds.C"))

var lock: TalLock
var then: Callable
var _row: Control
var _says: Label
var _flash: int = 0
var _end: int = 0


func build() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	var middle := CenterContainer.new()
	middle.set_anchors_preset(PRESET_FULL_RECT)
	middle.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(middle)
	var panel := PanelContainer.new()
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	middle.add_child(panel)
	var all := VBoxContainer.new()
	all.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_child(all)
	var head := HBoxContainer.new()
	head.add_child(look.short(t("lock.title"), 1.2, look.gold))
	var out := look.button(t("ui.close"), host.close, "close")
	out.focus_mode = FOCUS_NONE
	head.add_child(out)
	all.add_child(head)
	_row = Control.new()
	_row.custom_minimum_size = Vector2(minf(look.size * 26.0, look.view.x * 0.84), look.size * 7.0)
	_row.mouse_filter = MOUSE_FILTER_IGNORE
	_row.draw.connect(_draw_row)
	all.add_child(_row)
	_says = look.label(t("lock.how"), 1.0, look.ink)
	_says.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	all.add_child(_says)


func _physics_process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	_flash -= int(_flash > 0)
	if _end > 0:
		_end -= 1
		if _end == 0:
			var done := then
			host.close()
			done.call()
		return
	lock.step()
	_row.queue_redraw()


func yes() -> void:
	if _end > 0:
		return
	_flash = 14
	match lock.press():
		"open":
			_says.text = t("lock.open")
			SndBox.play("door")
			_end = 36
		"pin": SndBox.play("select")
		"miss":
			_says.text = t("lock.miss")
			SndBox.play("menu")
	_row.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		yes()


func _draw_row() -> void:
	var w := _row.size.x
	var u := look.size
	var y := _row.size.y
	for i in lock.pins:                                   # the pins: sunk ones are lower and hold a tick
		var at := Vector2(w * 0.5 + (i - (lock.pins - 1) * 0.5) * u * 1.8, u * 0.7)
		if i < lock.done:
			TalIcon.sign(_row, at, "done", u * 0.55)
		else:
			_row.draw_arc(at, u * 0.5, 0, TAU, 24, look.soft, u * 0.1)
	var left := w * (lock.gap_at - lock.gap() * 0.5)
	var right := w * (lock.gap_at + lock.gap() * 0.5)
	_row.draw_rect(Rect2(left, u * 1.7, right - left, y - u * 1.7), Color(look.gold, 0.16))
	for i in 41:                                          # reeds, bent apart at the gap
		var x := w * i / 40.0
		if x > left and x < right:
			continue
		var tall := (0.62 + 0.3 * absf(sin(i * 2.4))) * (y - u * 2.0)
		_row.draw_line(Vector2(x, y), Vector2(x + sin(i * 1.7) * u * 0.2, y - tall), Color("#7f9a5a").darkened(0.25 * (i % 3)), u * 0.16)
	for x: float in [left, right]:
		_row.draw_line(Vector2(x, u * 1.7), Vector2(x, y), look.gold, u * 0.09)
	var at := Vector2(w * lock.light(), y * 0.56)
	for i in 4:
		_row.draw_circle(at, u * (1.1 - i * 0.22), Color(look.gold, 0.12 + 0.1 * i))
	_row.draw_circle(at, u * 0.24, Color.WHITE)
	if _flash > 0:
		_row.draw_arc(at, u * (0.7 + (14 - _flash) * 0.06), 0, TAU, 32, Color(look.ink, _flash / 14.0), u * 0.1)
