class_name CharacterVisual
extends Node2D

const SECTION_GAP: float = 0.001
const LIGHT_TIME: float = 0.16

static var freezes: int = 0

var light: float = 0.0
var light_point: Vector2
var flashes: int = 0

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
	flashes += 1
	freezes += 1
	Engine.time_scale = 0.0
	var pause: SceneTreeTimer = get_tree().create_timer(hitstop, true, false, true)
	pause.timeout.connect(CharacterVisual._thaw)
	pause.timeout.connect(_stop_flash)


static func _thaw() -> void:
	freezes = maxi(freezes - 1, 0)
	if freezes == 0:
		Engine.time_scale = 1.0


func _stop_flash() -> void:
	flashes -= 1
	if flashes == 0:
		sprite.set_instance_shader_parameter(&"flash", 0.0)


func shine(point: Vector2, strength: float) -> void:
	light = minf(light + strength, 1.0)
	light_point = to_local(point)
