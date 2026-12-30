class_name EnemyStats
extends Resource

@export var max_health: int
@export var walk_speed: float
@export var walk_drawn_speed: float
@export var flee_speed: float
@export var friction: float
@export var attack_interval: float
@export var attacks: Array[EnemyAttack]

@export_group("Soul")
@export var soul_health: int
@export var soul_time: float
@export var soul_flight_time: float
@export var soul_flight_time_per_pixel: float
