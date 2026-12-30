class_name GameRing
extends GameRoom
## The stage of the duel. In every step the buttons of both go into the rules (fight.gd over kit/fight, numbers in bout.gd); what happened there is shown,
## told to light and sound, and drawn: health, posture, rounds, signs.

## The ring of metal after a repel: layers of sound (kit/sound/snd_layers.gd), x is how high. In turns, so that a long exchange is a small tune.
const RINGS: Array[String] = ["on_metal_2 +1 x1.5 | on_metal_1 -4 x2.2 @3", "on_metal_2 +1 x1.68 | on_metal_1 -4 x2.0 @3", "on_metal_2 +1 x1.33 | on_metal_1 -4 x2.4 @3", "on_metal_2 +1 x2.0 | on_metal_1 -4 x1.8 @3"]
const FAR: float = 0.5                 ## the camera: part of the picture that lies left of the middle between the two

var sim: GameFight
var rival: GameRival
var mind: GameMind                     ## the head of the rival; null: `control_rival` presses for him
var control_rival: Callable = func() -> int: return 0
var figures: Array[GameFigure] = []
var counted: Dictionary = {}           ## what happened how often, "0 hit": of the hero, "1 hit": of the rival
var learned: Dictionary = {}           ## what the hero has done so far: his words and his moves
var waits: bool = false                ## the rival only stands there: somebody turns dials, or reads
var _shown_hp: Array[float] = [1.0, 1.0]
var _over_all := Node2D.new()          # signs and flares, before both of them
var _gold: Array[Node2D] = []          # behind whoever goes through: his shape, one px larger all round
var _ends := Node2D.new()              # a stone lantern where the stage ends, on both sides
var _stale: int = 0                    # buttons that were down before the fight went on: they count when they were let go once
var _zoom: float = 0.0                 # 1: as near as _close
var _close: float = 2.0
var _near: int = 0                     # steps that the picture stays close: a finish
var _flares: Array[Dictionary] = []    # where metal met metal: at, t, big
var _say: String = ""
var _say_left: int = 0
var _over: bool = false

static var level: int = 0              ## of the rival, 1 to 5. 0: as RIVAL in bout.gd says
static var number: int = 0             ## of the duel: the same number and the same buttons are the same duel. 0: a new one each time


func _init() -> void:
	super()
	var how := level if level > 0 else 1 if GameComfort.easy else GameBout.RIVAL      # easy: the rival who loses to anybody
	sim = GameBout.sim(number if number > 0 else randi() % 100000 + 1, how)
	mind = GameMind.new(how, sim.rng)
	rival = GameRival.enter()
	add_child(rival)
	add_child(rival.trail)
	move_child(rival, hero.get_index())
	foes.append(rival)
	add_child(_ends)
	move_child(_ends, rival.get_index())
	_ends.draw.connect(_draw_ends)
	_over_all.z_index = 30
	add_child(_over_all)
	_over_all.draw.connect(func() -> void: _draw_signs(_over_all))
	hero.feel.max_hp = sim.fighters[0].data.hp
	hero.hp = hero.feel.max_hp
	rival.hp = sim.fighters[1].data.hp
	var middle := map.area().size.x * 0.5
	var floor_y := map.spawn("P").y
	for who in 2:
		figures.append(GameFigure.new([hero, rival][who], sim.fighters[who], sim.fighters[1 - who], middle, floor_y))
		figures[who].sim = sim
		[hero, rival][who].figure = figures[who]
	for one: GameFigure in figures:
		var g := Node2D.new()
		g.material = ShaderMaterial.new()
		(g.material as ShaderMaterial).shader = preload("res://kit/feel/fx_flat.gdshader")
		(g.material as ShaderMaterial).set_shader_parameter("rows", 1.0)
		add_child(g)
		move_child(g, rival.get_index())
		g.draw.connect(_draw_gold.bind(g, one))
		_gold.append(g)


func _who() -> GameHero:
	return GameDuelist.new()


func _ready() -> void:
	super()
	hero.hurt.on = false
	rival.hurt.on = false
	for f in figures:
		f.follow()
	_look(true)


