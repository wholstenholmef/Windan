class_name GhostControl
extends Node2D

var active := false
var main_sprite : Sprite2D
var current_ghost_index : int = 0
var max_ghosts : int = 0

@onready var timer : Timer = %Timer
@onready var ghosts_node : Node2D = %ghostsNode

func _ready() -> void:
	max_ghosts = %ghostsNode.get_child_count()
	main_sprite = %Sprite2D

func set_active(state := true) -> void:
	active = state
	if state == true:
		timer.start()
	else:
		timer.stop()

func _on_timer_timeout() -> void:
	var current_ghost : GhostSprite2D = ghosts_node.get_child(current_ghost_index)
	current_ghost.global_position = self.global_position
	current_ghost.global_rotation = main_sprite.global_rotation
	current_ghost.frame = main_sprite.frame
	current_ghost.start()
	if (current_ghost_index + 1) < max_ghosts:
		current_ghost_index += 1
	else:
		current_ghost_index = 0
