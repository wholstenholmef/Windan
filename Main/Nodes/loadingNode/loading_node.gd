extends Node2D

#@onready var main_scene : PackedScene = preload("res://Main/world.tscn")
@onready var main_scene : PackedScene = preload("res://Main/Main.tscn")

func _on_timer_timeout() -> void:
	get_tree().change_scene_to_packed(main_scene)
