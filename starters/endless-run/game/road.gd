class_name GameRoad
extends RefCounted
## How he runs, and the pieces of which the way is glued (track.gd). Change it here, run `check rules`, play.

## He runs by himself. from: how many times HERO.run_speed at the beginning; at each post, every so many metres (a metre is a tile), a little more, never above `most`.
## rest: steps of plain ground between two pieces, so there is time to look also when he is fast. stumbles: steps he is slower after a box.
## heart: so many coins give one heart back.
const RUN: Dictionary = {"from": 0.78, "more": 0.045, "every": 100, "most": 1.32, "rest": 14, "stumbles": 30, "heart": 25}

## The dark comes behind him, as fast as he runs. far: px between them; whatever stops him brings it nearer. back: px a step that he gains again.
## Where it touches him it takes a heart. far 0: there is none.
const DARK: Dictionary = {"far": 230, "back": 0.6}

## How often things come: 1 as below, 0 never, 2 twice as often. With 0 of everything it is a walk.
const MANY: Dictionary = {"foes": 1.0, "boxes": 1.0, "spikes": 1.0, "holes": 1.0, "coins": 1.0}

## The way is glued of pieces by a die. Each begins and ends on plain ground, so any two fit; the air above is filled up. The first four are the school: every
## run begins with them, in this order. level: how hard; 0 may come at once, after each HARDER metres the next level comes along, and after a hard piece an easy one.
## # ground, - plank to jump through, ^ spikes, o coin, f foe, % a box: cut it, jump over it, or run through it and stumble, b here he learns to cut.
const HIGH: int = 20                   # rows of the way; the lowest two are the ground
const LONG: int = 120                  # tiles that are laid at a time
const HARDER: int = 150
const PIECES: Array[Dictionary] = [
	{"level": 0, "rows": [
		"......oooo........",
		".....o....o.......",
		"..................",
		"..................",
		"##################"]},
	{"level": 0, "rows": [
		"......b..........",
		".................",
		"..........%......",
		"..........%......",
		"#################"]},
	{"level": 0, "rows": [
		".......b.........",
		"...........f.....",
		"#################"]},
	{"level": 0, "rows": [
		".........oooo.........",
		"........o....o........",
		"......................",
		"......................",
		"......................",
		"#########....#########",
		"#########....#########"]},
	{"level": 0, "rows": [
		"..........oooo..........",
		"........................",
		".........------.........",
		"........................",
		"........................",
		"..........^^^^..........",
		"########################"]},
	{"level": 0, "rows": [
		".........oooo.........",
		"......................",
		"........######........",
		"........######........",
		"######################"]},
	{"level": 0, "rows": [
		".....oooooo.....",
		"################"]},
	{"level": 1, "rows": [
		".......%....%....%....",
		".......%....%....%....",
		".......%....%....%....",
		"######################"]},
	{"level": 1, "rows": [
		"......o........o......",
		"......................",
		"......................",
		".......^^....^^.......",
		"######################"]},
	{"level": 1, "rows": [
		".....f..............f......",
		"#########....##############",
		"#########....##############"]},
	{"level": 1, "rows": [
		"..........oooooooooooo........",
		"..............................",
		"........----------------......",
		"..............................",
		"..............................",
		"..............f.....f.........",
		"##############################"]},
	{"level": 1, "rows": [
		"................oooo..........",
		"..............................",
		"..............######..........",
		"..............######..........",
		"........############..........",
		"........############..........",
		"##############################"]},
	{"level": 1, "rows": [
		"......o......o......",
		"....................",
		"....................",
		"#####....##....#####",
		"#####....##....#####"]},
	{"level": 2, "rows": [
		"...........oooo...........",
		"..........................",
		"........------............",
		"................-----.....",
		"..........................",
		"..........................",
		"######................####",
		"######................####"]},
	{"level": 2, "rows": [
		"...............o............",
		"............................",
		"........%...................",
		"........%...................",
		"......f.%....^^^......f.....",
		"############################"]},
	{"level": 2, "rows": [
		"...........oooooo......................",
		"........o..#######..o..................",
		"...........#######.................f...",
		"########...#######...##################",
		"########...#######...##################"]},
	{"level": 2, "rows": [
		".........oooooo.........",
		"........o......o........",
		"........................",
		"........................",
		".........^^^^^^.........",
		"########################"]},
	{"level": 3, "rows": [
		".............oo.....oo.............",
		"...................................",
		"............----...----............",
		"...................................",
		".......%...........................",
		".......%...................f.......",
		"#########................##########",
		"#########................##########"]},
]
