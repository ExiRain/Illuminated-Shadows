class_name Vaelor
extends CharacterBody2D

enum State { GROUND, WINDUP, AIR, PLUNGE, EVADE, ATTACK, CONSUME, HIT, DEAD }

@export var stats: PlayerStats
@export var combo: Array[Move]
@export var plunge: Move
@export var fear: Move

var health: int
var state: State = State.GROUND
var state_time: float = 0.0
var air_time: float = 0.0
var evade_wait: float = 0.0
var fear_wait: float = 0.0
var invulnerable: float = 0.0
var presses: Dictionary[StringName, float] = {}
var drain_held: bool = false
var meal: Soul

@onready var visual: CharacterVisual = $Visual
@onready var face: Marker2D = $Visual/Face
@onready var hitbox: Hitbox = $Visual/Hitbox
@onready var animation_player: AnimationPlayer = $Visual/AnimationPlayer


func _ready() -> void:
	health = stats.max_health


func _physics_process(delta: float) -> void:
	state_time += delta
	air_time = 0.0 if is_on_floor() else air_time + delta
	evade_wait = maxf(evade_wait - delta, 0.0)
	fear_wait = maxf(fear_wait - delta, 0.0)
	invulnerable = maxf(invulnerable - delta, 0.0)
	_read_presses(delta)
	var direction: float = 0.0
	if state in [State.GROUND, State.WINDUP, State.AIR, State.PLUNGE]:
		direction = _get_direction()
		visual.face(direction)
	match state:
		State.GROUND:
			_process_ground(direction)
		State.WINDUP:
			if state_time >= stats.jump_windup:
				velocity.y = -stats.jump_speed
				_enter(State.AIR)
		State.AIR, State.PLUNGE:
			_process_air()
		State.EVADE:
			if state_time >= stats.evade_time:
				evade_wait = stats.evade_cooldown
				_enter(State.GROUND)
		State.ATTACK:
			_process_attack()
		State.CONSUME:
			_process_consume(delta)
	if state != State.EVADE:
		var speed: float = stats.walk_speed if is_on_floor() else stats.air_speed
		velocity.x = move_toward(velocity.x, direction * speed, stats.friction * delta)
	velocity += get_gravity() * stats.gravity_scale * delta
	move_and_slide()


func _process_ground(direction: float) -> void:
	if air_time > stats.coyote_time:
		_enter(State.AIR)
	elif presses[&"jump"]:
		_enter(State.WINDUP)
		visual.restart(&"leap-start", animation_player.get_animation(&"leap-start").length - stats.jump_windup)
	elif presses[&"evade"] and not evade_wait:
		_enter(State.EVADE)
		velocity.x = visual.scale.x * stats.evade_speed
		visual.restart(&"dash")
	elif presses[&"fear"] and not fear_wait:
		fear_wait = stats.fear_cooldown
		_attack(fear)
	elif drain_held:
		_enter(State.CONSUME)
		_turn_to_soul()
		visual.restart(&"consume-start")
	elif presses[&"attack"]:
		_attack(combo[0])
	elif animation_player.current_animation in ["idle", "walk", ""]:
		if direction:
			visual.play(&"walk", stats.walk_speed / stats.walk_drawn_speed)
		else:
			visual.play(&"idle")


func _process_air() -> void:
	if not Input.is_action_pressed(&"jump"):
		velocity.y = maxf(velocity.y, -stats.jump_cut_speed)
	if state == State.PLUNGE:
		if is_on_floor():
			_attack(plunge)
	elif is_on_floor():
		_enter(State.GROUND)
		visual.restart(&"leap-land")
	elif presses[&"attack"]:
		_enter(State.PLUNGE)
		visual.restart(plunge.animation, 0.0, plunge.start_time)
	elif velocity.y < -stats.apex_speed:
		visual.play(&"leap-rise")
	elif velocity.y < stats.apex_speed:
		visual.play(&"leap-top")
	else:
		visual.play(&"leap-fall")


func _process_attack() -> void:
	var next: int = combo.find(hitbox.move) + 1
	var ready_for_next: bool = animation_player.current_animation_position >= hitbox.move.chain_time
	if presses[&"attack"] and ready_for_next and next < combo.size() and is_on_floor():
		_attack(combo[next])


func _process_consume(delta: float) -> void:
	match animation_player.current_animation:
		"consume-start":
			animation_player.speed_scale = 1.0 if drain_held else -1.0
		"consume-wait" when drain_held:
			_drain(delta)
		"consume-wait":
			visual.restart(&"consume-end")
		"":
			_enter(State.GROUND)


func _drain(delta: float) -> void:
	if not is_instance_valid(meal) or not meal.is_in_group(&"souls"):
		_turn_to_soul()
	if meal:
		health = mini(health + meal.drain(visual, face.global_position, delta), stats.max_health)


func _turn_to_soul() -> void:
	var reach: float = stats.consume_reach
	meal = null
	for soul: Soul in get_tree().get_nodes_in_group(&"souls"):
		var distance: float = global_position.distance_to(soul.global_position)
		if distance <= reach:
			meal = soul
			reach = distance
	if meal:
		visual.face(meal.global_position.x - global_position.x)


func _get_direction() -> float:
	return signf(Input.get_axis(&"move_left", &"move_right"))


func _read_presses(delta: float) -> void:
	for action: StringName in stats.press_memory:
		presses[action] = maxf(presses.get(action, 0.0) - delta, 0.0)
		if Input.is_action_just_pressed(action):
			presses[action] = stats.press_memory[action]
	drain_held = Input.is_action_pressed(&"drain") and (drain_held or Input.is_action_just_pressed(&"drain"))


func _enter(next: State) -> void:
	state = next
	state_time = 0.0
	meal = null


func _attack(move: Move) -> void:
	_enter(State.ATTACK)
	presses[&"attack"] = 0.0
	hitbox.move = move
	visual.face(_get_direction())
	visual.restart(move.animation, move.start_time)


func _on_animation_finished(animation: StringName) -> void:
	match state:
		State.CONSUME when animation == &"consume-start" and drain_held:
			visual.restart(&"consume-wait")
		State.ATTACK, State.CONSUME, State.HIT:
			_enter(State.GROUND)
		State.DEAD:
			get_tree().reload_current_scene()


func _on_hurtbox_area_entered(source: Hitbox) -> void:
	if invulnerable or state in [State.EVADE, State.DEAD]:
		return
	var away: float = signf(global_position.x - source.global_position.x)
	health -= source.move.damage
	invulnerable = stats.invulnerable_time
	drain_held = false
	velocity.x = away * source.move.knockback
	visual.face(-away)
	_enter(State.HIT if health > 0 else State.DEAD)
	visual.show_hit(&"hit" if health > 0 else &"death", source.move.hitstop)
