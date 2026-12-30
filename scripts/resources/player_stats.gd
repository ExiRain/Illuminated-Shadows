class_name PlayerStats
extends Resource

@export var max_health: int
@export var invulnerable_time: float
@export var press_memory: Dictionary[StringName, float]

@export_group("Walk")
@export var walk_speed: float
@export var walk_drawn_speed: float
@export var friction: float

@export_group("Jump")
@export var air_speed: float
@export var jump_speed: float
@export var jump_cut_speed: float
@export var jump_windup: float
@export var gravity_scale: float
@export var apex_speed: float
@export var coyote_time: float

@export_group("Evade")
@export var evade_speed: float
@export var evade_time: float
@export var evade_cooldown: float

@export_group("Skills")
@export var fear_cooldown: float
@export var consume_reach: float
