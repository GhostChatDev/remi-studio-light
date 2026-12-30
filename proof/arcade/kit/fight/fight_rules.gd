class_name FightRules
extends RefCounted
## What differs between kinds of fighting games, all as whole numbers: mm, mm per step, steps (60 a second), percent.
## arena_3d(): side steps, limb buttons, strings, long juggles, walls. classic_2d(): motions, jumps, cancels, supers.

var kind: String = "arena_3d"
var depth: bool = true               # side steps and moves across the line between the fighters
var neutral_guard: bool = true       # standing still blocks too
var crouch_blocks_mid: bool = false  # in 2D a croucher blocks all but overheads

# rounds
var rounds_to_win: int = 3
var round_steps: int = 60 * 60       # 0 = no clock (training)
var intro_steps: int = 90
var ko_steps: int = 150
var start_gap: int = 2000

# place
var half_x: int = 5000               # walls, from the middle of the arena
var half_z: int = 5000
var max_gap: int = 0                 # the camera of a 2D game keeps both on the picture; 0 = no limit
var push_radius: int = 330           # two bodies never stand closer than twice this
var hurt_radius: int = 240

# reading buttons
var buffer: int = 8                  # a press this many steps too early still counts
var tap_steps: int = 6               # up held longer than this is a jump, shorter a side step
var cancel_steps: int = 12           # after contact, how long a move may be cancelled

# hits
var pause_steps: PackedInt32Array = [0, 8, 10, 12, 16]   # hit pause by weight 1..4: the duel row of the one freeze table (36 §3)
var counter_damage: int = 120        # percent
var counter_stun: int = 6            # steps more
var scale: PackedInt32Array = [100, 100, 85, 70, 60, 50, 42, 36, 30, 25, 20]   # damage percent by hit number
var stun_decay_after: int = 4        # from this hit on, each hit stuns one step less
var combo_cap: int = 12              # the hit with this number always knocks down for good
var juggle_limit: int = 8            # points a body in the air can take; then it falls and cannot be hit
var juggle_gravity: int = 4          # mm per step per step
var juggle_grow: int = 3             # one more gravity for every so many hits
var juggle_fade: int = 40            # above 300 mm a hit lifts one mm per step less for every so many mm: nobody is carried into the sky
var bounce_vy: int = 88
var wall_splat: bool = true
var splat_speed: int = 25
var splat_steps: int = 42
var crumple_steps: int = 52
var chip_special: int = 0            # percent through a guard

# meter, comeback, lantern
var meter_max: int = 1000
var low_health: int = 25             # percent of health where the last stand begins
var low_health_damage: int = 110     # percent; modest on purpose
var glow_steps: int = 600            # the lantern burns ten seconds, once a round
var glow_chip: int = 20              # percent of damage that goes through a guard while it burns
var marks_max: int = 3

# getting around
var dash_steps: int = 18
var backdash_steps: int = 24
var side_steps: int = 22
var side_moving: int = 14
var side_speed: int = 52
var side_attack_from: int = 8        # a side step may be broken off by an attack from here
var side_guard_from: int = 13
var walk_side_speed: int = 34
var prejump_steps: int = 4
var land_steps: int = 5
var jump_vy: int = 110
var hop_vy: int = 110
var gravity: int = 7
var air_push_height: int = 900       # above this a fighter passes over the other

# lying down
var down_min: int = 14
var down_max: int = 60
var getup_steps: int = 24
var quick_steps: int = 18            # quick rise, by a button at the moment of landing
var roll_steps: int = 26
var tech_steps: int = 20


static func arena_3d() -> FightRules:
	return FightRules.new()


static func classic_2d() -> FightRules:
	var r := FightRules.new()
	r.kind = "classic_2d"
	r.depth = false
	r.neutral_guard = false
	r.crouch_blocks_mid = true
	r.rounds_to_win = 2
	r.round_steps = 60 * 80
	r.half_x = 4200
	r.half_z = 0
	r.max_gap = 3400
	r.push_radius = 260
	r.hurt_radius = 260
	r.start_gap = 1800
	r.buffer = 5
	r.pause_steps = [0, 7, 9, 12, 16]
	r.counter_stun = 3
	r.scale = [100, 90, 80, 70, 60, 50, 40, 30, 25, 20]
	r.stun_decay_after = 3
	r.combo_cap = 10
	r.juggle_limit = 3
	r.juggle_gravity = 7
	r.juggle_grow = 1
	r.wall_splat = false
	r.chip_special = 10
	r.meter_max = 2000
	r.dash_steps = 18
	r.backdash_steps = 22
	r.jump_vy = 152
	r.hop_vy = 104
	r.gravity = 8
	r.land_steps = 3
	r.air_push_height = 1000
	r.down_min = 10
	r.down_max = 24
	r.getup_steps = 22
	r.quick_steps = 16
	return r


static func of_kind(name: String) -> FightRules:
	return classic_2d() if name == "classic_2d" else arena_3d()
