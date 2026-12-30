class_name GameFoe
extends GameActor
## Somebody with a hammer: he sees the hero, comes, lifts it (then there is time to go), strikes, and has to rest. Numbers: GameData.FOE.

var state: String = "wait"
var _t: float = 0.0
var _home: Vector3
var _done: bool = false


func _ready() -> void:
	wear("res://art/foe.glb", 0.42, 1.7)
	hp = GameData.FOE.hp
	_home = position
	look = Vector3.LEFT
	add_to_group("foes")


func _physics_process(delta: float) -> void:
	var f := GameData.FOE
	_t += delta
	velocity.y -= 24.0 * delta
	var hero := GameMain.hero
	var way := (hero.global_position - global_position) * Vector3(1, 0, 1) if hero != null else Vector3.ZERO
	var there := hero != null and hero.hp > 0 and GameMain.playing and hero.state != "won"
	var goal := Vector3.ZERO
	match state:
		"wait":
			show_move("idle", 0.2)
			if there and way.length() < f.sees and absf(hero.global_position.y - global_position.y) < 2.5:
				state = "come"
				SndBox.play("warn", global_position)
		"come":
			turn_to(way, delta, 7.0)
			if not there or way.length() > f.sees * 1.5:
				state = "wait"
			elif way.length() < f.near:
				_go("lift")
				show_move("sword_3", 0.10, 0.0, true)
			else:
				goal = way.normalized() * f.speed
				if not _floor_ahead(goal):                    # he does not run into the water
					goal = Vector3.ZERO
				show_move("run" if goal != Vector3.ZERO else "idle", 0.15, 0.62)
		"lift":                                                # the sign: up with it, and a moment of nothing
			turn_to(way, delta, 3.0 if _t < f.warn * 0.6 else 0.0)
			moves.seek(lerpf(0.0, long("sword_3") * 0.24, minf(_t / f.warn * 1.6, 1.0)), true)
			if _t > f.warn:
				_go("strike")
				_done = false
				moves.speed_scale = 1.0
				SndLayers.play("swing", {"weight": 3}, global_position)
		"strike":
			if _t < 0.10:
				goal = look * 5.0
			if not _done and _t > 0.06 and _t < 0.24 and there and reaches(hero.global_position, f.far, f.wide):
				_done = true
				hero.hurt(f.damage, global_position, f.push)
			if _t > 0.30:
				_go("rest")
				GameBits.burst(self, global_position + look * 1.5, GameData.COLOURS.low, 10, 3.0)
				GameCamera.shake(0.08)
		"rest":
			if _t > f.rest:
				_go("come")
		"hurt":
			velocity.x = move_toward(velocity.x, 0.0, 26.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 26.0 * delta)
			if _t > f.stun and is_on_floor():
				_go("come")
		"dead":
			velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
			if _t > 1.3:
				GameBits.burst(self, global_position + Vector3(0, 0.4, 0), GameData.COLOURS.light, 16)
				for i in 2:
					var c := GameCoin.new()
					c.position = position + Vector3(0, 0.8, 0)
					c.flies = Vector3(i * 2.0 - 1.0, 4.0, 0.6)
					get_parent().add_child(c)
				queue_free()
	if not state in ["hurt", "dead"]:
		velocity.x = move_toward(velocity.x, goal.x, 40.0 * delta)
		velocity.z = move_toward(velocity.z, goal.z, 40.0 * delta)
	move_and_slide()
	if position.y < -3.0:
		queue_free()
	flash(delta)


func _go(to: String) -> void:
	state = to
	_t = 0.0


func _floor_ahead(way: Vector3) -> bool:
	var at := global_position + way.normalized() * 0.9
	var h := GameLand.height(floori(at.x / GameData.TILE), floori(at.z / GameData.TILE))
	return h > GameLand.DEEP and h <= global_position.y + 0.3


func hurt(damage: int, from: Vector3, push: float) -> void:
	if state == "dead":
		return
	hp -= damage
	_white = 0.25
	GameBits.burst(self, global_position + Vector3(0, 1.0, 0), Color("#fff2c0"), 8, -6.0, 0.08)
	velocity = ((global_position - from) * Vector3(1, 0, 1)).normalized() * push + Vector3(0, 2.0 if push < 5.0 else 5.0, 0)
	_go("hurt" if hp > 0 else "dead")
	if hp <= 0:
		remove_from_group("foes")
		SndBox.play("ko", global_position)
	show_move("hurt" if hp > 0 else "flung_down", 0.02, 1.0, true)
