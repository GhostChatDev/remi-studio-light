extends RefCounted
## A very small book of rules for the kit's own tests, so that the kit never needs a game.

const BOOK: Dictionary = {
	"types": {
		"hot": {"strong": ["green"], "never": ["burn"]}, "green": {"strong": ["wet"], "never": []},
		"wet": {"strong": ["hot"], "never": []}},
	"moves": {
		"flail": {"type": "none", "kind": "body", "power": 40, "hit": 100, "breath": 1, "fx": [{"recoil": 25}]},
		"bump": {"type": "green", "kind": "body", "power": 40, "hit": 100, "breath": 30},
		"flare": {"type": "hot", "kind": "voice", "power": 60, "hit": 100, "breath": 20},
		"quick": {"type": "green", "kind": "body", "power": 30, "hit": 100, "breath": 30, "first": 1},
		"lull": {"type": "wet", "kind": "state", "power": 0, "hit": 100, "breath": 10, "fx": [{"status": "sleep"}]},
		"scorch": {"type": "hot", "kind": "state", "power": 0, "hit": 100, "breath": 10, "fx": [{"status": "burn"}]},
		"prick": {"type": "green", "kind": "state", "power": 0, "hit": 100, "breath": 10, "fx": [{"status": "thorn"}]},
		"freeze": {"type": "wet", "kind": "state", "power": 0, "hit": 100, "breath": 10, "fx": [{"status": "chill"}]},
		"brace": {"type": "green", "kind": "state", "power": 0, "hit": 100, "breath": 10, "fx": [{"stage": "guard", "by": 2, "to": "me"}]},
		"sip": {"type": "green", "kind": "voice", "power": 40, "hit": 100, "breath": 10, "fx": [{"drain": 50}]}},
	"items": {
		"tea": {"kind": "heal", "amount": 20, "price": 100}, "drop": {"kind": "cure", "price": 100},
		"bell": {"kind": "revive", "amount": 50, "price": 500}, "mint": {"kind": "breath", "amount": 10, "price": 200},
		"reed": {"kind": "reed", "percent": 100, "price": 100}, "fine": {"kind": "reed", "percent": 150, "price": 300}},
	"songs": {"slow": "restless", "bright": "gloomy", "low": "wary"},
	"creatures": {
		"cub": {"types": ["hot"], "base": [50, 50, 50, 50, 50, 50], "rate": 120, "exp": 60,
			"learn": [[1, "bump"], [2, "flare"], [6, "quick"], [7, "brace"], [8, "sip"]], "evolve": {"level": 10, "to": "bear"}},
		"bear": {"types": ["hot"], "base": [70, 70, 70, 70, 70, 60], "rate": 45, "exp": 140, "learn": [[1, "bump"], [10, "scorch"]]},
		"bud": {"types": ["green"], "base": [50, 50, 50, 50, 50, 40], "rate": 200, "exp": 60, "learn": [[1, "bump"], [3, "prick"]]},
		"eel": {"types": ["wet"], "base": [50, 50, 50, 50, 50, 70], "rate": 90, "exp": 60, "learn": [[1, "bump"], [1, "lull"], [1, "freeze"]]}}}


static func book() -> MonData:
	return MonData.from_dict(BOOK.duplicate(true))
