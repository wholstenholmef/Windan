class_name transitionLayer
extends CanvasLayer

@onready var animation_player : AnimationPlayer = $AnimationPlayer
signal transition_finished

func fade_in() -> void:
	animation_player.play("fade_in")

func fade_out() -> void:
	animation_player.play("fade_out")

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	transition_finished.emit()