func reached() -> bool:
	goal = hero.position                   # the sparks of the end fly round him
	return sim.phase_id == FightSim.OVER and sim.winner == 0


func says_end(won: bool) -> String:
	return super(won) if won or sim.winner >= 0 else GameData.WORDS.draw


func _physics_process(delta: float) -> void:
	super(delta)
	if teaches and (ActStep.running() or sim.fighters.any(func(b: FightBody) -> bool: return b.pause > 0)):      # the time that stands still after a hit is a rule here
		_step()
	_look(false)
	_over_all.queue_redraw()
	for g in _gold:
		g.queue_redraw()
	for f in _flares:
		f.t += 1
	_flares = _flares.filter(func(f: Dictionary) -> bool: return f.t < (26 if f.get("line", false) else 9))
	if _zoom == 0.0 or _say != "K.O.":         # it waits until the picture is wide again
		_say_left = maxi(_say_left - 1, 0)
	for who in 2:
		var part := float(sim.fighters[who].hp) / sim.fighters[who].data.hp
		_shown_hp[who] = maxf(part, _shown_hp[who] - 0.006) if sim.fighters[who].taken == 0 or _shown_hp[who] < part else _shown_hp[who]


func _step() -> void:
	var held: int = hero.control.call()
	if hero._before == 0x3ff:              # just begun, or out of the menu: a button that is still down is no blow. main.gd says it so to every hero
		hero._before = 0
		_stale = held
	_stale &= held
	held &= ~_stale
	var other: int = 0 if waits else mind.think(sim, 1) if mind != null else GameBout.bits(control_rival.call())
	var before := sim.phase_id
	sim.step(GameBout.bits(held), other)
	for f in figures:
		f.follow()
	hero.hp = sim.fighters[0].hp
	rival.hp = sim.fighters[1].hp
	learned[figures[0].st] = true
	if sim.fighters[0].state == FightBody.State.ATTACK and sim.fighters[0].move().kind != FightMove.Kind.THROW:      # a throw counts when it has hold of somebody
		learned[sim.fighters[0].move().id] = true
	for e in sim.events:
		_happened(e)
	_scene()
	if sim.phase_id == FightSim.INTRO and sim.phase_t == 10:
		_call("ROUND %d" % sim.round, 60)
	elif before == FightSim.FIGHT and sim.phase_id == FightSim.KO:
		_call("DRAW" if sim.round_winner < 0 else "TIME" if sim.timer <= 0 else "K.O.", 60)
	if sim.phase_id == FightSim.OVER and sim.winner != 0 and not _over:
		_over = true
		hero.died.emit()


## The blows inside a finish: the world stands still at each, and after the last one it goes on slowly and without a sound.
func _scene() -> void:
	if sim.finish_by < 0:
		return
	var by := figures[sim.finish_by]
	var other := figures[1 - sim.finish_by]
	var scene: Dictionary = GameBout.SCENES[by.body.move().id]
	for i in scene.strikes.size():
		var strike: Array = scene.strikes[i]
		if by.body.t != strike[0]:
			continue
		var last: bool = i == scene.strikes.size() - 1
		var where := by.at(sim.finish_at - sim.finish_way * 120, strike[2])
		var push := Vector2(sim.finish_way, -0.25).normalized()
		ActStep.freeze(16 if last else 8)
		ActJuice.hit(where, strike[1], push)
		by.who.tell("hit", {"move": "finish", "weight": strike[1], "at": where, "push": push, "result": "hit", "other": other.who, "combo": i + 1})
		other.who.tell("hurt", {"weight": strike[1], "at": where, "push": push, "damage": 1})
		if last:
			if scene.get("line", -1) == strike[0]:           # the blade went right through: a line of light, long after him
				_flares.append({"at": where, "t": 0, "big": 4, "way": float(sim.finish_way), "line": true})
			ActStep.slow(56, 0.4)
			SndBand.halt(1.4)


