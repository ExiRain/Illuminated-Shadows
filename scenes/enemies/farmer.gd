class_name Farmer
extends CharacterBody2D

signal died

enum State { CHASE, ATTACK, HIT, DEAD }

@export var stats: EnemyStats

var health: int
var state: State = State.CHASE
var attack_wait: float = 0.0
var fear_left: float = 0.0

@onready var visual: CharacterVisual = $Visual
@onready var hitbox: Hitbox = $Visual/Hitbox
@onready var soul: Soul = $Visual/Soul
@onready var target: Vaelor = get_tree().get_first_node_in_group(&"player")


func _ready() -> void:
	health = stats.max_health


func _physics_process(delta: float) -> void:
	attack_wait = maxf(attack_wait - delta, 0.0)
	fear_left = maxf(fear_left - delta, 0.0)
	var speed: float = 0.0
	if state == State.CHASE:
		speed = _flee() if fear_left else _chase()
	velocity.x = move_toward(velocity.x, speed, stats.friction * delta)
	velocity += get_gravity() * delta
	move_and_slide()


func _chase() -> float:
	var offset: float = target.global_position.x - global_position.x
	if target.health <= 0:
		visual.play(&"idle")
		return 0.0
	visual.face(offset)
	for attack: EnemyAttack in stats.attacks:
		if absf(offset) <= attack.reach:
			if attack_wait:
				visual.play(&"idle")
			else:
				_start_attack(attack)
			return 0.0
	visual.play(&"walk", stats.walk_speed / stats.walk_drawn_speed)
	return signf(offset) * stats.walk_speed


func _flee() -> float:
	var away: float = signf(global_position.x - target.global_position.x)
	visual.face(away)
	if is_on_wall():
		visual.play(&"idle")
	else:
		visual.play(&"walk", stats.flee_speed / stats.walk_drawn_speed)
	return away * stats.flee_speed


func _start_attack(attack: EnemyAttack) -> void:
	state = State.ATTACK
	attack_wait = stats.attack_interval
	hitbox.move = attack
	visual.restart(attack.animation, attack.start_time)


func _on_animation_finished(_animation: StringName) -> void:
	if state == State.DEAD:
		set_physics_process(false)
		soul.offer(visual.sprite, stats)
		died.emit()
	else:
		state = State.CHASE


func _on_hurtbox_area_entered(source: Hitbox) -> void:
	if state == State.DEAD:
		return
	var away: float = signf(global_position.x - source.global_position.x)
	health -= source.move.damage
	fear_left = maxf(fear_left, source.move.fear_time)
	velocity.x = away * source.move.knockback
	visual.face(-away)
	state = State.HIT if health > 0 else State.DEAD
	visual.show_hit(&"hit" if health > 0 else &"death", source.move.hitstop)
