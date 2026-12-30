extends SceneTree
## The second program of test_pic_drawn.gd, with a screen: draws a painted hero in some steps and measures the pictures. Prints one line for each.

const SIZE: Vector2i = Vector2i(720, 560)
const FEET: Vector2 = Vector2(360, 460)
const RIM: Color = Color(1, 0, 1)

var paper: SubViewport
var doll: PicDoll


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	paper = SubViewport.new()
	paper.size = SIZE
	paper.transparent_bg = true
	paper.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(paper)
	for facing: int in [1, -1]:
		for shot: Array in [["sword_1", 1], ["run", 6], ["idle", 0]]:
			doll = PicDoll.make(PicPack.open(OS.get_cmdline_user_args()[0]), 300.0)
			doll.position = FEET
			paper.add_child(doll)
			var move := DrwMoves.move(shot[0])
			for i in int(shot[1]) + 1:
				await physics_frame
				var at := move.place(i)
				doll.show_state({"clip": shot[0], "phase": at[0], "t": at[1], "facing": facing})
			await _measure("%s %d, side %d" % [shot[0], shot[1], facing], facing)
			doll.free()
	quit()


func _measure(what: String, facing: int) -> void:
	doll.light(Color.WHITE)
	var plain := await _shot()
	doll.light(Color.WHITE, RIM, Vector2(1, 0), 5.0)
	var lit := await _shot()
	# The same step painted without a screen, by the code that bakes: both must show the same hero.
	var raster := PicRaster.new(PicRaster.Book.new(doll.shape, 2), SIZE.x, SIZE.y, FEET)
	raster.draw(doll._layers)
	var baked := raster.painted()
	if facing < 0:
		baked.flip_x()
	var both := 0
	var one := 0
	var off := 0.0
	var ends := [0, 0]
	var colours := {}
	for y in SIZE.y:
		var row := Vector2i(SIZE.x, -1)
		for x in SIZE.x:
			var a := plain.get_pixel(x, y)
			var b := baked.get_pixel(x, y)
			var there := int(a.a > 0.5) + int(b.a > 0.5)
			one += int(there > 0)
			if there == 2:
				both += 1
				off += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
			if a.a > 0.5:
				row = Vector2i(mini(row.x, x), maxi(row.y, x))
				var c := lit.get_pixel(x, y)
				colours[Vector3i((Vector3(c.r, c.g, c.b) * 15.0).round())] = true
		if row.y > 0:
			for i in range(1, 5):
				ends[0] += int(lit.get_pixel(maxi(row.x - i, 0), y).a > 0.5)
				ends[1] += int(lit.get_pixel(mini(row.y + i, SIZE.x - 1), y).a > 0.5)
	var fist: bool = doll._layers.any(func(l: PicShape.Layer) -> bool: return l.mesh == doll.shape.fist)
	print("SHOT ", JSON.stringify({"what": what, "same": float(both) / maxi(one, 1), "off": off / maxi(both, 1), "colours": colours.size(), "left": ends[0], "right": ends[1], "fist": fist}))


func _shot() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	return paper.get_texture().get_image()
