class_name CharacterVisual
extends Node2D

const SECTION_GAP: float = 0.001
const LIGHT_TIME: float = 0.16

var light: float = 0.0
var light_point: Vector2

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _process(delta: float) -> void:
	if light:
		light = light * exp(-delta / LIGHT_TIME) if light > 0.01 else 0.0
		sprite.set_instance_shader_parameter(&"soul_light", Vector3(light_point.x, light_point.y, light))


func face(direction: float) -> void:
	if direction:
		scale.x = signf(direction)


func play(animation: StringName, speed: float = 1.0) -> void:
	if animation_player.assigned_animation != animation:
		restart(animation)
	animation_player.speed_scale = speed


func restart(animation: StringName, from: float = 0.0, until: float = INF) -> void:
	animation_player.stop(true)
	animation_player.speed_scale = 1.0
	animation_player.play_section(animation, from, until - SECTION_GAP)
	if from:
		animation_player.seek(from, true)


func show_hit(reaction: StringName, hitstop: float) -> void:
	restart(reaction)
	light = 0.0
	sprite.set_instance_shader_parameter(&"soul_light", Vector3.ZERO)
	sprite.set_instance_shader_parameter(&"flash", 1.0)
	Engine.time_scale = 0.0
	var pause: SceneTreeTimer = get_tree().create_timer(hitstop, true, false, true)
	pause.timeout.connect(Engine.set_time_scale.bind(1.0))
	pause.timeout.connect(sprite.set_instance_shader_parameter.bind(&"flash", 0.0))


func shine(point: Vector2, strength: float) -> void:
	light = minf(light + strength, 1.0)
	light_point = to_local(point)
