class_name millNode
extends Node2D

@export_node_path("windDoor") var assigned_door : NodePath
@export var wind_multiplier : float = 1.0
var door_instance : windDoor

var wind_force : float           = 0.0
var wind_force_intensity : float = 0.0
var wind_force_direction : int   = 1
var max_wind_force : float       = 0.0
var is_blowing : bool            = false

@onready var mill_sprite : AnimatedSprite2D = $MillSprite

func _ready() -> void:
	if assigned_door:
		door_instance = get_node(assigned_door)

func _physics_process(delta: float) -> void:
	if is_blowing:
		wind_force += ((wind_force_intensity * wind_force_direction) / 500)
		wind_force = clamp(wind_force, -100, 100)
		if door_instance:
			door_instance.received_wind = wind_force
	else:
		wind_force = lerp(wind_force, 0.0, delta * 1.5)
	mill_sprite.rotation_degrees += (wind_force * wind_force_direction)
	
func _on_blowable_area_start_receiving_wind(wind_intensity:float, wind_direction:int, _max_wind_force:float) -> void:
	is_blowing = true
	wind_force_intensity = wind_intensity * wind_multiplier
	wind_force_direction = wind_direction
	max_wind_force = _max_wind_force
	if door_instance:
		door_instance.start_receiving_wind()

func _on_blowable_area_stop_receiving_wind() -> void:
	is_blowing = false
	if door_instance:
		door_instance.stop_receiving_wind()