func _happened(e: Dictionary) -> void:
	counted["%d %s" % [e.who, e.id]] = counted.get("%d %s" % [e.who, e.id], 0) + 1
	var by := figures[e.who]
	var other := figures[1 - e.who]
	var where := by.at(e.x, e.y)
	var way := Vector2(signf(other.who.position.x - by.who.position.x), 0.0)
	match e.id:
		"hit", "counter", "block" when sim.finish_by < 0:
			var hit: bool = e.id != "block"
			var push := (way + Vector2(0, -0.4 if e.level > 2 else -0.1)).normalized()
			ActStep.freeze(sim.rules.pause_steps[e.level] if hit else mini(sim.rules.pause_steps[e.level], 7))
			ActJuice.hit(where, e.level if hit else 1, push)
			by.who.tell("hit", {"move": e.move, "weight": e.level, "at": where, "push": push, "result": "hit" if hit else "block", "other": other.who, "combo": e.get("combo", 1)})
			if hit:
				other.who.tell("hurt", {"weight": e.level, "at": where, "push": push, "damage": 1})
				if e.who == 0:
					hero.connected_hit.emit(e.move, "hit")
				else:
					hero.was_hurt.emit(1)
			if e.get("edge", false):
				ActJuice.flash(0.16, GameData.COLOURS.light)
		"armor":                               # here `who` is the one who goes on: it springs off him, in gold
			ActStep.freeze(5)
			ActJuice.burst(where, 10, GameData.COLOURS.goal)
			_flares.append({"at": by.who.position + Vector2(0, -42), "t": 0, "big": 1, "way": way.x, "shell": true})
			SndLayers.play("hit", {"result": "block", "weight": 2}, where)
		"repel":
			learned["repel"] = learned.has("repel") or e.who == 1
			other.repels += 1
			where = Vector2((by.who.position.x + other.who.position.x) * 0.5, minf(where.y, other.who.position.y - 54.0))      # where the blades cross
			ActStep.freeze(e.stop)
			SndLayers.play("ring", {}, where, {"ring": RINGS[other.repels % RINGS.size()]})      # each repel rings a little higher or lower than the last one
			ActJuice.hit(where, 2 if e.level > 2 else 1, Vector2(-way.x, -0.6).normalized())
			_sparks(where, way.x, e.level)
			by.who.tell("hit", {"move": e.move, "weight": mini(e.level + 1, 4), "at": where, "push": way, "result": "parry", "other": other.who, "combo": 1})
			SndBand.note(other.repels, 2)
			if e.who == 0:                     # his own: said, seen, and a moment to answer in
				_call("DEFLECT!", 26)
				ActJuice.flash(0.16, GameData.COLOURS.light)
				ActStep.slow(12, 0.45)
			_flares.append({"at": where, "t": 0, "big": 2, "ring": true})
		"sway":
			learned["sway"] = learned.has("sway") or e.who == 0
			ActStep.slow(14, 0.5)
			SndLayers.play("dash", {}, where)
		"broken":                              # here `who` is the one it happened to
			_call("NOW!" if e.who == 1 else "BROKEN", 40)
			ActStep.freeze(GameBout.POSTURE.break_stop)
			ActJuice.flash(0.3, GameData.COLOURS.light)
			ActJuice.shake(0.5)
			_sparks(where, 0.0, 4)
			SndLayers.play("hit", {"result": "parry", "weight": 4}, where)
			SndBand.duck(-10.0, 60)
		"finish":
			learned["finish"] = learned.has("finish") or e.who == 0
			_near = 1000
		"throw":
			SndLayers.play("dash", {}, where)
		"tech":
			_call("BREAK", 30)
			ActJuice.hit(where, 1, Vector2.UP)
			SndLayers.play("hit", {"result": "block", "weight": 2}, where)
		"round":
			_call("FIGHT", 40)
			SndBox.play("select")
		"ko":                                  # here `who` is the one who fell
			if sim.finish_by < 0:
				ActStep.slow(66, 0.35)
			by.who.tell("die", {"at": by.who.middle(), "push": -way, "weight": 4})
			ActJuice.shake(0.7)


func _call(word: String, steps: int) -> void:
	_say = word
	_say_left = steps


## The ring of metal: light in a star, and drops of fire that fall.
func _sparks(where: Vector2, way: float, weight: int) -> void:
	ActJuice.burst(where, 6 + weight * 4, GameData.COLOURS.light)
	_flares.append({"at": where, "t": 0, "big": weight, "way": way})


