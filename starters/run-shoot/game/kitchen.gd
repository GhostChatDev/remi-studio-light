class_name GameKitchen
extends RefCounted
## What makes this game run and shoot: what a shot does to the one who fires it, how it sounds, who else boils, and the big one at the end. Rooms, the
## hero, his gun and the kettle stand in data.gd. Lengths in px of the picture, times in steps (60 a second), speeds in px a step.

## Everything at once, as many times as below and in data.gd: power of his shots, rate: how fast they leave, kick: what a shot does to himself, sparks: how
## fast what they spit flies, boss: the health of the big one.
const TIMES: Dictionary = {"power": 1.0, "rate": 1.0, "kick": 1.0, "sparks": 1.0, "boss": 1.0}

## What a shot does to himself, px a step: kick pushes him back, big: the same for the big one, lift: so fast it throws him up when he shoots it down in the air.
## brake: a small one downwards only slows his fall to that. near: px before him in which the button is the blade.
const GUN: Dictionary = {"kick": 3.0, "big": 7.0, "lift": 11.0, "brake": 1.5, "near": 22}

## What he shoots with: a name in game/arms.json, and here how it shoots, times the numbers of HERO.gun in data.gd.
##   more: so many at once, across so many degrees. life: steps a shot flies. pierce: it goes through them.
static var ARM: String = "pistol"
const GUNS: Dictionary = {
	"pistol": {},
	"scatter": {"every": 3.2, "damage": 0.75, "speed": 0.95, "size": 0.9, "life": 17, "more": 5, "fan": 34.0, "max": 40, "knock": 2.6, "kick": 2.2},
	"rifle": {"every": 3.4, "damage": 3.6, "speed": 1.7, "size": 1.0, "max": 4, "pierce": true, "knock": 2.4, "kick": 1.7},
	"whirl": {"every": 0.5, "damage": 0.5, "speed": 1.05, "size": 0.75, "max": 12, "sway": 7.0, "knock": 0.6, "kick": 0.45},
}

## Steps in which nobody attacks when a game begins: one looks around first and finds the button.
const CALM: int = 130
## Half hearts that a fall into a gap costs.
const FALL: int = 2

## Everything that hurts, and nothing else: rim, body, heart, and how it glows on the wet roof. Not the gold of coins, not the light of any hero.
const DANGER: Dictionary = {"rim": Color("#2a0820"), "body": Color("#ff2e74"), "heart": Color("#ffffff"), "tail": Color("#b3206e")}

## How a shot sounds: lines of parts, as in kit/sound/snd_layers.gd.
const SOUND: Dictionary = {
	"gun": "push x1.5 | puff +1 x1.35 | crack_1 -2 x0.8", "gun_big": "crack_3 | body_3 | rush +2 | tail_3", "gun_full": "on_glass_1 -3 x1.3",
	"hiss": "puff -7 x1.7", "steam": "rush -4 x0.8 | puff", "boil": "grind -4 | warn -6", "clang": "on_metal_1 -5 x0.7",
}

## The others, each with its letter in ROOM: what is different from the kettle. look: its sheet in art/. hp and damage: times that of the kettle.
const FOES: Dictionary = {
	"y": {"look": "flyer", "kind": "flyer", "brain": "hover", "flies": true, "size": Vector2i(30, 34), "hp": 0.5, "damage": 1.0, "speed": 0.9, "sight": 300, "sight_y": 260, "rest": 74, "weight": 1.0, "colour": Color("#b8b0e0"),
		"pattern": {"type": "aimed", "warn": 30, "shots": 1, "active": 10, "recover": 24, "shot": {"speed": 3.4, "size": 12, "clip": "spark"}}},
	"r": {"look": "stove", "kind": "charger", "brain": "walk", "size": Vector2i(54, 52), "hp": 2.0, "damage": 2.0, "speed": 0.8, "sight": 300, "sight_y": 80, "rest": 44, "weight": 0.5, "poise": 6, "colour": Color("#a8605c"),
		"pattern": {"type": "charge", "warn": 38, "speed": 5.6, "steps": 74, "active": 21, "recover": 26, "dizzy": 100}},
}

