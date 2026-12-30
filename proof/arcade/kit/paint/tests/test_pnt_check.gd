extends TestKit
## The checker says in plain words what is wrong, and says nothing when nothing is.

const CAST: String = "res://kit/paint/cast/"
const BAD_POSES: String = "pose low.wind\nlike stand\nfoot_r 0 -0.2 0 0 20\n\npose high\nlike stand\nhips 0 0.75 0\n\npose far.wind\nlike stand\n\npose far.hit\nlike stand\nboth 1\ngrip 0.9\n\npose far.end\nlike stand\n"


func run() -> void:
	for k in DirAccess.get_directories_at(CAST):
		var told := PntCheck.figure(PntFigure.open(CAST + k), {"back": Color("#5f7d80")})
		check(told.is_empty(), "%s: nothing is wrong %s" % [k, told])
	_says(PntCheck.figure(PntFigure.open("res://no/where")), "is not there", "a folder that is not there")
	var fig := PntFigure.open(CAST + "kesra")
	var told: Array[String] = []
	var book := PntPose.read(FileAccess.get_file_as_string("res://kit/paint/poses/hero.txt"), told)
	book = {"stand": book.stand, "stand_b": book.stand_b}
	PntPose.read(BAD_POSES, told, book)
	check(told.is_empty(), "the bad poses are read %s" % [told])
	var said := PntCheck.poses(fig, book)
	_says(said, "low.wind: foot_r is 0.20 under the floor", "a foot in the floor")
	_says(said, "high: foot_l should stand, but it hangs", "hips too high for the legs")
	_says(said, "far.hit: the far hand does not reach the shaft", "a hand off the shaft")
	said = PntCheck.blows(fig, book, ["gone"])
	_says(said, "gone: no contact picture", "a blow without a contact")
	_says(said, "low: no contact picture", "a wind-up without a contact")
	_says(said, "far: wind-up and contact look the same", "a blow nobody sees")
	_says(PntCheck.poses(fig, {"stand": book.stand}), "\"stand_b\" is missing", "a pose that is missing")
	# a bone that came loose
	var s := PntSolve.new(fig)
	s.pose(book.stand.p)
	check(PntCheck.joint(fig, s) == "", "no joint is open")
	s.spot[fig.id.head] += Vector3(0, 0.05, 0)
	check(PntCheck.joint(fig, s).begins_with("head"), "an open neck is found: %s" % PntCheck.joint(fig, s))
	# paint that is lost in the background, and paint that is too large
	var grey := PntFigure.new()
	grey.kind = "moth"
	grey.folder = "user://"
	var img := Image.create(2048, 2048, false, Image.FORMAT_RGBA8)
	img.fill(Color("#5f7d80"))
	grey.paint = ImageTexture.create_from_image(img)
	_says(PntCheck.outline(grey, Color("#64807f")), "weak outline: 100 %", "a figure in the colour of the wall")
	check(PntCheck.outline(grey, Color("#f0e0c0")).is_empty(), "before a bright wall it is seen")
	_says(PntCheck.size(grey), "too large: its paint is 2048 px wide", "too much paint")
	_portraits()


## A portrait shows the paint of today. The tool that makes them writes down of what they were made.
func _portraits() -> void:
	for k in DirAccess.get_directories_at(CAST):
		check(PntCheck.portraits(PntFigure.open(CAST + k)).is_empty(), "%s: his portraits are of his paint %s" % [k, PntCheck.portraits(PntFigure.open(CAST + k))])
	var fig := PntFigure.open(CAST + "kesra")
	DirAccess.make_dir_recursive_absolute("user://p/faces")
	for f in ["paint.webp", "figure.json"]:
		_put("user://p/" + f, "one")
	_put("user://p/faces/calm.webp", "a face")
	fig.folder = "user://p"
	if FileAccess.file_exists("user://p/faces/" + PntCheck.NOTE):
		DirAccess.remove_absolute("user://p/faces/" + PntCheck.NOTE)
	_says(PntCheck.portraits(fig), "nobody knows", "portraits without a note")
	_put("user://p/faces/" + PntCheck.NOTE, PntCheck.made_of("user://p"))
	check(PntCheck.portraits(fig).is_empty(), "freshly made: all right")
	_put("user://p/paint.webp", "two")
	_says(PntCheck.portraits(fig), "older than the paint", "new paint and old portraits")


func _put(file: String, text: String) -> void:
	FileAccess.open(file, FileAccess.WRITE).store_string(text)


func _says(told: Array[String], part: String, what: String) -> void:
	check(told.any(func(s: String) -> bool: return part in s), "%s: %s" % [what, told.filter(func(s: String) -> bool: return part in s) if told.any(func(s: String) -> bool: return part in s) else told])