## Both stay in the picture: it looks at the middle between them. In a finish it goes near: twice as large, whole pixels stay whole.
func _look(at_once: bool) -> void:
	var middle := (hero.position + rival.position) * 0.5
	var near: bool = _near > 0 and sim.finish_by >= 0 and sim.fighters[sim.finish_by].t >= GameBout.SCENES[sim.fighters[sim.finish_by].move().id].strikes[-1][0] - 1
	if sim.finish_by < 0:
		_near = 0
	_zoom = move_toward(_zoom, 1.0 if near else 0.0, 0.34 if near else 0.07)      # in with the blow, out slowly
	if near:
		_close = GameBout.SCENES[sim.fighters[sim.finish_by].move().id].get("near", 1.5)
	var part := lerpf(1.0, _close, smoothstep(0.0, 1.0, _zoom))
	if camera.zoom.x != part:
		camera.zoom = Vector2.ONE * part
		camera.size = Vector2i(Vector2(GameData.PICTURE) / part)
	camera.compose(Vector2(middle.x, map.spawn("P").y - lerpf(54.0, 47.0, _zoom)), Vector2(FAR, 0.5), 1)
	if at_once:
		camera.follow(hero)


## The buttons of GameData.HINTS over his head, each until he has done it. "when": only in that moment. A blow comes: guard. A red one: aside.
## The other one staggers: the finish.
func _teach() -> void:
	var foe := sim.fighters[1]
	var comes := foe.state == FightBody.State.ATTACK and foe.t < foe.move().startup
	var now := "finish" if sim.broken[1] > 0 else "red" if comes and sim.is_red(foe.move()) else "blow" if comes else ""
	var next := ""
	for letter: String in GameData.HINTS:
		var hint: Dictionary = GameData.HINTS[letter]
		if teaches and sim.phase_id == FightSim.FIGHT and not learned.has(hint.until) and hint.get("when", "") == now:
			next = letter
			break
	if next != _shown:
		_shown = next
		if next != "" and not _in_words():
			var away := "act_left" if hero.facing > 0 else "act_right"
			ActHint.over(hero, GameData.HINTS[next].press.map(func(b: String) -> String: return away if b == "away" else b), func() -> bool: return _shown != next, GameData.HINTS[next].get("wait", 0))


## The picture of a button (ActHint) knows only the four round ones: on a controller and for thumbs the guard is said in a word.
func _in_words() -> bool:
	return ActHint.pad and "act_special" in GameData.HINTS.get(_shown, {}).get("press", [])


## No flame here: the light is won in the ring.
func _draw_front(_c: Node2D) -> void:
	pass


## Signs and sparks before both: red over whoever winds up a blow that no guard stops, a closing ring round whoever staggers.
func _draw_signs(c: Node2D) -> void:
	if _in_words() and teaches:
		ActText.write(c, hero.position - Vector2(0, 88), "GUARD" if TchPad.on() else "LB: GUARD", GameData.COLOURS.goal if clock / 20 % 2 == 0 else GameData.COLOURS.ink, true)
	for who in 2:
		var b := sim.fighters[who]
		var at := figures[who].who.position
		if b.state == FightBody.State.ATTACK and b.t < b.move().startup and sim.is_red(b.move()):
			_red_sign(c, at + Vector2(figures[who].who.facing * 4.0, -88), b.t)
		if (sim.through(who) and not b.is_stunned() or b.state == FightBody.State.ATTACK and b.armor_left > 0) and sim.phase_id == FightSim.FIGHT:                 # he will strike through: gold climbs up him
			for i in 7:
				var up := fmod(clock * 1.6 + i * 11.0, 66.0)
				c.draw_rect(Rect2((at + Vector2(sin(i * 2.4 + clock * 0.06) * 17.0, -4.0 - up)).round(), Vector2(2, 3)), GameData.COLOURS.goal if i % 2 == 0 else GameData.COLOURS.light)
		if sim.broken[who] > 0:
			var r := 10.0 + 16.0 * sim.broken[who] / float(GameBout.POSTURE.stagger)
			var middle := (at + Vector2(0, -44)).round()
			for i in 24:
				var turn := Vector2.from_angle(i * TAU / 24.0) * r
				c.draw_rect(Rect2((middle + turn).round() - Vector2.ONE, Vector2(2, 2)), GameData.COLOURS.goal if (i + clock / 3) % 3 > 0 else GameData.COLOURS.ink)
	for f in _flares:
		if f.get("line", false):
			_line(c, f)
		elif f.get("ring", false):                       # it opens round the place where the blades met
			var wide: float = 8.0 + f.t * 4.2
			for i in 28:
				var at: Vector2 = f.at + Vector2.from_angle(i * TAU / 28.0) * wide * Vector2(1.0, 0.8)
				c.draw_rect(Rect2((at - Vector2.ONE).round(), Vector2(3, 3) if f.t < 5 else Vector2(2, 2)), GameData.COLOURS.ink if f.t < 3 else (GameData.COLOURS.light if i % 2 == 0 else GameData.COLOURS.goal))
		elif f.get("shell", false):
			var r: float = 26.0 + f.t * 1.5
			for i in range(-6, 7):                       # half a ring before him
				var at: Vector2 = f.at + Vector2.from_angle(i * 0.2 + (0.0 if f.way > 0.0 else PI)) * r
				c.draw_rect(Rect2((at - Vector2(2, 2)).round(), Vector2(4, 4) if f.t < 5 else Vector2(2, 2)), GameData.COLOURS.goal if absi(i) % 2 == 0 else GameData.COLOURS.light)
		else:
			_flare(c, f)


