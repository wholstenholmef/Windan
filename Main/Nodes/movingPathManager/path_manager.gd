extends Node2D

@export var move_speed : float = 250.0

@onready var paths_array : Array[Node]
@onready var paths_follow_array : Array[Node]

func _ready() -> void:
	paths_array = get_children()
	for path in paths_array:
		var path_follow : PathFollow2D = path.get_child(0)
		paths_follow_array.append(path_follow)

func _physics_process(delta: float) -> void:
	for path_follow : PathFollow2D in paths_follow_array:
		path_follow.progress += move_speed * delta
