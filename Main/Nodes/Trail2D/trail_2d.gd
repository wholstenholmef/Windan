class_name Trail2D
extends Line2D

@export var active := true
@export var default_length := 50
var length : int
var point := Vector2.ZERO
var parent : Node2D

func _ready() -> void:
	length = default_length

func _physics_process(_delta: float) -> void:
	global_position = Vector2.ZERO 
	global_rotation = 0
	
	if active:
		parent = get_parent()
		point = parent.global_position
		add_point(point)
	
	while get_point_count() > length:
		remove_point(0)
		if !active:
			await get_tree().create_timer(0.05).timeout
	

func set_active(state : bool) -> void:
	active = state
	if active:
		length = default_length
	else:
		length = 0
