class_name GameData
extends RefCounted
## Every number, the land, who stands where, the words and the camera. Metres, seconds, degrees. What a number does to the game: GUIDE.md.

const HERO: Dictionary = {"hp": 100.0, "speed": 4.0, "sneak": 1.9, "wide": 0.35, "shots": 6, "reload": 1.2, "every": 0.34, "hurts": 25.0, "far": 13.0, "shot": 24.0, "spread": 1.5, "spread_run": 5.0,
	"flasks": 3, "throw": 7.0, "bright": 2.8, "stun": 3.2, "strike": 1.2, "hears_run": 4.0, "hears_shot": 11.0, "bread": 45.0, "safe": 0.10}
const KINDS: Dictionary = {              # sees: metres, cone: degrees, wind: seconds that he shows what comes, rest: between two attacks
	"skink": {"hp": 75.0, "wide": 0.35, "walk": 1.4, "run": 3.0, "sees": 9.0, "cone": 75.0, "near": 7.5, "wind": 0.50, "rest": 1.0, "many": 3, "gap": 0.13, "hurts": 11.0, "spread": 6.0, "shot": 13.0},
	"nipper": {"hp": 55.0, "wide": 0.40, "walk": 1.6, "run": 5.0, "sees": 8.0, "cone": 95.0, "near": 1.1, "wind": 0.38, "rest": 0.8, "many": 0, "gap": 0.0, "hurts": 18.0, "spread": 0.0, "shot": 0.0},
	"boiler": {"hp": 260.0, "wide": 0.65, "walk": 1.0, "run": 1.7, "sees": 9.5, "cone": 65.0, "near": 6.0, "wind": 0.85, "rest": 1.9, "many": 7, "gap": 0.0, "hurts": 9.0, "spread": 24.0, "shot": 12.0}}
const NOTICE: Array = [0.35, 1.25]       # seconds until he is sure: right before him, at the end of his sight
const SNEAKS: float = 0.55               # sneaking is seen so much slower
const SEARCH: float = 6.0                # seconds that he looks round where he heard or saw something
const LOSES: float = 5.0                 # seconds without sight until he gives up
const CALLS: float = 8.0                 # so far his shout reaches
const AT_ONCE: int = 3                   # so many may attack at the same time
const BLAST: Dictionary = {"wide": 2.6, "hurts": 90.0, "hero": 35.0}
const SURPRISE: float = 2.0              # a shot at somebody who knows nothing hurts so much more
const PAR: float = 120.0                 # seconds for the third star

## # rock, o crate, s sacks, B barrel that blows up, H house, T tank, P pump, S ship, . sand. Low things (o s B) hide who sneaks and stop shots that come low.
const MAP: PackedStringArray = [
	"################################",
	"################################",
	"####......##HHHHHH##.....#######",
	"###.........HHHHHH........######",
	"###.........HHHHHH...oo....#####",
	"###..TT.....HHHHHH...o......####",
	"###..TT.....................####",
	"###.........................####",
	"###....oo.......P.....B.....####",
	"###....o.....................###",
	"###..............o...........###",
	"###...s.....oo...o.....s.....###",
	"####..s................s....####",
	"####........................####",
	"#####.....B......ooo.......#####",
	"######....................######",
	"#######......#######......######",
	"#######.....#########.....######",
	"######......#########....#######",
	"#####.....o.########.....#######",
	"#####.......#######......#######",
	"####....ss...#####....o..#######",
	"####..........####.......#######",
	"####...........##........#######",
	"#####...o..........B.....#######",
	"#####...o.......s.........######",
	"######..........s....oo...######",
	"######......B.............######",
	"#######...oo.........o....######",
	"########.............o...#######",
	"########......s.........########",
	"#######.......s........#########",
	"######.......ooo.......#########",
	"######...o.......oo...##########",
	"#######..o............##########",
	"########.............###########",
	"#########....SSSS....###########",
	"#########....SSSS....###########",
	"##########...SSSS...############",
	"##########...SSSS...############",
	"################################",
	"################################"]
