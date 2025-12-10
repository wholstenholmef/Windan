class_name cipCrown
extends Node2D

@export var acceleration_multiplier : float = 10.0

@onready var cips_crown_marker : Marker2D = %cipsCrownMarker

func _ready() -> void:
	top_level = true

func _physics_process(delta: float) -> void:
	global_position = lerp(global_position, cips_crown_marker.global_position, delta * acceleration_multiplier)