func _draw_gold(g: Node2D, f: GameFigure) -> void:
	var tone := f.glows()
	if tone == "":
		return
	var s: Dictionary = f.who.state()
	if not f.who.skin is SprSkin:
		return
	var art := (f.who.skin as SprSkin).sheet
	for off: Vector2 in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		art.draw(g, s.clip, s.phase, s.t, f.who.position + off, s.facing < 0, GameData.COLOURS.goal if tone == "gold" else Color(GameData.FEEL.blade[3] as String))


## A mark of its own shape as well as its own colour: a blade that points at you, and it grows.
func _red_sign(c: Node2D, at: Vector2, t: int) -> void:
	var big := 5.0 + 3.0 * minf(t / 6.0, 1.0) + float(t / 4 % 2)
	at = at.round()
	for one: Array in [[big + 2.0, GameData.COLOURS.line], [big, GameBout.RED], [big * 0.4, GameData.COLOURS.ink]]:
		var s: float = one[0]
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -s * 1.5), at + Vector2(s, 0), at + Vector2(0, s * 1.5), at + Vector2(-s, 0)]), one[1])


## Nine steps of light where blade met blade.
func _flare(c: Node2D, f: Dictionary) -> void:
	var t: float = f.t / 9.0
	var long: float = (16.0 + f.big * 8.0) * (1.0 - t * t)
	var at: Vector2 = f.at.round()
	for i in 8:
		var way := Vector2.from_angle(i * TAU / 8.0 + 0.3) * (long if i % 2 == 0 else long * 0.45)
		c.draw_line(at + way * t, at + way, GameData.COLOURS.light if i % 2 == 0 else GameData.COLOURS.goal, 2.0 if t < 0.5 else 1.0)
	if f.t < 3:
		c.draw_circle(at, 5.0 + f.big - f.t, GameData.COLOURS.ink, true, -1.0, false)


## The way of a blade that went through him: it opens in the middle and closes to both ends.
func _line(c: Node2D, f: Dictionary) -> void:
	var t: float = f.t / 26.0
	var at: Vector2 = f.at.round()
	for one: Array in [[7.0, Color(GameData.FEEL.blade[1] as String)], [4.0, Color(GameData.FEEL.blade[2] as String)], [2.0, GameData.COLOURS.ink]]:
		var high: float = one[0] * (1.0 - t)
		var long := 88.0 * (1.0 - t * t * 0.4)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-long, 5), at + Vector2(0, -high), at + Vector2(long, -5), at + Vector2(0, high)]), one[1])