const START := Vector2(15.0, 34.2)
const HOME := Vector2(15.0, 35.0)
const CORE := Vector2(16.5, 9.6)
const MEDS: Array = [Vector2(6.0, 23.5), Vector2(24.5, 6.8)]
const CREW: Array = [                    # kind, where, the way he walks (one place: he stands and looks round)
	["skink", [Vector2(19.5, 29.5), Vector2(9.0, 26.5)]], ["skink", [Vector2(12.0, 24.2), Vector2(22.5, 23.5)]], ["nipper", [Vector2(7.0, 20.5), Vector2(9.5, 17.2)]],
	["skink", [Vector2(23.0, 19.5), Vector2(23.5, 24.0)]], ["nipper", [Vector2(15.5, 25.8)]], ["skink", [Vector2(8.5, 13.2), Vector2(14.0, 13.0)]], ["skink", [Vector2(20.5, 12.6), Vector2(26.0, 9.0)]],
	["boiler", [Vector2(13.5, 9.0), Vector2(20.0, 9.0)]], ["nipper", [Vector2(9.5, 7.5)]], ["nipper", [Vector2(23.0, 7.0)]],
	["skink", [Vector2(10.5, 27.5), Vector2(10.5, 22.0)]], ["nipper", [Vector2(20.0, 27.8)]], ["skink", [Vector2(17.5, 15.5), Vector2(22.0, 16.5)]], ["skink", [Vector2(11.0, 6.0), Vector2(10.5, 10.5)]]]
const LATE: Array = [["skink", Vector2(6.0, 19.0)], ["skink", Vector2(23.0, 20.0)], ["nipper", Vector2(9.0, 25.0)], ["nipper", Vector2(20.0, 25.0)]]      # they come when the core is gone
const PROPS: Array = [                   # looks only, nobody bumps into them: what, x, y, how it is turned
	["lamp", 11.4, 9.0, 0.0], ["lamp", 21.3, 8.2, PI], ["lamp", 7.2, 21.6, 0.2], ["lamp", 22.7, 21.4, 3.0], ["cactus", 5.7, 11.2, 0.5], ["cactus", 24.6, 13.8, 2.0], ["cactus", 9.6, 28.2, 1.0],
	["cactus", 24.4, 27.6, 0.2], ["cactus", 13.2, 33.6, 2.8], ["skull", 12.4, 21.4, 0.6], ["skull", 20.6, 32.6, 2.6], ["skull", 26.5, 10.3, 4.0]]
const FIRE := Vector2(15.4, 24.4)
const HOUSE := Vector2(15.0, 3.9)
const TANK := Vector2(6.0, 6.0)
const SHIP := Vector2(15.0, 38.2)
const CAMERA: Dictionary = {"high": 16.6, "back": 10.4, "wide": 32.0, "ahead": 2.2, "left": 10.0, "right": 22.0, "top": 6.0, "bottom": 36.0}      # ahead: how far it looks where he aims
const AIM_HELP: float = 9.0              # degrees that a thumb is helped: a thumb is no mouse
const WORDS: Dictionary = {
	"goal": "Get the water core from the pump house", "back": "Got it! Back to the ship", "won": "Water for everybody!", "lost": "The ranger is down",
	"stars": ["Home with the core", "Nobody raised the alarm", "Under two minutes"], "again": "Tap to play again", "begin": "Tap to begin", "pause": "Pause", "go_on": "Tap to go on",
	"thumbs": ["Left thumb: walk", "Right thumb: aim. Pull it far: shoot", "Sneak: they see you late, and you strike from behind", "Hide behind crates and sacks"],
	"keys": ["WASD: walk     Mouse: aim and shoot", "Shift: sneak, and strike from behind", "G: flash     R: load     Esc: pause", "Hide behind crates and sacks"],
	"sneak": "sneak", "flask": "flash", "load": "load"}
