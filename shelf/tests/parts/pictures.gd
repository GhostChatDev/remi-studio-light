extends SceneTree
## For test_pictures.gd, in a program that draws: does every number of every shader do something? The clock stands still (TIME follows Engine.time_scale),
## so of two pictures only the one number that was changed is different. Writes {shader: {number: [share of the picture that changed, share of the outline]}}.

const PX: int = 160
const HEM_PX: int = 480
const WAIT: int = 2                  # pictures until a change is surely seen
const TELLS: float = 6.0 / 255.0     # a colour that changed less did not change

var room: SubViewport
var out: Dictionary = {}


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	for item: String in Knobs.ALL:
		out[item] = await _item(item)
	out["twice"] = {"blur": await _twice("blur"), "shockwave": await _twice("shockwave")}
	out["torn"] = await _torn()
	out["hem"] = await _hem()
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string(JSON.stringify(out, "\t"))
	file.close()
	quit()


func _item(item: String) -> Dictionary:
	var stage: Dictionary = Knobs.stage(item, _room())
	var look: ShaderMaterial = stage.look
	for i in 40:                                     # wind and water need a time that is not 0
		await process_frame
	Engine.time_scale = 0.0
	var was := await _picture()
	var said := {"nothing": _apart(was, await _picture())}
	for number: String in Knobs.ALL[item]:
		var before: Variant = look.get_shader_parameter(number)
		look.set_shader_parameter(number, Knobs.ALL[item][number])
		said[number] = _apart(was, await _picture())
		look.set_shader_parameter(number, before)
	(stage.off as Callable).call()
	said["without"] = _apart(was, await _picture())
	(stage.on as Callable).call()
	Engine.time_scale = 1.0
	for i in 25:
		await process_frame
	Engine.time_scale = 0.0
	said["time"] = _apart(was, await _picture())
	Engine.time_scale = 1.0
	room.queue_free()
	await process_frame
	return said


## The same place drawn twice as large: how far the two are apart, as a share of what the effect does. Near 0 when its numbers are shares of the picture.
func _twice(item: String) -> float:
	var small: Array[Image] = []
	for big: int in [1, 2]:
		var stage: Dictionary = Knobs.stage(item, _room())
		room.size = Vector2i(PX, PX) * big
		room.canvas_transform = Transform2D().scaled(Vector2.ONE * big)
		for off: bool in [false, true]:
			if off:
				(stage.off as Callable).call()
				room.get_child(-1).hide()
			var picture := await _picture()
			picture.resize(PX, PX, Image.INTERPOLATE_BILINEAR)
			small.append(picture)
		room.queue_free()
		await process_frame
	return _sum(small[0], small[2]) / _sum(small[0], small[1])


## The share of the picture in colours that nobody painted, while a young ring runs over it: a hero in it must stay a hero, not three stripes.
func _torn() -> float:
	var stage: Dictionary = Knobs.stage("shockwave", _room())
	var painted := {}
	(stage.off as Callable).call()
	room.get_child(-1).hide()
	var before := await _picture()
	for y in PX:
		for x in PX:
			painted[before.get_pixel(x, y).to_rgba32()] = true
	(stage.on as Callable).call()
	room.get_child(-1).show()
	stage.look.set_shader_parameter("glow", Color(1, 1, 1, 0))
	stage.look.set_shader_parameter("progress", 0.25)
	var after := await _picture()
	var strange := 0
	for y in PX:
		for x in PX:
			strange += int(not painted.has(after.get_pixel(x, y).to_rgba32()))
	room.queue_free()
	await process_frame
	return strange / float(PX * PX)


func _sum(a: Image, b: Image) -> float:
	var out_sum := 0.0
	for y in PX:
		for x in PX:
			var one := a.get_pixel(x, y)
			var two := b.get_pixel(x, y)
			out_sum += absf(one.r - two.r) + absf(one.g - two.g) + absf(one.b - two.b)
	return out_sum


## The free edge of the flag at six moments: how often it turns back on its way down. A clean hem bows two or three times, a torn one in every row of corners.
func _hem() -> Array:
	var turns: Array = []
	Knobs.stage("flag", _room())
	room.size = Vector2i(HEM_PX, HEM_PX)
	for shot in 6:
		for i in 20:
			await process_frame
		var picture := await _picture()
		var edge: Array[int] = []
		for y in HEM_PX:
			for x in range(HEM_PX - 1, -1, -1):
				if picture.get_pixel(x, y).a > 0.5:
					edge.append(x)
					break
		var n := 0
		var way := 0
		var turned := edge[12]
		for i in range(12, edge.size() - 12):        # not the two corners
			if way >= 0 and edge[i] < turned - 1 or way <= 0 and edge[i] > turned + 1:
				n += int(way != 0)
				way = signi(edge[i] - turned)
				turned = edge[i]
			elif way * (edge[i] - turned) > 0:
				turned = edge[i]
		turns.append(n)
	room.queue_free()
	await process_frame
	return turns


func _room() -> SubViewport:
	room = SubViewport.new()
	room.size = Vector2i(PX, PX)
	room.own_world_3d = true
	room.transparent_bg = true
	room.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(room)
	return room


func _picture() -> Image:
	for i in WAIT:
		await RenderingServer.frame_post_draw
	return room.get_texture().get_image()


func _apart(a: Image, b: Image) -> Array:
	var colours := 0
	var outline := 0
	for y in PX:
		for x in PX:
			var one := a.get_pixel(x, y)
			var two := b.get_pixel(x, y)
			outline += int(absf(one.a - two.a) > 0.2)
			colours += int(maxf(maxf(absf(one.r * one.a - two.r * two.a), absf(one.g * one.a - two.g * two.a)), maxf(absf(one.b * one.a - two.b * two.a), absf(one.a - two.a))) > TELLS)
	return [colours / float(PX * PX), outline / float(PX * PX)]