## The big one at the end, at B in ROOM. hp: times that of the kettle. phases: from which part of its health on, what it does in this order, and how long it
## rests between. Every pattern: kit/action/act_pattern.gd. arena: tiles to its left and right in which one fights; he can not go out until it is over. warmth: half hearts
## that he gets back when a phase is over.
const BOSS: Dictionary = {
	"name": "THE OLD BOILER", "look": "boiler", "size": Vector2i(92, 132), "hp": 16.0, "damage": 2, "speed": 1.0, "stay": 190, "pull": 0.6, "fall_max": 14.0, "material": "metal", "colour": Color("#e88a4c"), "dead_steps": 120, "touch": false,
	"wakes": 11, "arena": [15, 9], "warmth": 2,
	"patterns": {
		"breath": {"type": "fan", "warn": 40, "count": 3, "spread": 56.0, "active": 21, "recover": 40, "clip": "projectile", "shot": {"speed": 3.6, "size": 14, "clip": "spark"}},
		"stomp": {"type": "wave", "warn": 44, "speed": 4.6, "sides": 2, "recover": 44, "shot": {"size": 24, "life": 120, "clip": "wave"}},
		"coals": {"type": "lob", "warn": 36, "count": 3, "spread": 96.0, "steps": 58, "recover": 36, "follow": false, "shot": {"size": 16, "pull": 0.36, "clip": "coal"}},
		"leap": {"type": "leap", "warn": 40, "steps": 42, "shock": 74, "recover": 46, "clip": "super_pose"},
		"rage": {"type": "spiral", "warn": 40, "arms": 3, "steps": 100, "every": 13, "turn": 23.0, "recover": 60, "clip": "super_pose", "shot": {"speed": 2.8, "size": 13, "clip": "spark"}},
	},
	"phases": [{"from": 1.0, "order": ["breath", "stomp"], "rest": 46}, {"from": 0.68, "order": ["coals", "leap", "breath"], "rest": 38}, {"from": 0.34, "order": ["rage", "leap", "stomp", "coals"], "rest": 30, "speed": 1.5}],
}


## His gun with TIMES in it.
static func gun(of: Dictionary) -> Dictionary:
	var out := of.duplicate(true)
	var kind: Dictionary = GUNS[ARM]
	if out.has("every") and not out.has("kind"):
		out.every = maxi(roundi(out.every * float(kind.get("every", 1.0))), 2)
		out.damage = maxi(roundi(out.damage * float(kind.get("damage", 1.0))), 1)
		out.speed = float(out.speed) * float(kind.get("speed", 1.0))
		out.size = maxi(roundi(out.size * float(kind.get("size", 1.0))), 4)
		out.knock = float(out.knock) * float(kind.get("knock", 1.0))
		out.max = int(kind.get("max", out.max))
		for word: String in ["life", "pierce"]:
			if kind.has(word):
				out[word] = kind[word]
	for shot: Dictionary in [out, out.get("charged", {})]:
		if shot.has("damage"):
			shot.damage = maxi(roundi(shot.damage * TIMES.power), 1)
			shot.size = roundi(shot.size * sqrt(TIMES.power))
			shot.knock = float(shot.knock) * sqrt(TIMES.power)
	if out.has("every"):
		out.every = maxi(roundi(out.every / float(TIMES.rate)), 2)
		out.max = maxi(roundi(out.max * TIMES.rate), 1)
	return out


## What one of them does, its sparks as fast as TIMES says.
static func pattern(of: Dictionary) -> Dictionary:
	var out := of.duplicate(true)
	if out.get("shot", {}).has("speed"):
		out.shot.speed = float(out.shot.speed) * TIMES.sparks
	return out


## How far a spark reaches from its middle in the picture, with its points (steam.gd).
static func spark(shot: Dictionary) -> float:
	return int(shot.get("size", 12)) * 0.5 + 3.0
