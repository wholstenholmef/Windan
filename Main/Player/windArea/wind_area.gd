class_name windArea
extends Area2D

var max_area_size_x : float
@onready var shape : CollisionShape2D = %windCollisionShape

func _ready() -> void:
	max_area_size_x = shape.shape.get_rect().size.x
