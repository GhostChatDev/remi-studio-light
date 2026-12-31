class_name GameData
extends RefCounted
## Every number and word of the game. Change here first.

const NAME: String = "{{name}}"
const HINT: String = "Gather the lights before dusk"
const START: String = "Enter, a button or a tap"
const WON: String = "All lights are home"
const LOST: String = "Night came"

const SIZE := Vector2i(12, 7)           # cells of the board
const LIGHTS: int = 5                   # to gather
const STONES: int = 9                   # cells nobody can enter
const STEPS: int = 60                   # until dusk
const REPEAT_S: float = 0.14            # s between two steps while a key is held
const GLIDE: float = 16.0               # how fast the picture follows the rules, parts of the way a second

const GROUND := Color("33564b")
const GROUND_2 := Color("2e4e45")
const NIGHT := Color("16202b")
const STONE := Color("6f7f86")
const LIGHT := Color("ffd977")
const HERO := Color("f3efe2")
const TEXT := Color("f3efe2")
