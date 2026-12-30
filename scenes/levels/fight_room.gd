extends Node2D

@export var farmer_scene: PackedScene

@onready var vaelor: Vaelor = $Vaelor
@onready var left_spawn: Marker2D = $FarmerSpawns/Left
@onready var right_spawn: Marker2D = $FarmerSpawns/Right


func _ready() -> void:
	_spawn_farmer()


func _spawn_farmer() -> void:
	var farmer: Farmer = farmer_scene.instantiate()
	farmer.died.connect(_on_farmer_died.bind(farmer))
	var left_distance: float = absf(vaelor.position.x - left_spawn.position.x)
	var right_distance: float = absf(vaelor.position.x - right_spawn.position.x)
	var spawn: Marker2D = left_spawn if left_distance > right_distance else right_spawn
	spawn.add_child(farmer)


func _on_farmer_died(farmer: Farmer) -> void:
	for soul: Soul in get_tree().get_nodes_in_group(&"souls"):
		if soul != farmer.soul and soul != vaelor.meal:
			soul.owner.queue_free()
	_spawn_farmer()