## Nobody gets past these: the walls of the rules are where they stand.
func _draw_ends() -> void:
	for side: int in [-1, 1]:
		var x := roundf(map.area().size.x * 0.5 + side * (sim.rules.half_x * GameBout.PX + 26.0))
		var y := map.spawn("P").y
		for part: Array in [[-7, -5, 14, 5, 2], [-3, -26, 6, 21, 3], [-7, -30, 14, 4, 4], [-5, -40, 10, 10, 2], [-3, -38, 6, 6, -1], [-9, -44, 18, 4, 4], [-4, -48, 8, 4, 3]]:
			_ends.draw_rect(Rect2(x + part[0], y + part[1], part[2], part[3]), place.colour(part[4]) if part[4] >= 0 else GameData.COLOURS.goal)


# ---------------------------------------------------------------- health, bars, rounds

func shows_health(hud: GameHud) -> bool:
	if hud.game.mode == GameMain.Mode.PAUSE:           # the menu has the picture for itself
		return true
	if _zoom > 0.3:                                    # a finish has the picture for itself
		return true
	var col := GameData.COLOURS
	var picture := hud.get_viewport_rect().size
	var long := floorf(picture.x * 0.5 - 24.0)
	for who in 2:
		var b := sim.fighters[who]
		var way := -1.0 if who == 0 else 1.0                       # both bars empty towards the middle
		var from := picture.x * 0.5 + way * 16.0
		_bar(hud, from, 8.0, way, long, 9.0, 1.0, col.line)
		_bar(hud, from + way, 9.0, way, long - 2.0, 7.0, _shown_hp[who], col.ink)
		_bar(hud, from + way, 9.0, way, long - 2.0, 7.0, float(b.hp) / b.data.hp, col.health if who == 0 else Color(GameBout.RIVAL_LIGHT[2]))
		hud.draw_set_transform(Vector2.ZERO)
		for i in sim.rules.rounds_to_win:                          # the rounds he has won, under the far end of his bar
			var at := Vector2(from + way * (long - 6.0 - i * 12.0), 24.0)
			hud.draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), col.line)
			if i < sim.wins[who]:
				hud.draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), col.goal)
		# posture, the bar that decides: under the clock, from the middle outward. Light, then gold; nearly full it blinks and shakes
		var hurt := float(sim.posture[who]) / int(GameBout.POSTURE.most)
		var full := roundf(picture.x * 0.30)
		var start := Vector2(picture.x * 0.5 + way * 2.0, 28.0) + (Vector2(sin(clock * 2.1), cos(clock * 1.7)).round() if hurt > 0.85 else Vector2.ZERO)
		_bar(hud, start.x - way, start.y - 1.0, way, full + 2.0, 8.0, 1.0, Color(col.line, 0.6))
		_bar(hud, start.x, start.y, way, full, 6.0, hurt, (col.ink if clock / 4 % 2 == 0 else col.health) if hurt > 0.85 else col.goal if hurt > 0.55 else col.light)
	if sim.rules.round_steps > 0:                      # a plate, or the moon swallows the clock
		hud.draw_rect(Rect2(picture.x * 0.5 - 14.0, 5.0, 28.0, 18.0), col.line)
	hud._big(Vector2(picture.x * 0.5, 8), str(ceili(sim.timer / 60.0)) if sim.rules.round_steps > 0 else "", 2.0, col.ink)
	if _say_left > 0 and teaches and (_zoom == 0.0 or _say != "K.O."):
		var great := not _say in ["BREAK", "NOW!", "BROKEN"]         # the small ones only comment, the fight goes on below them
		var part := minf(_say_left / 8.0, 1.0)                     # the band closes at the end
		var high := roundf((17.0 if great else 18.0) * part)
		var y := picture.y - 8.5 if great else 48.0                 # below their feet, so that it covers nobody
		hud.draw_rect(Rect2(0, y - high * 0.5, picture.x, high), Color(col.line, 0.72))
		if part == 1.0:
			hud._big(Vector2(picture.x * 0.5, roundf(y - 8.0)), _say, 3.0 if great else 2.0, col.goal)
	return true


func _bar(hud: GameHud, from: float, y: float, way: float, long: float, high: float, part: float, colour: Color) -> void:
	var w := roundf(long * clampf(part, 0.0, 1.0))
	hud.draw_rect(Rect2(from if way > 0.0 else from - w, y, w, high), colour)
