class_name PntPen
extends RefCounted
## Writes numbers of a pose back into a text of poses, and leaves everything else in it as it is, remarks too.
##   var text := PntPen.change(FileAccess.get_file_as_string("res://art/kesra/poses.txt"), "ferry.hit", {"lean": [48.0], "hand_r": [0.2, -0.1, 0.2], "face": "shout"})
## Is the pose not in this text, it gets a block at the end:  pose ferry.hit / like ferry.hit / ...  It begins with what the kit knows and changes only what is said.


static func change(text: String, pose: String, words: Dictionary) -> String:
	if words.is_empty():
		return text
	var lines := Array(text.split("\n"))
	var begin := -1
	var end := lines.size()
	for i in lines.size():
		var bits := _bits(lines[i])
		if bits.size() > 1 and bits[0] == "pose":
			if begin >= 0:
				end = i
				break
			if bits[1] == pose:
				begin = i
	if begin < 0:
		while not lines.is_empty() and (lines[-1] as String).strip_edges() == "":
			lines.pop_back()
		if not lines.is_empty():
			lines.append("")
		begin = lines.size()
		lines.append_array(["pose " + pose, "like " + pose, ""])
		end = lines.size()
	else:                                          # remarks and empty lines before the next pose belong to that one
		while end > begin + 1 and _bits(lines[end - 1]).is_empty():
			end -= 1
	for word: String in words:
		var found := -1
		for i in range(begin + 1, end):
			var bits := _bits(lines[i])
			if not bits.is_empty() and bits[0] == word:
				found = i                            # the last one counts, as when it is read
		var line := "%s %s" % [word, said(words[word])]
		if found >= 0:
			var remark := (lines[found] as String).find("//")
			lines[found] = line + ("      " + (lines[found] as String).substr(remark) if remark >= 0 else "")
		else:
			while end > begin + 1 and _bits(lines[end - 1]).is_empty():
				end -= 1
			lines.insert(end, line)
			end += 1
	return "\n".join(lines).strip_edges(false, true) + "\n"


## [0.10, -0.2] -> "0.1 -0.2"
static func said(v: Variant) -> String:
	if v is Array or v is PackedFloat32Array:
		var out: Array[String] = []
		for n: float in v:
			out.append(short(n))
		return " ".join(out)
	return short(v) if v is float else str(v)


## Three places behind the point at most, no useless noughts.
static func short(n: float) -> String:
	var s := "%.3f" % n
	s = s.rstrip("0").rstrip(".")
	return "0" if s in ["-0", ""] else s


static func _bits(line: String) -> PackedStringArray:
	return line.get_slice("//", 0).strip_edges().replace("\t", " ").split(" ", false)
