class_name GameComfort
extends CanvasLayer
## Kinder play, both switched in the menu. `easy`: the hero takes half of every harm. colours(): the whole picture is shifted for eyes that
## mix up red and green, or blue and yellow, so that what differed only in those differs in something they see.

const COLOURS: Array[String] = ["OFF", "RED-GREEN", "BLUE-YELLOW"]
const SHADER: String = """
shader_type canvas_item;
uniform sampler2D seen : hint_screen_texture, filter_nearest;
uniform int kind = 1;
void fragment() {
	vec3 c = texture(seen, SCREEN_UV).rgb;
	vec3 lost;      // what such an eye does not get: the picture minus what it sees of it (Machado and others, 2009)
	if (kind == 1) {
		lost = c - vec3(dot(vec3(0.367, 0.861, -0.228), c), dot(vec3(0.280, 0.673, 0.047), c), dot(vec3(-0.012, 0.043, 0.969), c));
		c += vec3(0.0, lost.r * 0.7 + lost.g, lost.r * 0.7 + lost.b);
	} else {
		lost = c - vec3(dot(vec3(1.256, -0.077, -0.179), c), dot(vec3(-0.078, 0.931, 0.148), c), dot(vec3(0.005, 0.691, 0.304), c));
		c += vec3(lost.r + lost.b * 0.7, lost.g + lost.b * 0.7, 0.0);
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""

static var easy: bool = false
static var _owed: int = 0

var over := ColorRect.new()


## The harm the hero really takes: all of it, or with `easy` every second point.
static func soft(damage: int) -> int:
	if not easy:
		return damage
	_owed += damage
	var take := _owed / 2
	_owed -= take * 2
	return take


func _init() -> void:
	layer = 120                                    # over everything, the menus too
	visible = false
	over.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = SHADER
	over.material = paint
	add_child(over)


func colours(kind: int) -> void:
	visible = kind > 0
	(over.material as ShaderMaterial).set_shader_parameter("kind", kind)
