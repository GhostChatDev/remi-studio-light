extends TestKit
## Every shader of the shelf can be read by Godot, thanks its maker in its first line, and its ready material fits it. How it looks is for eyes: demo/.

const MINE: Array[String] = ["hint_screen_texture", "hint_depth_texture"]


func run() -> void:
	var seen := 0
	for item: Dictionary in ShfTables.read()["items"]:
		if item.kind == "shader":
			seen += 1
			_shader(item.name)
	check(seen >= 5, "%d shaders" % seen)


func _shader(item: String) -> void:
	var folder := ShfTables.ITEMS + item + "/"
	var shader: Shader = load(folder + item + ".gdshader")
	var text := shader.code
	var top := text.get_slice("\n", 0) + text.get_slice("\n", 1)
	check("GDQuest" in top and "MIT License, Copyright" in top and "Changed by the studio" in top, "%s names its maker, its licence and what was changed" % item)
	var known: Array = shader.get_shader_uniform_list().map(func(one: Dictionary) -> String: return one.name)
	check(not known.is_empty(), "%s can be read" % item)
	var look: ShaderMaterial = load(folder + item + ".tres")
	check(look.shader == shader, "%s has a ready material" % item)
	var wrong: Array[String] = []
	for line in FileAccess.get_file_as_string(folder + item + ".tres").split("\n"):
		if line.begins_with("shader_parameter/") and not line.trim_prefix("shader_parameter/").get_slice(" ", 0) in known:
			wrong.append("sets %s, which is not there" % line)
	for line in text.split("\n"):
		if line.begins_with("uniform sampler2D") and not MINE.any(func(word: String) -> bool: return word in line) and not "hint_default" in line:
			var name := line.get_slice(" ", 2).trim_suffix(";")
			if not look.get_shader_parameter(name) is Texture2D:
				wrong.append("%s has no picture" % name)
	check(wrong.is_empty(), "and the material fits it: %s" % [wrong])
