class_name cameraMarker
extends Area2D

@onready var marker := %Marker2D
@export var zoom_level : float = 1.0

func get_marker() -> Marker2D:
	return marker
